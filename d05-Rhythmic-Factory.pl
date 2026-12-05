#! /usr/bin/env perl
# Advent of Code 2026 Day 5 - Rhythmic Factory - complete solution
# https://adventofcode.com/2026/day/5
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum/;
use Data::Dump qw/dump/;
use Test::More;
use Time::HiRes qw/gettimeofday tv_interval/;
use POSIX;
#use Algorithm::Combinatorics qw(combinations, variations);
sub sec_to_hms;

my $start_time = [gettimeofday];
#### INIT - load input data from file into array

my $part2 = shift // 0;
my $testing = 0;
my @input;
my $file = $testing ? 'test.txt' : 'input.txt';
open( my $fh, '<', "$file" );
while (<$fh>) { chomp; s/\r//gm; push @input, $_; }

### CODE
# parse input
my @chars = split(//, $input[0]);
my $save = 1;
my $string = '';
my @buttons;
while (@chars) {
    my $chr= shift @chars;
    if ($chr eq '[') {
	$save = 1;
    } elsif ($chr eq ']') {
	push @buttons, $string;
	$string = '';
	$save = 0;
    } elsif ($save) {
	$string .= $chr
    }
}
dump @buttons if $testing;
sub append ; sub multiply; sub divide;
sub replace; sub to_oct; sub backspace;

# do a search over all possible key presses, record the values reached
my %seen;
my @queue = ([0,'']);  # initial value, keypresses to that value
my $ans;
while (@queue) {

    my $curr = shift @queue;
    my $idx=0;
    for my $instr (@buttons) {
	my $next = $curr->[0];
	my $path = $curr->[1];
	# do the math!
	if (    $instr =~ /^(\d)$/ )       { $next = append( $next, $1 ) }
	elsif ( $instr =~ /^\*(\d)$/ )     { $next = multiply( $next, $1 ) }
	elsif ( $instr =~ /^\/(\d)$/ )     { $next = divide( $next, $1 ) }
	elsif ( $instr =~ /^(\d)->(\d)$/ ) { $next = replace( $next, $1, $2 ) }
	elsif ( $instr eq 'oct' )          { $next = to_oct($next) }
	elsif ( $instr eq 'bksp' )         { $next = backspace($next) }
	$path .= $idx;
	# move on of we've seen this sum or the resulting value is too large
	next if ( $seen{$next} or length($next) >4 ); 
	$seen{$next} = $path;
	push @queue, [$next, $path];
	$idx++;
    }
}

# scan the results, gather values for each part
for my $sum (sort keys %seen) {
    $ans->{1} += $sum if length( $seen{$sum} )<=3;
    $ans->{2} += $sum;
}

### FINALIZE - tests and run time

if ($testing) {
    is( $ans->{1}, 4268,     "TEST Part 1: " . $ans->{1} );
    is( $ans->{2}, 35332647, "TEST Part 2: " . $ans->{2} );
} else {
    is( $ans->{1}, 27797,    "Part 1: " . $ans->{1} );
    is( $ans->{2}, 37974037, "Part 2: " . $ans->{2} );
}

done_testing();
say sec_to_hms(tv_interval($start_time));

### SUBS
sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

sub append {
    my ( $in, $op ) = @_;
    return $in == 0 ? $op : $in . $op;
}

sub multiply {
    my ( $in, $op ) = @_;
    return $in * $op;
}

sub divide {
    my ( $in, $op ) = @_;
    return floor( $in / $op );
}

sub replace {
    my ( $in, $op1, $op2 ) = @_;
    if ( $in == 0 ) {
        return $op2;
    } else {
        $in =~ s/$op1/$op2/g;
        return $in;
    }
}

sub to_oct {
    my ($in) = @_;
    return sprintf( "%o", $in );
}

sub backspace {
    my ($in) = @_;
    if ( length($in) > 1 ) {
        return substr( $in, 0, -1 );
    } else {
        return 0;
    }
}

###########################################################

=pod

=head3 L<Day 5: Rhythmic Factory|https://adventofcode.com/2026/day/5>

=encoding utf8

This was a fun one. I had a hard time figuring out part 2 and had to rework my solution quite heavily to solve it. 

Score: 2

=cut
