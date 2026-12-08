#! /usr/bin/env perl
# Advent of Code 2026 Day 8 - Word Pass - part 1
# https://adventofcode.com/2026/day/8
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum/;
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
my @indata;
for my $idx (0..$#input) {
    my ( $label, $payload ) = split(/:\s+/, $input[$idx]);
    $indata[$idx] = $payload;
}

my ( $seed, $start, $length) = @indata;
my @ary = (split(//,$seed));
my $pos = 0;
while (scalar @ary <=  $start + $length) {
    my @copy = @ary[$pos..$pos+$pos];
    my @new = (@ary , reverse (@copy));
    @ary = @new;
#    say "$pos " . join('', @ary) if $testing;
    $pos++;
}
my $ans->{1} = join('', @ary[($start-1) .. ($start - 2 + $length)]);


### FINALIZE - tests and run time
if (!$testing) {

is($ans->{1} , 'gngnvpfmrjnvgjpf', "Part 1: ". $ans->{1});
}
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

=head3 L<Day 8: Word Pass|https://adventofcode.com/2026/day/8>

=encoding utf8

Part 1 only for now.

Score: 1

=cut
