#! /usr/bin/env perl
# Advent of Code 2026 Day 10 - Icy Expanse - part 1
# https://adventofcode.com/2026/day/10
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
my @maps;
my $id = 0;
my $r  = 1;
for my $line (@input) {

    if ( length($line) == 0 ) {
        $id++;
        $r = 1;
        next;
    }
    my $c = 1;
    for my $chr ( split( //, $line ) ) {
        $maps[$id]->{$r}{$c} = $chr;
        $c++;
    }
    $r++;

}
my @robots;
my @shelters;

for my $idx ( 0 .. $#maps ) {
    my $map      = $maps[$idx];
    my $robots   = 0;
    my $shelters = 0;
    for my $r ( sort { $a <=> $b } keys %$map ) {
        for my $c ( sort { $a <=> $b } keys %{ $map->{$r} } ) {
            if ( $map->{$r}{$c} eq '@' ) {
                $robots[$idx]->[$robots] = [ $r, $c ];
                $robots++;

            } elsif ( $map->{$r}{$c} eq 'S' ) {
                $shelters[$idx]->[$shelters] = [ $r, $c ];
                $shelters++;
            }
            print $map->{$r}{$c} if $testing;
        }
        print "\n" if $testing;
    }
    print "\n" if $testing;
}
sub find_path;

my @sums;
for my $idx ( 0 .. $#maps ) {
    for my $jdx ( 0 .. scalar @{ $robots[$idx] } - 1 ) {
        my $steps = find_path(
            $maps[$idx],
            $robots[$idx]->[$jdx],
            $shelters[$idx]->[$jdx]
        );
        $sums[$idx] += $steps;
        say "map $idx robot / shelter $jdx: $steps" if $testing;
    }
}
my $ans->{1} = product(@sums);


### FINALIZE - tests and run time
is( $ans->{1}, 48932352000, "Part 1: " . $ans->{1} );

done_testing();
say sec_to_hms(tv_interval($start_time));

### SUBS
sub find_path {
    my ( $map, $start, $end ) = @_;
    my @queue = ($start);
    my $seen->{ $start->[0] }{ $start->[1] } = 1;
    my $path;

    while (@queue) {
        my $curr = shift @queue;

        # try to move
        for my $dir ( [ -1, 0 ], [ 1, 0 ], [ 0, -1 ], [ 0, 1 ] ) {
            my $try = [ $curr->[0] + $dir->[0], $curr->[1] + $dir->[1] ];
            next if $seen->{ $try->[0] }{ $try->[1] };
            next if  $map->{ $try->[0] }{ $try->[1] } eq '#';
            $path->{ join( ',', @$try ) } = $curr;
            if ( $try->[0] == $end->[0] and
		 $try->[1] == $end->[1] ) { # reached goal, count 
                my $steps = 0;
                my $prev  = $path->{ join( ',', @$try ) };
            PATH: while (1) {
                    if (    $prev->[0] == $start->[0]
                        and $prev->[1] == $start->[1] )
                    {
                        $steps++;
                        last PATH;
                    }
                    $steps++;
                    $prev = $path->{ join( ',', @$prev ) };
                }
                return $steps;
                last;

            }
            push @queue, $try;
            $seen->{ $try->[0] }{ $try->[1] }++;
        }
    }
}

sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

###########################################################

=pod

=head3 L<Day 10: Icy Expanse|https://adventofcode.com/2026/day/10>

=encoding utf8

Part 2 will have to wait, I have quite a backlog now!

Score: 1

=cut
