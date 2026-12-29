package Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Preferences;

# Copyright 2016 Koha-Suomi Oy
# Copyright 2019 University of Helsinki (The National Library Of Finland)
#
# This file is part of Koha.
#
# Koha is free software; you can redistribute it and/or modify it under the
# terms of the GNU General Public License as published by the Free Software
# Foundation; either version 3 of the License, or (at your option) any later
# version.
#
# Koha is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE.  See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along
# with Koha; if not, write to the Free Software Foundation, Inc.,
# 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.

use Modern::Perl;

use C4::Context;

use Koha::Database;
use Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Attributes;
use Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure;
use Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Preference;
use Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Transports;

use Data::Dumper;

use base qw(Koha::Objects);

=head1 NAME

Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Preferences - Koha Patron Message Preferences object class

=head1 API

=head2 Class Methods

=cut

=head3 find_with_message_name

Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Preferences->find_with_message_name({
    borrowernumber => 123,
    message_name => 'Hold_Filled',
});

Converts C<message_name> into C<message_attribute_id> and continues find.

=cut

sub find_with_message_name {
    my ($self, $id) = @_;

    if (ref($id) eq "HASH" && $id->{'message_name'}) {
        my $attr = Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Attributes->find({
            message_name => $id->{'message_name'},
        });
        $id->{'message_attribute_id'} = ($attr) ?
                    $attr->message_attribute_id : undef;
        delete $id->{'message_name'};
    }

    return $self->SUPER::find($id);
}

=head3 get_options

my $messaging_options = Koha::Patron::Message::Preferences->get_options

Returns an ARRAYref of HASHrefs on available messaging options.

=cut

sub get_options {
    my ($self) = @_;

    my $transports = Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Transports->search(undef,
        {
            join => ['message_attribute'],
            '+select' => ['message_attribute.message_name', 'message_attribute.takes_days'],
            '+as' => ['message_name', 'takes_days'],
        });

    my $choices;
    while (my $transport = $transports->next) {
        my $mtt  = $transport->get_column('message_transport_type');
        my $name = $transport->get_column('message_name');

        # KD-3952 Quick fix until we get the letter template checking in place, for now just follow suomifi system preference
        next if $mtt eq 'suomifi' && ! C4::Context->preference('SuomiFiMessaging');
        next if $mtt eq 'itiva' && ! C4::Context->preference('TalkingTechItivaPhoneNotification');

        # Plugin-level exposure rules (messaging_transport_exposure configuration)
        next unless Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure->allowed($name, $mtt);

        # Digest override: 'never' hides the digest mode (drop is_digest=1 rows),
        # 'only' hides the single mode (drop is_digest=0 rows)
        my $digest_override = Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure->digest_override($name);
        next if defined $digest_override
            && ($digest_override eq 'only' ? !$transport->is_digest : $transport->is_digest);

        next if $self->_message_disabled($name);
        $choices->{$name}->{'message_attribute_id'} = $transport->message_attribute_id;
        $choices->{$name}->{'message_name'}         = $name;
        $choices->{$name}->{'takes_days'}           = $transport->get_column('takes_days');
        $choices->{$name}->{'has_digest'}           ||= 1 if $transport->is_digest;
        $choices->{$name}->{'has_digest_off'}       ||= 1 if !$transport->is_digest;
        $choices->{$name}->{'digest_override'}        = $digest_override if defined $digest_override;
        # Track per-transport digest availability: bit 1 = has digest rows,
        # bit 2 = has non-digest rows
        $choices->{$name}->{'digest_bits'}{$mtt} += $transport->is_digest ? 1 : 2;
        $choices->{$name}->{'transport_'.$mtt} = ' ';
    }

    # Resolve digest bits into readable modes for API consumers:
    #   'only'  - notices via this transport are always digests (e.g. HOLDDGST)
    #   'mixed' - both digest and single notices are configured
    #   'none'  - never sent as a digest
    for my $option (values %$choices) {
        for my $mtt (keys %{ $option->{'digest_bits'} }) {
            my $bits = $option->{'digest_bits'}{$mtt};
            $option->{'digest_mode'}{$mtt} = $bits == 3 ? 'mixed'
                                        : $bits == 1  ? 'only'
                                        :               'none';
        }
        delete $option->{'digest_bits'};
    }

    my @return = values %$choices;
    @return = sort { $a->{message_attribute_id} <=> $b->{message_attribute_id} } @return;

    return \@return;
}

=head3 search

Koha::Patron::Message::Preferences->search_with_message_name({
    borrowernumber => 123,
    message_name => 'Hold_Filled',
});

Converts C<message_name> into C<message_attribute_id> and continues search. Use
Koha::Patron::Message::Preferences->search with a proper join for more complicated
searches.

=cut

sub search_with_message_name {
    my ($self, $params, $attributes) = @_;

    if (ref($params) eq "HASH" && $params->{'message_name'}) {
        my $attr = Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Attributes->find({
            message_name => $params->{'message_name'},
        });
        $params->{'message_attribute_id'} = ($attr) ?
                    $attr->message_attribute_id : undef;
        delete $params->{'message_name'};
    }

    return $self->SUPER::search($params, $attributes);
}

sub TO_JSON {
    my ($self) = @_;

    my $preferences = {};
    my $options = $self->get_options;

    # Fully hidden options (empty transport allow-list) have no entry in
    # $options; stored preferences for them must not appear in the response,
    # or clients echo them back on save and fail validation.
    my %option_names = map { $_->{message_name} => 1 } @{$options};

    foreach my $preference ($self->as_list) {
        next if $self->_message_disabled($preference->message_name);
        next unless $option_names{ $preference->message_name };
        $preferences->{$preference->message_name} = $preference->TO_JSON({
            options => $options
        });
    }

    # If some preferences are not stored even though they are valid options,
    # then add those options to the returned HASHref as well
    foreach my $option (@$options) {
        unless ($preferences->{$option->{'message_name'}}) {
            my $message_attribute_id = Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Attributes->find({
                message_name => $option->{'message_name'}
            })->message_attribute_id;
            $preferences->{$option->{'message_name'}} =
                Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Preference->new({
                    borrowernumber => -1,
                    message_attribute_id => $message_attribute_id,
                })->TO_JSON({ options => $options });
        }
    }

    return $preferences;
}

sub _log_action_buffer {
    return 0 unless C4::Context->preference("BorrowersLog");
    my $self = shift;
    my ($logEntries, $borrowernumber) = @_;
    return 0 unless $logEntries;

    if (scalar(@$logEntries)) {
        my $d = Data::Dumper->new([$logEntries]);
        $d->Indent(0);
        $d->Purity(0);
        $d->Terse(1);
        C4::Log::logaction('MEMBERS', 'MOD MTT', $borrowernumber, $d->Dump($logEntries));
    }
    else {
        C4::Log::logaction('MEMBERS', 'MOD MTT', $borrowernumber, 'All message_transport_types removed')
    }

    return 1;
}

sub _message_disabled {
    my ($self, $messageName) = @_;

    return 1 if $messageName =~ m/^Ill_/ && ! C4::Context->preference('ILLModule');
    return 1 if $messageName eq 'Auto_Renewals' && C4::Context->preference('AutoRenewalNotices') ne 'preferences';

    return 0;
}

=head3 type

=cut

sub _type {
    return 'BorrowerMessagePreference';
}

sub object_class {
    return 'Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Preference';
}

=head1 AUTHOR

Lari Taskula <lari.taskula@jns.fi>

=cut

1;
