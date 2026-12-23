use strict; use warnings; use Test::More; use File::Temp qw(tempdir);
require './t/common.pl';
our ($tool, $home, $start);

# ---- tracked files
{
    my $d = tempdir(CLEANUP => 1); chdir $d; g('init', '-q', '.');
    put('node_modules/a.js', 'x'); put('node_modules/b.js', 'x'); put('.env', 'x'); put('ok.txt', 'x');
    g('add', '-A'); g('commit', '-qm', 'x');
    put('.gitignore', "node_modules/\n.env\n"); put('late.log', 'x'); g('add', '-f', 'late.log'); put('.gitignore', "node_modules/\n.env\n*.log\n");
    my ($out, $exit) = ask('node_modules/');
    like($out, qr/already tracks 2 files in it.*git rm -r --cached node_modules\n.*git commit/s, 'tracked folder'); is($exit, 1, 'exit code');
    ($out) = ask('.env'); like($out, qr/already tracks this file.*git rm --cached \.env\n.*change the password/s, 'tracked file');
    ($out) = ask('late.log'); like($out, qr/never committed/, 'added but not committed');
    ($out) = ask('ok.txt'); like($out, qr/Git tracks it, and there is no rule/, 'tracked without a rule');
    ($out, $exit) = ask(); like($out, qr/4 files are tracked although a rule ignores them/, 'survey finds tracked files'); is($exit, 1, 'survey: exit code');
    system('git rm -r -q --cached node_modules .env late.log');
    ($out, $exit) = ask('node_modules', '.env', 'late.log'); is($exit, 0, 'ignored after the advice');
    ($out, $exit) = ask(); like($out, qr/Nothing wrong/, 'survey is quiet'); is($exit, 0, 'survey: exit code');
    chdir 'node_modules'; ($out) = ask('a.js', '../.env'); like($out, qr/IGNORED  node_modules\/a\.js.*IGNORED  \.env/s, 'from a folder below');
    ($out) = ask("$d/node_modules/a.js"); like($out, qr/IGNORED  node_modules\/a\.js/, 'full path');
    chdir $start;
}
# ---- files with the wrong name, own name of the repository, other places for rules
{
    my $d = tempdir(CLEANUP => 1); mkdir "$d/shop"; chdir "$d/shop"; g('init', '-q', '.');
    put('.gitignore.txt', "*.log\n"); put('x.log', 'x'); put('dist/x', 'x');
    my ($out) = ask('x.log'); like($out, qr/\.gitignore\.txt line 1 says.*only reads files called \.gitignore/s, '.gitignore.txt');
    unlink '.gitignore.txt'; put('.gitignore', "shop/dist\n");
    ($out) = ask('dist'); like($out, qr/its own name "shop".*better  \/dist\n/s, 'name of the repository');
    ($out) = ask(); like($out, qr/a rule does not reach dist\//, 'survey finds a rule that misses');
    put('.git/info/exclude', "dist\n"); ($out) = ask('dist'); like($out, qr/^IGNORED.*\.git\/info\/exclude line 1/s, 'info/exclude');
    put('.git/info/exclude', ''); put("$home/git/ignore", "# mine\ndist\n"); ($out) = ask('dist'); like($out, qr/^IGNORED.*git\/ignore line 2/s, 'rules for all repositories');
    unlink "$home/git/ignore";
    mkdir 'sub'; chdir 'sub'; g('init', '-q', '.'); put('x', 'x'); chdir '..';
    ($out) = ask('sub/x'); like($out, qr/repository of its own/, 'nested repository');
    SKIP: {
        skip 'no links here', 2 if $^O =~ /MSWin32|msys|cygwin/;
        put('.gitignore', "node_modules/\n"); mkdir "$d/real"; symlink "$d/real", 'node_modules';
        ($out) = ask('node_modules'); like($out, qr/a link is not a folder.*better  node_modules\n/s, 'link to a folder');
        put('.gitignore', "*.LOG\n"); g('config', 'core.ignorecase', 'false');
        ($out) = ask('x.log'); like($out, qr/Capital.*better  \*\.log\n/s, 'capital letters');
    }
    chdir $start;
}
{
    my $d = tempdir(CLEANUP => 1); chdir $d;
    my ($out, $exit) = ask('x'); is($exit, 2, 'no repository');
    chdir $start;
}
# ---- as a git command, and as an alias, from a folder below
{
    my $d = tempdir(CLEANUP => 1); chdir $d; g('init', '-q', '.');
    put('.gitignore', "*.log\n"); put('a/x.log', 'x'); chdir 'a';
    my $run = sub { my $t = `$_[0]`; defined $t ? $t : '' };
    (my $dir = $tool) =~ s{/[^/]+\z}{};
    { local $ENV{PATH} = "$dir:$ENV{PATH}"; like($run->('git whyignored x.log'), qr/^IGNORED  a\/x\.log/, 'git whyignored, from PATH') }
    # The commands it prints have to work from here
    my ($out) = ask('x.log'); my ($cmd) = $out =~ /^    (git add .*)/m;
    is($cmd, 'git add -f x.log', 'the command fits the folder'); is(system($cmd), 0, 'and it works');
    put('../b/y.log', 'x'); ($out) = ask('../b/y.log'); ($cmd) = $out =~ /^    (git add .*)/m;
    is($cmd, 'git add -f ../b/y.log', 'also for another folder'); is(system($cmd), 0, 'and it works');
    ($out) = ask('x.log'); like($out, qr/    git rm --cached x\.log\n/, 'git rm too');
    system('git rm -q --cached x.log');
    like($run->("git -c alias.why='!perl \"$tool\"' why x.log"), qr/^IGNORED  a\/x\.log/, 'as an alias');
    chdir $start;
}
done_testing;
