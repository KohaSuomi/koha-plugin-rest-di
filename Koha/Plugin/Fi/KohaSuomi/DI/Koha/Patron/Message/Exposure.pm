package Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure;

# Copyright 2026 University of Helsinki (The National Library Of Finland)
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
use Encode qw( is_utf8 );
use JSON::XS;
use Koha::Cache::Memory::Lite;
use Koha::Logger;

=head1 NAME

Koha::Plugin::Fi::KohaSuomi::DI::Koha::Patron::Message::Exposure - Per-channel
exposure rules for messaging transports

=head1 DESCRIPTION

The C<message_transports> table is the authoritative source for which message
transports are deliverable in Koha. This class adds a second, plugin-local
layer on top of it that controls which of those transports this REST API
(and by extension the discovery interface using it) exposes and accepts for
each messaging option. This way transports can be hidden from or required in
the discovery interface UI without mutating the shared database, which would
also affect the staff interface and notice delivery.

The rule set is stored in the plugin configuration key
C<messaging_transport_exposure> as a JSON object mapping message attribute
names (or C<*>) to either an array of allowed message transport types, or an
object with C<transports> and/or C<digest> keys:

  {
    "Hold_Filled":    ["email", "sms", "suomifi"],
    "Advance_Notice": { "transports": ["email"], "digest": "never" },
    "Item_Due":       { "digest": "only" },
    "Auto_Renewals":  []
  }

Semantics:

=over 8

=item * Unset, empty, or a message name that has no entry: all transports
configured in C<message_transports> are exposed (default, backward compatible
behavior).

=item * Array value: shorthand for C<{ "transports": [...] }>. Only those
transports are exposed for it. The list is intersected with
C<message_transports>, so listing a transport that has no row (and is therefore
not deliverable) never makes it selectable. An empty array disables the option
in this API entirely.

=item * C<transports> key: same as the array shorthand. Absent means no
transport filtering for that option.

=item * C<digest> key: overrides how the digest/single mode is exposed for the
option, regardless of the C<is_digest> rows in the database:

=over 4

=item C<never> - the digest toggle is hidden and forced off; only transports
that are configured with a non-digest notice remain exposed.

=item C<only> - the digest toggle is hidden and forced on; only transports
that are configured with a digest notice remain exposed.

=back

=item * Key C<*> provides the default entry for message names that have no
explicit entry.

=back

An invalid configuration is logged and ignored (fail open), so a typo can
never lock patrons out of their messaging preferences entirely.

An invalid C<digest> value makes the whole entry fall back to no filtering
for that option (logged as a warning).

=head1 METHODS

=over 8

=cut

our $PLUGIN_CLASS = 'Koha::Plugin::Fi::KohaSuomi::DI';
our $CONFIG_KEY   = 'messaging_transport_exposure';

# Parse cache keyed by the raw configuration string, so we hit the JSON
# parser at most once per distinct stored value.
my $CACHE = { raw => undef, map => undef };

=item C<allowed($message_name, $transport_type)>

Returns true if the transport type is exposed for the given message name
following the rules above.

=cut

sub allowed {
    my ($class, $message_name, $transport_type) = @_;

    my $entry = $class->_entry($message_name);
    return 1 unless defined $entry;
    return 1 unless defined $entry->{transports};

    for my $type (@{$entry->{transports}}) {
        return 1 if $type eq $transport_type;
    }
    return 0;
}

=item C<digest_override($message_name)>

Returns C<never> or C<only> when the digest/single mode is overridden for the
message name, and C<undef> when the database C<is_digest> configuration applies
unchanged.

=cut

sub digest_override {
    my ($class, $message_name) = @_;

    my $entry = $class->_entry($message_name);
    return undef unless defined $entry;
    return $entry->{digest};
}

=item C<option_disabled($message_name)>

Returns true when the message name is explicitly configured with an empty
transport list, i.e. the option is fully hidden from this API.

=cut

sub option_disabled {
    my ($class, $message_name) = @_;

    my $entry = $class->_entry($message_name);
    return 0 unless defined $entry;
    return defined $entry->{transports} && !@{ $entry->{transports} } ? 1 : 0;
}

=item C<filter($message_name, @transport_types)>

Returns the subset of the given transport types that is exposed for the
message name.

=cut

sub filter {
    my ($class, $message_name, @types) = @_;

    return grep { $class->allowed($message_name, $_) } @types;
}

=item C<is_configured()>

Returns true if an exposure rule set is currently stored in the plugin
configuration.

=cut

sub is_configured {
    my ($class) = @_;

    my $raw = $class->_raw();
    return (defined $raw && $raw =~ /\S/) ? 1 : 0;
}

=item C<validate_json($raw)>

Validates a raw JSON configuration string. Returns undef when the value is
empty or a valid rule set, and a human readable error string otherwise.
Used by the plugin configuration form to reject bad input before storing.

=cut

sub validate_json {
    my ($class, $raw) = @_;

    return undef unless defined $raw && $raw =~ /\S/;

    my $map = eval { $class->_decode($raw) };
    return "Invalid JSON: $@" if $@;
    return "Configuration must be a JSON object"
        if ref $map ne 'HASH';

    for my $key (keys %{$map}) {
        my $entry = $map->{$key};
        if (ref $entry eq 'ARRAY') {
            for my $type (@{$entry}) {
                return "Entry for '$key' contains a non-scalar transport type"
                    if ref $type;
                return "Entry for '$key' contains an empty transport type"
                    unless defined $type && length $type;
            }
            next;
        }
        return "Entry for '$key' must be an array of transport type strings or an object"
            if ref $entry ne 'HASH';
        if (exists $entry->{transports}) {
            return "Entry for '$key' has a 'transports' value that is not an array"
                if ref $entry->{transports} ne 'ARRAY';
            for my $type (@{$entry->{transports}}) {
                return "Entry for '$key' contains a non-scalar transport type"
                    if ref $type;
                return "Entry for '$key' contains an empty transport type"
                    unless defined $type && length $type;
            }
        }
        if (exists $entry->{digest}) {
            my $digest = $entry->{digest};
            return "Entry for '$key' has an invalid 'digest' value (expected 'never' or 'only')"
                if ref $digest
                    || !defined $digest
                    || ($digest ne 'never' && $digest ne 'only');
        }
        my @unknown = grep { $_ ne 'transports' && $_ ne 'digest' } keys %{$entry};
        return "Entry for '$key' contains unknown keys: " . join(', ', @unknown)
            if @unknown;
    }
    return undef;
}

=back

=head1 INTERNALS

=over 8

=item C<_map()>

Returns the parsed rule set HASHref, or undef when no filtering applies
(unset, empty, or invalid configuration).

=cut

sub _map {
    my ($class) = @_;

    my $raw = $class->_raw();
    return undef unless defined $raw && $raw =~ /\S/;

    return $CACHE->{map} if defined $CACHE->{raw} && $CACHE->{raw} eq $raw;

    my $map = eval { $class->_decode($raw) };
    if ($@ || ref $map ne 'HASH') {
        my $logger = Koha::Logger->get;
        $logger->warn(
            'RESTDI: Ignoring invalid messaging_transport_exposure '
            . "configuration: " . ($@ || 'not a JSON object')
        );
        $CACHE = { raw => $raw, map => undef };
        return undef;
    }

    # Normalize: entries become { transports => \@list|undef, digest => 'only'|'never'|undef }
    # Array shorthand equals { transports => [...] }. Anything else is dropped
    # with a warning (fail open per entry).
    my %clean;
    for my $key (keys %{$map}) {
        my $entry = $map->{$key};
        my $ref = ref $entry;

        if ($ref eq 'ARRAY') {
            $clean{$key} = { transports => [ grep { !ref $_ && defined $_ && length $_ }
                                            @{$entry} ] };
            next;
        }
        if ($ref eq 'HASH') {
            my %normalized;
            my $valid = 1;

            if (exists $entry->{transports}) {
                if (ref $entry->{transports} eq 'ARRAY') {
                    $normalized{transports} = [
                        grep { !ref $_ && defined $_ && length $_ }
                        @{$entry->{transports}} ];
                } else {
                    $valid = 0;
                }
            }
            if (exists $entry->{digest}) {
                my $digest = $entry->{digest};
                if (!ref $digest && defined $digest
                    && ($digest eq 'never' || $digest eq 'only')) {
                    $normalized{digest} = $digest;
                } else {
                    $valid = 0;
                }
            }
            for my $unknown (keys %{$entry}) {
                $valid = 0 if $unknown ne 'transports' && $unknown ne 'digest';
            }

            if ($valid) {
                $clean{$key} = {
                    transports => $normalized{transports},
                    digest     => $normalized{digest},
                };
                next;
            }
        }

        my $logger = Koha::Logger->get;
        $logger->warn(
            "RESTDI: Ignoring messaging_transport_exposure entry "
            . "'$key' (not a valid transport list or rule object)"
        );
        next;
    }

    $CACHE = { raw => $raw, map => \%clean };
    return \%clean;
}

=item C<_entry($message_name)>

Returns the normalized rule entry HASHref for the message name (falling back
to the C<*> default), or undef when no rules apply.

=cut

sub _entry {
    my ($class, $message_name) = @_;

    my $map = $class->_map();
    return undef unless defined $map;

    return $map->{$message_name} // $map->{'*'};
}

=item C<_decode($raw)>

Decodes a JSON string into a Perl structure, regardless of whether the string
carries the UTF-8 flag (as returned by DBD drivers depending on connection
settings). Dies on invalid JSON.

=cut

sub _decode {
    my ($class, $raw) = @_;

    my $json = JSON::XS->new;
    $json->utf8( is_utf8($raw) ? 0 : 1 );
    return $json->decode($raw);
}

=item C<_raw()>

Reads the raw configuration string from the plugin_data table. Cached in
process memory for a short time, since the value is queried on every messaging
options build. The plugin configuration page clears the cache explicitly on
save; other workers pick the new value up within C<$CACHE_TTL> seconds.

=cut

our $CACHE_TTL = 60;
our $CACHE_KEY = 'RESTDI:messaging_transport_exposure';

sub _raw {
    my ($class) = @_;

    my $cached = Koha::Cache::Memory::Lite->get_from_cache($CACHE_KEY);
    return $cached if defined $cached;

    my $dbh = C4::Context->dbh;
    my $sth = $dbh->prepare(q{
        SELECT plugin_value FROM plugin_data
         WHERE plugin_class = ? AND plugin_key = ?
    });
    $sth->execute($PLUGIN_CLASS, $CONFIG_KEY);
    my ($raw) = $sth->fetchrow_array();
    $raw //= '';

    Koha::Cache::Memory::Lite->set_in_cache(
        $CACHE_KEY, $raw, { expiry_time => $CACHE_TTL }
    );
    return $raw;
}

=item C<clear_cache()>

Drops the in-process caches. Called by the plugin configuration page after
storing a new value.

=cut

sub clear_cache {
    my ($class) = @_;

    Koha::Cache::Memory::Lite->clear_from_cache($CACHE_KEY);
    $CACHE = { raw => undef, map => undef };

    return 1;
}

=back

=head1 AUTHOR

Lari Strand <lari.strand@helsinki.fi>

=cut

1;
