#! /usr/bin/env perl
# Advent of Code 2026 Day 2 - Fulminating Farmland - complete solution
# https://adventofcode.com/2026/day/2
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum any/;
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
my @instr = split( //, $input[0] );
my %freq;
for my $i (@instr) {
    $freq{$i}++;
}
my @dists = qw/r o y g b v/;

my %map;
# create a hash with the colors in the right position
for my $idx (0..$#dists) {
    $map{$dists[$idx]} = $idx
}

# we populate the entire frequency hash, needed for some test cases
for my $k ( keys %map ) { $freq{$k} = 0 unless defined $freq{$k} }


my $ans;

# part 1
my $curr  = 0;
my $steps = 0;
while (@instr) {
    my $next = shift @instr;
    say $next if $testing;
    my $delta = $map{$next} - $curr;
    say $delta if $testing;
    if ( $delta > 0 ) {
        $steps += $delta;
    } else {
        $steps += ( 6 + $delta );
    }
    say $steps if $testing;
    $curr = $map{$next};
}
$ans->{1} = $steps;

# part 2
$curr  = 0;
$steps = 0;
LOOP: while ( any { $_ > 0 } ( values %freq ) ) {
    for my $d ( 6, 5, 4, 3, 2, 1 ) {
        my $try = ( $curr + $d ) % 6;
        say join( ' ', ( $try, $dists[$try], $freq{ $dists[$try] } ) ) if $testing;
        if ( $freq{ $dists[$try] } > 0 ) {
            $freq{ $dists[$try] }--;
            $steps += $d;
            $curr = $try;
            say join( ' ', ( '->', $steps, $curr ) ) if $testing;
            next LOOP;
        } else {
            next;
        }
    }

}
$ans->{2} = $steps;
### FINALIZE - tests and run time
is( $ans->{1}, 3914, "Part 1: " . $ans->{1} );
is( $ans->{2}, 6451, "Part 2: " . $ans->{2} );
done_testing();
say sec_to_hms( tv_interval($start_time) );

### SUBS
sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

###########################################################

=pod

=head3 L<Day 2: Fulminating Farmland|https://adventofcode.com/2026/day/2>

=encoding utf8

Score: 2

Part 2 was harder than I had hoped it would be, but in the end I'm pretty happy with my solution.

=cut
