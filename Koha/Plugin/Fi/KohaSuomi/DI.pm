package Koha::Plugin::Fi::KohaSuomi::DI;

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
# This program comes with ABSOLUTELY NO WARRANTY;

use Modern::Perl;

use base qw(Koha::Plugins::Base);

use C4::Context;
use C4::Languages;
use JSON::XS;
use Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure;

our $VERSION = "1.0.0";

our $metadata = {
    name            => 'REST API plugin for Koha for discovery interfaces',
    author          => 'Koha-Suomi and The National Library of Finland',
    date_authored   => '2020-06-03',
    date_updated    => '1900-01-01',
    minimum_version => '24.11.00.000',
    maximum_version => undef,
    version         => $VERSION,
    description     => 'This plugin implements API endpoints required'
                     . ' for the integration of advanced discovery interfaces'
                     . ' with Koha. (Paikalliskannat)'
};

sub get_localized_metadata {
    my ($self) = @_;
    my $lang = C4::Languages::getlanguage() || 'en';
    my ($name, $description);

    if ($lang eq 'sv-SE') {
        $name = 'REST API-tillägg för Koha för discovery-gränssnitt';
        $description = 'Det här tillägget implementerar API-slutpunkter som krävs'
            . ' för integration av avancerade discovery-gränssnitt med Koha.'
            . ' (Paikalliskannat)';
    } elsif ($lang eq 'fi-FI') {
        $name = 'REST API -liitännäinen Kohan discovery-käyttöliittymille';
        $description = 'Tämä liitännäinen toteuttaa API-päätteet, joita vaaditaan'
            . ' edistyneiden discovery-käyttöliittymien integraatioon Kohaan.'
            . ' (Paikalliskannat)';
    } else {
        $name = 'REST API plugin for Koha for discovery interfaces';
        $description = 'This plugin implements API endpoints required'
            . ' for the integration of advanced discovery interfaces'
            . ' with Koha. (Paikalliskannat)';
    }
    return ($name, $description);
}

sub new {
    my ( $class, $args ) = @_;

    ## We need to add our metadata here so our base class can access it
    ## Copy so the localized values do not leak into the shared package hash
    $args->{'metadata'} = { %$metadata };
    $args->{'metadata'}->{'class'} = $class;

    ## Here, we call the 'new' method for our base class
    ## This runs some additional magic and checking
    ## and returns our actual $self
    my $self = $class->SUPER::new($args);

    my ($name, $description) = $self->get_localized_metadata();
    $self->{'metadata'}->{'name'} = $name;
    $self->{'metadata'}->{'description'} = $description;

    return $self;
}

sub api_routes {
    my ( $self, $args ) = @_;

    my $spec_dir = $self->mbf_dir();

    my $schema = JSON::Validator::Schema::OpenAPIv2->new;
    my $spec = $schema->resolve($spec_dir . '/openapi.yaml');

    return $self->_convert_refs_to_absolute($spec->data->{'paths'}, 'file://' . $spec_dir . '/');
}

sub api_namespace {
    my ( $self ) = @_;

    return 'kohasuomi';
}

# Mandatory even if does nothing
sub install {
    my ( $self, $args ) = @_;

    return 1;
}

sub configure {
    my ( $self, $args ) = @_;
    my $cgi = $self->{'cgi'};

    my $template = $self->get_template( { file => 'configure.tt' } );
    my $lang = C4::Languages::getlanguage() || 'en';
    $template->param( LANG => "$lang" );

    if ( $cgi->param('save') ) {
        # Rebuild the JSON rule set from the checkbox matrix
        my $raw = $self->_config_from_form($cgi);

        # Defensive re-validation of the generated JSON
        my $error =
            Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure->validate_json($raw);
        if ($error) {
            $template->param( configuration_error => $error );
            $template->param( exposure_rows       => $self->_exposure_rows() );
            return $self->output_html( $template->output() );
        }

        $self->store_data(
            {
                messaging_transport_exposure => $raw,
                last_configured_by           => C4::Context->userenv->{'number'},
            }
        );
        Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure->clear_cache();
        return $self->go_home();
    }

    $template->param( exposure_rows => $self->_exposure_rows() );
    $self->output_html( $template->output() );
}

# Translates the submitted checkbox matrix into the stored JSON rule set.
# Returns an empty string when no restrictions are selected (fail open).
sub _config_from_form {
    my ( $self, $cgi ) = @_;

    my %config;
    for my $row ( @{ $self->_exposure_rows() } ) {
        my $key    = $row->{'param_key'};
        my $mode   = scalar $cgi->param( "mode_$key" );
        my $digest = scalar $cgi->param( "digest_$key" );

        next unless defined $mode && $mode =~ /\A(default|selected|none)\z/;

        my %entry;
        if ( $mode eq 'selected' ) {
            my %types = map { $_ => 1 }
                        grep { !ref $_ && defined $_ && length $_ }
                        $cgi->param( "exposed_$key" );
            # Re-add transports that were grayed out (syspref-hidden or without
            # a database row) and thus not submitted by the form
            $types{$_} = 1 for @{ $row->{'preserved'} || [] };
            $entry{transports} = [ sort keys %types ];
        }
        elsif ( $mode eq 'none' ) {
            $entry{transports} = [];
        }
        $entry{digest} = $digest
            if defined $digest && $digest =~ /\A(never|only)\z/;

        $config{ $row->{'message_name'} } = \%entry if %entry;
    }

    return keys %config
            ? JSON::XS->new->canonical(1)->pretty(1)->encode(\%config)
            : '';
}

# CGI-safe identifier for a message name in form field names
sub _param_key {
    my ($name) = @_;

    return 'WILDCARD' if $name eq '*';
    my $key = $name;
    $key =~ s/[^A-Za-z0-9_]/_/g;
    return $key;
}

# Mirrors the system preference gates the API applies at request time:
# get_options() hides suomifi/itiva rows, TO_JSON() hides sms/phone.
# Used by the configuration form to gray out transports that cannot reach the
# discovery interface while these preferences are off.
sub _syspref_visible {
    my ($mtt) = @_;

    return 0 if $mtt eq 'suomifi' && ! C4::Context->preference('SuomiFiMessaging');
    return 0 if $mtt eq 'itiva'   && ! C4::Context->preference('TalkingTechItivaPhoneNotification');
    return 0 if $mtt eq 'sms'     && ! C4::Context->preference('SMSSendDriver');
    return 0 if $mtt eq 'phone'   && ! C4::Context->preference('TalkingTechItivaPhoneNotification');
    return 1;
}

# Rows for the configuration form: one per messaging option (plus a * default
# row), with every database transport rendered as a checkbox whose checked
# state mirrors the stored configuration. Names present in the stored config
# but missing from the database are included as editable rows so nothing is
# silently dropped on save.
sub _exposure_rows {
    my ($self) = @_;

    my $overview = _message_transport_overview();
    my $map      = Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure->_map();
    $map = {} unless ref $map eq 'HASH';

    my @rows;
    my %seen;
    my %all_db_types;

    my $build_row = sub {
        my ( $name, $id, $types, $not_in_database ) = @_;

        my $entry = $map->{$name};
        my ( $mode, $allowed );
        if ( defined $entry && defined $entry->{transports} ) {
            $allowed = { map { $_ => 1 } @{ $entry->{transports} } };
            $mode    = @{ $entry->{transports} } ? 'selected' : 'none';
        }
        else {
            $mode = 'default';
        }

        my @transports;
        my @preserved;
        my %shown;
        for my $type ( @{$types} ) {
            my $mtt     = $type->{message_transport_type};
            my $visible = _syspref_visible($mtt);
            my $checked = $mode eq 'default' ? 1 : ( $allowed->{$mtt} ? 1 : 0 );
            push @transports, {
                type            => $mtt,
                digest          => $type->{digest},
                checked         => $checked,
                disabled        => $visible ? 0 : 1,
                disabled_reason => $visible ? '' : 'syspref',
            };
            # Keep allow-listed transports hidden by sysprefs on save, so
            # they return automatically when the preference is re-enabled.
            push @preserved, $mtt if !$visible && $checked && $mode ne 'default';
            $shown{$mtt} = 1;
            $all_db_types{$mtt} = 1;
        }

        # Types in the stored allow-list with no message_transports row for
        # this option: rendered read-only so saving does not silently drop them.
        if ( defined $allowed && !$not_in_database ) {
            for my $mtt ( sort keys %{$allowed} ) {
                next if $shown{$mtt};
                push @transports, {
                    type            => $mtt,
                    digest          => '',
                    checked         => 1,
                    disabled        => 1,
                    disabled_reason => 'no_rows',
                };
                push @preserved, $mtt;
            }
        }

        return {
            message_attribute_id => $id,
            message_name         => $name,
            param_key            => _param_key($name),
            mode                 => $mode,
            digest               => ( defined $entry && defined $entry->{digest} )
                                  ? $entry->{digest} : '',
            not_in_database      => $not_in_database,
            preserved            => \@preserved,
            transports           => \@transports,
        };
    };

    for my $attr ( @{$overview} ) {
        my $name = $attr->{message_name};
        $seen{$name} = 1;
        push @rows, $build_row->( $name, $attr->{message_attribute_id},
            $attr->{transports}, 0 );
    }

    # Stored names with no matching message attribute in the database
    for my $name ( sort keys %{$map} ) {
        next if $seen{$name} || $name eq '*';
        my $entry = $map->{$name};
        my @types = defined $entry->{transports}
            ? map { { message_transport_type => $_, digest => '' } } @{ $entry->{transports} }
            : ();
        push @rows, $build_row->( $name, undef, \@types, 1 );
    }

    # Wildcard row applies to options that have no explicit entry. Its
    # transport list is the union of all transports found in the database.
    {
        my @types = sort keys %all_db_types;
        my @built;
        for my $type (@types) {
            push @built, {
                message_transport_type => $type,
                digest                 => '',
            };
        }
        my $row = $build_row->( '*', undef, \@built, 0 );
        $row->{is_wildcard} = 1;
        unshift @rows, $row;
    }

    return \@rows;
}

# Current message_transports contents per message attribute, used as the
# source for the configuration form checkboxes: which transports are
# deliverable and whether notices via each transport are digest-only, mixed
# or never digested.
sub _message_transport_overview {
    my $dbh = C4::Context->dbh;
    my $sth = $dbh->prepare(<<'END_SQL');
SELECT ma.message_attribute_id, ma.message_name,
       mtt.message_transport_type,
       MIN(mtt.is_digest) AS min_digest, MAX(mtt.is_digest) AS max_digest
  FROM message_attributes ma
  LEFT JOIN message_transports mtt
    ON mtt.message_attribute_id = ma.message_attribute_id
 GROUP BY ma.message_attribute_id, ma.message_name, mtt.message_transport_type
 ORDER BY ma.message_attribute_id, mtt.message_transport_type
END_SQL
    $sth->execute();

    my ( %by_attribute, @order );
    while ( my $row = $sth->fetchrow_hashref() ) {
        my $id = $row->{'message_attribute_id'};
        unless ( exists $by_attribute{$id} ) {
            $by_attribute{$id} = {
                message_attribute_id => $id,
                message_name         => $row->{'message_name'},
                transports           => [],
            };
            push @order, $id;
        }
        next unless defined $row->{'message_transport_type'};

        # Machine-readable codes; configure.tt maps them to localized strings
        my $digest = ( !$row->{'min_digest'} && $row->{'max_digest'} ) ? 'mixed'
                   : $row->{'min_digest'}                             ? 'only'
                   :                                                    'single';
        push @{ $by_attribute{$id}{'transports'} }, {
            message_transport_type => $row->{'message_transport_type'},
            digest                 => $digest,
        };
    }

    return [ map { $by_attribute{$_} } @order ];
}

# Mandatory even if does nothing
sub upgrade {
    my ( $self, $args ) = @_;

    return 1;
}

# Mandatory even if does nothing
sub uninstall {
    my ( $self, $args ) = @_;

    return 1;
}

sub _convert_refs_to_absolute {
    my ( $self, $hashref, $path_prefix ) = @_;

    foreach my $key (keys %{ $hashref }) {
        if ($key eq '$ref') {
            if ($hashref->{$key} =~ /^(\.\/)?openapi/) {
                $hashref->{$key} = $path_prefix . $hashref->{$key};
            }
        } elsif (ref $hashref->{$key} eq 'HASH' ) {
            $hashref->{$key} = $self->_convert_refs_to_absolute($hashref->{$key}, $path_prefix);
        } elsif (ref($hashref->{$key}) eq 'ARRAY') {
            $hashref->{$key} = $self->_convert_array_refs_to_absolute($hashref->{$key}, $path_prefix);
        }
    }
    return $hashref;
}

sub _convert_array_refs_to_absolute {
    my ( $self, $arrayref, $path_prefix ) = @_;

    my @res;
    foreach my $item (@{ $arrayref }) {
        if (ref($item) eq 'HASH') {
            $item = $self->_convert_refs_to_absolute($item, $path_prefix);
        } elsif (ref($item) eq 'ARRAY') {
            $item = $self->_convert_array_refs_to_absolute($item, $path_prefix);
        }
        push @res, $item;
    }
    return \@res;
}

1;
