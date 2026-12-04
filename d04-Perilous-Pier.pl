#! /usr/bin/env perl
# Advent of Code 2026 Day 4 - Perilous Pier - complete solution
# https://adventofcode.com/2026/day/4
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum all/;
use Data::Dump qw/dump/;
use Test::More;
use Time::HiRes qw/gettimeofday tv_interval/;
sub sec_to_hms;

my $start_time = [gettimeofday];
#### INIT - load input data from file into array

my $testing = 0;
my @input;
my $file = $testing ? 'test.txt' : 'input.txt';
open( my $fh, '<', "$file" );
while (<$fh>) { chomp; s/\r//gm; push @input, $_; }

### CODE
my $ans;

sub find_length {
    my ($barcode) = @_;
    my @chars = split( //, $barcode );
    my $found = undef;

    say "==> $barcode" if $testing;

    # test a segment of each barcode, repeated to cover the entire length
LEN: for my $len ( 1 .. $#chars ) {
        my @segment = @chars[ 0 .. $len ];
        say "==> " . join( '', @segment ) if $testing;
        for my $pos ( $len .. $#chars ) {

            my $color = $chars[$pos];
            next if $color eq '?';
            my $instr_pos = $pos % $len;
            if ( $segment[$instr_pos] eq '?' )
            {    # ensure a wildcard color matches our current selection
                $segment[$instr_pos] = $color;
                next;
            }

            next LEN unless $color eq $segment[$instr_pos];
        }
        $found = $len;
        say $found if $testing;
        last;
    }
    return $found // scalar @chars;

}
my $long_barcode;
for my $line (@input) {
    $long_barcode .= $line;
    $ans->{1} += find_length($line);
}

# part 2:

$ans->{2} = find_length($long_barcode);

say $ans->{2};
### FINALIZE - tests and run time
is( $ans->{1}, 7954, "Part 1: " . $ans->{1} );
is( $ans->{2}, 1755, "Part 2: " . $ans->{2} );
done_testing();
say sec_to_hms(tv_interval($start_time));

### SUBS
sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

###########################################################

=pod

=head3 L<Day 4: Perilous Pier|https://adventofcode.com/2026/day/4>

=encoding utf8

Today was a tough one. I had the basic idea down for a solution but had to look up the details. Deducting one point for that.

Score: 1

=cut
