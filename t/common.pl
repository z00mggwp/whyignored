# Each case is a real repository. If a better line is proposed, it is put into the
# real .gitignore, and git has to agree.
use strict; use warnings;
use Test::More; use File::Temp qw(tempdir); use File::Path qw(make_path); use File::Basename qw(dirname); use Cwd qw(getcwd);

our $tool = getcwd() . '/git-whyignored';
our $home = tempdir(CLEANUP => 1);
$ENV{HOME} = $ENV{XDG_CONFIG_HOME} = $home; $ENV{GIT_CONFIG_NOSYSTEM} = 1; $ENV{GIT_CONFIG_GLOBAL} = "$home/none"; $ENV{NO_COLOR} = 1;
our $start = getcwd();
sub put { my ($f, $t) = @_; make_path(dirname($f)); open my $h, '>', $f or die "$f: $!"; binmode $h; print {$h} $t; close $h }
sub get { my ($f) = @_; open my $h, '<', $f or die "$f: $!"; binmode $h; local $/; <$h> }
sub g { system('git', '-c', 'user.name=t', '-c', 'user.email=t@example.com', @_) == 0 or die "git @_" }
sub ask { open my $p, '-|', $^X, $tool, @_ or die; local $/; my $t = <$p>; close $p; return (defined $t ? $t : '', $? >> 8) }

sub check_cases {
for my $c (@_) {
    my ($name, $rules, $files, $path, $code, $want) = @$c;
    my $d = tempdir(CLEANUP => 1); chdir $d; g('init', '-q', '.');
    put('.gitignore', $rules) if $rules ne '';
    ref $_ ? put(@$_) : put($_, 'x') for @$files;
    my ($out, $exit) = ask($path);
    like($out, $want, $name);
    is($exit, $code, "$name: exit code");
    if ($out =~ /^  (\S*\.gitignore) line (\d+) was probably.*?^    better  (.*?)\n/ms) {
        my ($f, $n, $better) = ($1, $2, $3);
        my @l = split /\n/, get($f); $l[$n - 1] = $better; put($f, join("\n", @l) . "\n");
        is(system('git', 'check-ignore', '-q', $path), 0, "$name: git agrees with \"$better\"");
    }
    if ($out =~ /at the end of (\S+):\n\n((?:    .*\n)+)/) {
        my ($f, $lines) = ($1, $2); $lines =~ s/^    //mg;
        put($f, get($f) . $lines);
        is(system('git', 'check-ignore', '-q', $path) >> 8, 1, "$name: git agrees with the exception");
    }
    chdir $start;
}

}
1;
