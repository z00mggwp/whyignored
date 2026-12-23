# Random rules with random mistakes. What the tool says has to be what git does.
use strict; use warnings; use Test::More; use File::Temp qw(tempdir);
require './t/common.pl';
our ($tool, $home, $start);
srand($ENV{SEED} || 7);
my ($rounds, $wrong, $fixed, $missed) = ($ENV{ROUNDS} || 40, 0, 0, 0);
sub one { $_[rand @_] }
my @break = (sub { "$_[0]  # note" }, sub { " $_[0]" }, sub { "$_[0]\t" }, sub { "\"$_[0]\"" }, sub { (my $x = $_[0]) =~ tr{/}{\\}; $x }, sub { "./$_[0]" }, sub { "$_[0]/" }, sub { "/$_[0]" }, sub { $_[0] }, sub { "$_[0] *.zzz" });
for my $i (1 .. $rounds) {
    my $d = tempdir(CLEANUP => 1); chdir $d; g('init', '-q', '.');
    my @dirs = map { one('src', 'out', 'my data', 'x.y', 'lib') } 1 .. int(rand 4);
    my $file = one('a', 'b c', '[z]', 'log') . one('.log', '.txt', '');
    my $path = join '/', @dirs, $file;
    my ($ext) = $path =~ /(\.\w+)\z/;
    (my $plain = $path) =~ s/([\[\]])/\\$1/g; (my $name = $file) =~ s/([\[\]])/\\$1/g;
    my @right = ($plain, $name, @dirs ? ($dirs[0], $dirs[-1]) : (), $ext ? "*$ext" : ());
    my @lines = map { one(@break)->(one(@right)) } 1 .. 1 + int(rand 2);
    push @lines, '!' . one(@right) if rand() < .2;
    put('.gitignore', join('', map { "$_\n" } @lines)); put($path, 'x');
    my $git = system('git', 'check-ignore', '-q', $path) >> 8;
    my ($out, $exit) = ask($path);
    if ($exit != $git) { $wrong++; diag("git says $git, whyignored $exit\nrules: @lines\npath: $path\n$out") }
    if ($out =~ /^  \.gitignore line (\d+) was probably.*?^    better  (.*?)\n/ms) {
        $lines[$1 - 1] = $2; put('.gitignore', join('', map { "$_\n" } @lines));
        if (system('git', 'check-ignore', '-q', $path)) { $wrong++; diag("this fix does not work: $2 for $path") } else { $fixed++ }
    }
    elsif ($exit == 1 && $out !~ /brings it back/) { $missed++; diag("no idea about: " . join(' | ', @lines) . " for $path") }
    if ($out =~ /at the end of \S+:\n\n((?:    .*\n)+)/) {
        (my $l = $1) =~ s/^    //mg; put('.gitignore', join('', map { "$_\n" } @lines) . $l);
        if ((system('git', 'check-ignore', '-q', $path) >> 8) != 1) { $wrong++; diag("this exception does not work for $path:\n$l") }
    }
    chdir $start;
}
is($wrong, 0, "git agrees in $rounds random repositories");
diag("$fixed broken rules repaired, $missed not recognised");
done_testing;
