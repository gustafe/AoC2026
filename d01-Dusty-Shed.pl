#! /usr/bin/env perl
# Advent of Code 2026 Day 1 - Dusty Shed - complete solution
# https://adventofcode.com/2026/day/1
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum product/;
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
my %freq;

for my $id (@input) {
    $freq{$id}++
}

my $top_3 = product((sort {$freq{$b} <=> $freq{$a}} keys %freq)[0,1,2]);
my $bot_3 = product((sort {$freq{$a} <=> $freq{$b}} keys %freq)[0,1,2]);
#say $top_3;
#say $bot_3;
							
### FINALIZE - tests and run time
is($top_3, 134626765,"Part 1: $top_3");
is($bot_3, 220355787,"Part 2: $bot_3");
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

=head3 L<Day 1: Dusty Shed|https://adventofcode.com/2026/day/1>

=encoding utf8

Eazy peazy 😉

Score: 2

=cut
