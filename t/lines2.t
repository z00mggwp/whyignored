use strict; use warnings; use Test::More;
require './t/common.pl';
our ($tool, $home, $start);

# name, .gitignore, files, question, exit code, what has to be in the answer
check_cases(
    ['braces',            "*.{log,tmp}\n",         ['x.tmp'],              'x.tmp',         1, qr/\{ \}.*better  \*\.tmp\n/s],
    ['two on a line',     "*.log *.tmp\n",         ['x.tmp'],              'x.tmp',         1, qr/Only one rule.*better  \*\.tmp\n/s],
    ['comma list',        "*.log, *.tmp\n",        ['x.log'],              'x.log',         1, qr/Only one rule.*better  \*\.log\n/s],
    ['extension only',    ".log\n",                ['x.log'],              'x.log',         1, qr/needs a \*.*better  \*\.log\n/s],
    ['regular expression', "^.*\\.log\$\n",        ['x.log'],              'x.log',         1, qr/regular expression.*better  \*\.log\n/s],
    ['two mistakes',      " logs\\debug # x\n",    ['logs/debug/x'],       'logs/debug',    1, qr/own line.*starts with a space.*separated with/s],
    ['brought back',      "*.log\n!keep.log\n",    ['keep.log'],           'keep.log',      1, qr/line 2 says !keep\.log.*The ! brings it back/s],
    ['windows lines',     "*.log\r\nlogs/\r\n",    ['x.log', 'logs/x'],    'logs',          0, qr/line 2 says logs\//],
    ['file with BOM',     "\xEF\xBB\xBF*.log\n",   ['x.log'],              'x.log',         0, qr/line 1 says \*\.log/],
    ['utf-16',            "\xFF\xFE*\0.\0l\0o\0g\0\r\0\n\0", ['x.log'],    'x.log',         1, qr/UTF-16.*PowerShell/s],
    ['folder is ignored', "build/\n!build/keep/\n", ['build/keep/a.txt'],  'build/keep/a.txt', 0, qr/whole folder build\/.*line 2 says !build\/keep\/, but that cannot help/s],
    ['file is missing',   "*.log\n",               [],                     'later.log',     0, qr/no such file/],
    ['odd name',          "*.log\n",               ["it's [1] \$x.log"],   "it's [1] \$x.log", 0, qr/^IGNORED/],
    ['deeper file wins',  "*.log\n",               ['a/x.log', ['a/.gitignore', "!x.log\n"]], 'a/x.log', 1, qr/a\/\.gitignore line 1 says !x\.log/],
    ['wrong in deeper',   "",                      ['a/b/x.log', ['a/.gitignore', "a/b/*.log\n/x.log\n"]], 'a/b/x.log', 1, qr/a\/\.gitignore line 2.*better  \*\*\/x\.log/s],
);
done_testing;
