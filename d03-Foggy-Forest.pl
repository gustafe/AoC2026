#! /usr/bin/env perl
# Advent of Code 2026 Day 3 - Foggy Forest - complete solution
# https://adventofcode.com/2026/day/3
# https://gerikson.com/files/AoC2026/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum max/;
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
my $M;
my $row    = 0;
my $maxcol = 0;
for my $line (@input) {
    my $col = 0;
    for my $chr ( split( //, $line ) ) {
        $M->{$row}{$col}++ if $chr eq '#';
        $col++;
    }
    $maxcol = $col if $col > $maxcol;
    $row++;
}
dump $M if $testing;
my $maxrow = max( keys %$M );
my @squares;

# part 1
for my $R ( sort { $a <=> $b } keys %$M ) {
    for my $C ( sort { $a <=> $b } keys %{ $M->{$R} } ) {

        # we have a top-left corner, check out trees to the right
        for my $tr ( sort keys %{ $M->{$R} } ) {
            next unless $tr > $C;
            my $side = $tr - $C;

            # check down both sides
            if ( $M->{ $R + $side }{$C} and $M->{ $R + $side }{ $C + $side } )
            {
                push @squares,
                    [
                    [ $R,         $C ],
                    [ $R,         $C + $side ],
                    [ $R + $side, $C ],
                    [ $R + $side, $C + $side ]
                    ];
            }
        }
    }
}
my $ans->{1} = scalar @squares;

@squares = ();

for my $R ( sort { $a <=> $b } keys %$M ) {
    for my $C ( sort { $a <=> $b } keys %{ $M->{$R} } ) {

	# search for top-right corners in the quadrant to the right
	# and below of current top-left corner
        for my $r ( $R + 1 .. $maxrow ) {
            for my $c ( $C .. $maxcol ) {
                next unless $M->{$r}{$c};
                my $dr = $r - $R;
                my $dc = $c - $C;

                # check other corners
                # o/~ don't now much about geometry...
                if ($M->{ $R + $dr + $dc }{ $C + $dc - $dr } and    # bottom right
                    $M->{ $R + $dc }{ $C - $dr } ) {                # bottom left
                    push @squares,
                        [
                        [ $R,             $C ],
                        [ $R + $dr,       $C + $dc ],
                        [ $R + $dr + $dc, $C + $dc - $dr ],
                        [ $R + $dc,       $C - $dr ]
                        ];
                }
            }
        }
    }
}
$ans->{2} = scalar @squares;

### FINALIZE - tests and run time
is( $ans->{1}, 390,  "Part 1: " . $ans->{1} );
is( $ans->{2}, 2408, "Part 2: " . $ans->{2} );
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

=head3 L<Day 3: Foggy Forest|https://adventofcode.com/2026/day/3>

=encoding utf8

A part 2 with a literal twist! 

Score: 2

=cut
