#!/usr/bin/perl
# top_ips.pl - parse Apache combined access log
# Usage: top_ips.pl [-n 10] [logfile ...]   (reads STDIN if no file given)
use strict;
use warnings;
use Getopt::Long;

my $top = 10;
GetOptions('n=i' => \$top) or die "Usage: $0 [-n N] [logfile ...]\n";

my (%ips, %pages, %status, %errors);
my ($total, $bad) = (0, 0);

while (my $line = <>) {
    if ($line =~ /^(\S+) \S+ \S+ \[[^\]]+\] "(\S+) (\S+)[^"]*" (\d{3}) \S+/) {
        my ($ip, $method, $path, $code) = ($1, $2, $3, $4);
        $path =~ s/\?.*$//;              # strip query string
        $total++;
        $ips{$ip}++;
        $pages{"$method $path"}++;
        $status{$code}++;
        $errors{"$code $path"}++ if $code >= 400;
    } else {
        $bad++;
    }
}

die "No valid log lines found.\n" unless $total;

sub report {
    my ($title, $h, $n) = @_;
    print "\n== $title ==\n";
    my @keys = sort { $h->{$b} <=> $h->{$a} || $a cmp $b } keys %$h;
    splice(@keys, $n) if @keys > $n;
    printf "%7d  %s\n", $h->{$_}, $_ for @keys;
}

printf "Parsed %d requests (%d unparsable lines)\n", $total, $bad;
report("Top $top IP addresses", \%ips, $top);
report("Top $top requested pages", \%pages, $top);
report("HTTP status codes", \%status, scalar keys %status);
report("Top $top client/server errors (4xx/5xx)", \%errors, $top) if %errors;
