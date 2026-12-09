#! /usr/bin/env perl
# Advent of Code 2026 Day 9 - Peaceful Parlor - part 1
# https://adventofcode.com/2026/day/9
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
my $file = $testing ? 'map1.txt' : 'input.txt';
open( my $fh, '<', "$file" );
while (<$fh>) { chomp; s/\r//gm; push @input, $_; }

### CODE
my $Map;

sub dump_map;
sub print_cost;
sub char_at;

my $r=1;
for my $line (@input) {
    my $c=1;
    for my $chr (split(//, $line)) {
	$Map->{$r}{$c} = $chr;
	$c++;
    }
    $r++
}

dump $Map if $testing;

sub char_at {
    my ( $r, $c ) = @_;
    return $Map->{$r}{$c} ? $Map->{$r}{$c} : '#';
}

my $blocked = {N => sub { my ($r,$c) = @_; my $tile = char_at( $r-1, $c);
		   if ($tile =~ /[\#\-JL]/) { return 1 } else { return 0 } },
	       S => sub { my ($r,$c) = @_; my $tile = char_at( $r+1, $c);
		   if ($tile =~ /[\#\-7F]/) { return 1 } else { return 0 } },
	       E => sub { my ($r,$c) = @_; my $tile = char_at($r,$c-1);
		   if ($tile =~ /[\#\|7J]/) { return 1 } else { return 0 } },
	       W => sub { my ($r,$c) = @_; my $tile = char_at( $r, $c+1);
			 if ($tile =~ /[\#\|FL]/) { return 1 } else { return 0 } },
	      };
my $open = {N => sub { my ($r,$c) = @_; my $tile = char_at($r-1,$c);
		   if ($tile =~ /[\.\|7F]/) { return 1 } else { return 0 }	    },
	       S => sub { my ($r,$c) = @_; my $tile = char_at($r+1, $c);
		  if ($tile =~ /[\.\|LJ]/) { return 1 } else { return 0 }	    },
	       E => sub {  my ($r,$c) = @_;  my $tile = char_at($r, $c-1);
		   if ($tile =~ /[\.\-FL]/) { return 1 } else { return 0 }	       },
	       W => sub {  my ($r,$c) = @_;  my $tile = char_at($r, $c+1);
		   if ($tile =~ /[\.\-7J]/) { return 1 } else { return 0 }	       },};

my $can_connect = {N => sub { my ($r,$c) = @_; my $tile = char_at($r-1,$c);
		   if ($tile =~ /[\|7F]/) { return 1 } else { return 0 }	       },
	       S => sub {  my ($r,$c) = @_;  my $tile = char_at($r+1, $c);
		   if ($tile =~ /[\|LJ]/) { return 1 } else { return 0 }	       },
	       E => sub {  my ($r,$c) = @_;  my $tile = char_at($r,$c-1);
		   if ($tile =~ /[\-FL]/) { return 1 } else { return 0 }	       },
	       W => sub {  my ($r,$c) = @_;  my $tile = char_at($r, $c+1);
		   if ($tile =~ /[\-7J]/) { return 1 } else { return 0 }	       },};

	       
# walk the map, adding traces where possible

my $changes =1 ;
my $passes = 0;
while ( $changes != 0 ) {
    $changes = 0;
    for my $r ( sort { $a <=> $b } keys %$Map ) {
        for my $c ( sort { $a <=> $b } keys %{ $Map->{$r} } ) {
            next unless $Map->{$r}{$c} eq '.';

            # check known neighbors
            if (    $can_connect->{N}( $r, $c )  and $can_connect->{S}( $r, $c )  )
            {    # N-S
                $Map->{$r}{$c} = '|';
                say "added | at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $can_connect->{E}( $r, $c )  and   $can_connect->{W}( $r, $c )  )
            {    # E-W
                $Map->{$r}{$c} = '-';
                say "added - at ($r,$c)" if $testing;
                $changes++;

            } elsif ( $blocked->{N}( $r, $c ) and $blocked->{E}($r,$c)  )
            {
                $Map->{$r}{$c} = 'F'
                    if ($open->{S}( $r, $c )  and $open->{W}( $r, $c )  );
                say "added F at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $blocked->{N}( $r, $c )  and $blocked->{W}( $r, $c )  )
            {
                $Map->{$r}{$c} = '7'
                    if ($open->{S}( $r, $c )  and $open->{E}( $r, $c )  );
                say "added 7 at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $blocked->{S}( $r, $c )  and $blocked->{E}( $r, $c )  )
            {
                $Map->{$r}{$c} = 'L'
                    if ($open->{N}( $r, $c )  and $open->{W}( $r, $c )  );
                say "added L at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $blocked->{S}( $r, $c )  and $blocked->{W}( $r, $c )  )
            {

                $Map->{$r}{$c} = 'J'
		  if ($open->{N}( $r, $c )  and $open->{E}( $r, $c ) );
                say "added J at ($r,$c)" if $testing;
                $changes++;

                # implicit corners

            } elsif ( $can_connect->{N}( $r, $c )  and $can_connect->{E}( $r, $c )  )
            {
                $Map->{$r}{$c} = 'J';
                say "added J at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $can_connect->{N}( $r, $c )  and $can_connect->{W}( $r, $c )  )
            {
                $Map->{$r}{$c} = 'L';
                say "added L at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $can_connect->{S}( $r, $c )  and $can_connect->{E}( $r, $c )  )
            {
                $Map->{$r}{$c} = '7';
                say "added 7 at ($r,$c)" if $testing;
                $changes++;
            } elsif ( $can_connect->{S}( $r, $c )  and $can_connect->{W}( $r, $c )  )
            {
                $Map->{$r}{$c} = 'F';
                say "added F at ($r,$c)" if $testing;
                $changes++;

            }

	    # we can only go in one direction
	    # extend N or S?
	    elsif (all {$_ == 1} ( map {$blocked->{$_}($r,$c)} qw/E W/) and
		   ( $open->{N}($r,$c) or $open->{N}($r,$c))) {
		$Map->{$r}{$c} = '|';
                say "added | at ($r,$c)" if $testing;
                $changes++;
		
	    } elsif (all {$_ == 1} ( map {$blocked->{$_}($r,$c)} qw/N S/) and
		     ($open->{E}($r,$c) or $open->{W}($r,$c))) {
		$Map->{$r}{$c} = '-';
                say "added - at ($r,$c)" if $testing;
                $changes++;
		

	    }
	    elsif ($can_connect->{N}($r,$c) and $can_connect->{E}($r,$c) ) {
		$Map->{$r}{$c} = 'J';
                say "added J at ($r,$c)" if $testing;
                $changes++;
	    }
	    elsif ($can_connect->{N}($r,$c) and $can_connect->{W}($r,$c) ) {
		$Map->{$r}{$c} = 'L';
                say "added L at ($r,$c)" if $testing;
                $changes++;
	    }
	    elsif ($can_connect->{S}($r,$c) and $can_connect->{E}($r,$c) ) {
		$Map->{$r}{$c} = '7';
                say "added 7 at ($r,$c)" if $testing;
                $changes++;
	    }
	    elsif ($can_connect->{S}($r,$c) and $can_connect->{W}($r,$c) ) {
		$Map->{$r}{$c} = 'F';
                say "added F at ($r,$c)" if $testing;
                $changes++;
	    }
	    
	    
        }
    }
    $passes++;
    say "$passes passes, $changes changes" if $testing;

}
say "finished repairing map after $passes passes";
dump_map if $testing;
my $ans->{1} =  print_cost;

if ($testing ) {
    if ($file eq 'test1.txt') {
	is ($ans->{1}, 1853455, "test 1 ok");
    } elsif ($file eq 'test.txt') {

	is ( $ans->{1}, 290521, "test 0 ok")
    }
    
} else {
    is( $ans->{1}, '8068587192', "Part 1: ". $ans->{1});
}

### FINALIZE - tests and run time
# is();
done_testing();
say sec_to_hms(tv_interval($start_time));

### SUBS
sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

sub dump_map {
    for my $r (sort {$a<=>$b} keys %$Map) {
	for my $c (sort {$a<=>$b} keys %{$Map->{$r}}) {
	    print $Map->{$r}{$c} if defined $Map->{$r}{$c};
	}
	print "\n";
    }
}

sub print_cost {
    my %unit_cost = ('|'=> 2,
		     '-' => 3,
		     F=>5,
		     7=>7,
		     L=>11,
		     J=>13, '.'=>0 , '#'=>0);
    my $total = 0;
    for my $r (sort {$a<=>$b} keys %$Map) {
	for my $c (sort {$a<=>$b} keys %{$Map->{$r}}) {
	    next unless defined $Map->{$r}{$c};
	    my $factor = ( 1 + ($r-1) + ($c-1) * 1000 );
	    $total += $unit_cost{$Map->{$r}{$c}} * $factor;
	}

    }
    return $total;

}

###########################################################

=pod

=head3 L<Day 9: Peaceful Parlor|https://adventofcode.com/2026/day/9>

=encoding utf8

Again, only managed to solve part 1 today.

Score: 1

=cut
