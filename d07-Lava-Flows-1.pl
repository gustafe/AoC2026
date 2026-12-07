#! /usr/bin/env perl
# Advent of Code 2026 Day 7 - Lava Flows - part 1 
# https://adventofcode.com/2026/day/7
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum min max/;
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
my %instr;
my @queue;
for my $line (@input) {
    if ( $line =~ /(.*) is at (.*)$/ ) {    # exact location
        $instr{$1} = { exact => $2 };
    } elsif ( $line =~ /(.*) is (.*) from (.*)$/ ) {    # relative
        $instr{$1} = { relative => { target => $3, distance => $2 } };
        push @queue, $1;

    } elsif ( $line =~ /(.*) is between (.*) and (.*)$/ ) {
        $instr{$1} = { between => { p1 => $2, p2 => $3 } };
        push @queue, $1;
    } else {
        die "can't parse $line";
    }
}

while (@queue) {
    my $curr = shift @queue;

    if ( exists $instr{$curr}->{relative} )
    {    # check if we can get a position from something known
        my $target = $instr{$curr}->{relative}{target};
        next unless $instr{$target};
        if ( exists $instr{$target}->{exact} ) {
            my ( $tx, $ty ) = split( /,/, $instr{$target}->{exact} );
            my ( $dx, $dy ) = split( /,/, $instr{$curr}->{relative}{distance} );
            my $pos = join( ',', ( $tx + $dx, $ty + $dy ) );

            if ( $curr eq 'SHOVEL' ) {
                $instr{$curr} = { exact => $pos };
                last;
            }
            delete $instr{$curr};
            $instr{$curr} = { exact => $pos };

        } else {
            push @queue, $curr;
        }
    } elsif ( exists $instr{$curr}->{between} )
    {    # check if we can find a position between 2 knowns
        my ( $p1, $p2 ) = map { $instr{$curr}->{between}{$_} } ( 'p1', 'p2' );
        if ( exists $instr{$p1}->{exact} and exists $instr{$p2}->{exact} ) {
            my ( $p1x, $p1y ) = split( /,/, $instr{$p1}->{exact} );
            my ( $p2x, $p2y ) = split( /,/, $instr{$p2}->{exact} );
            my $dx  = abs( $p1x - $p2x );
            my $dy  = abs( $p1y - $p2y );
            my $pos = join( ',', ( ( min( $p1x, $p2x ) + $dx / 2 ),
				   ( min( $p1y, $p2y ) + $dy / 2 ) ) );

            if ( $curr eq 'SHOVEL' ) {
                $instr{$curr} = { exact => $pos };
                last;
            }
            delete $instr{$curr};
            $instr{$curr} = { exact => $pos };
        } else {
            push @queue, $curr;
        }
    }
    if ($testing) {
        dump \%instr;
    }
}

my $ans = $instr{'SHOVEL'}->{exact};

### FINALIZE - tests and run time
is( $ans, '19882,18885', "Part 1: " . $ans );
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

=head3 L<Day 7: Lava Flows|https://adventofcode.com/2026/day/7>

=encoding utf8

A fun problem but I only had time for part 1 today.

Score: 1

=cut
