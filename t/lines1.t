use strict; use warnings; use Test::More;
require './t/common.pl';
our ($tool, $home, $start);

# name, .gitignore, files, question, exit code, what has to be in the answer
check_cases(
    ['plain rule',        "*.log\n",               ['a/x.log'],            'a/x.log',       0, qr/^IGNORED.*\.gitignore line 1 says \*\.log/s],
    ['no rule',           "*.log\n",               ['x.txt'],              'x.txt',         1, qr/No rule matches it/],
    ['comment at end',    "logs/  # mine\n",       ['logs/x'],             'logs',          1, qr/own line.*better  logs\/\n/s],
    ['leading space',     "  *.log\n",             ['x.log'],              'x.log',         1, qr/starts with a space.*now     <space><space>\*\.log/s],
    ['tab at the end',    "*.log\t\n",             ['x.log'],              'x.log',         1, qr/tab at the end.*\*\.log<tab>/s],
    ['quotes',            "\"my file.txt\"\n",     ['my file.txt'],        'my file.txt',   1, qr/Quotes/],
    ['backslash',         "logs\\debug\n",         ['logs/debug/x'],       'logs/debug',    1, qr/separated with \/.*better  logs\/debug\n/s],
    ['dot slash',         "./build\n",             ['build/x'],            'build',         1, qr/cannot start.*better  \/build\n/s],
    ['anchored',          "/temp\n",               ['a/b/temp/x'],         'a/b/temp',      1, qr/only right here/],
    ['middle slash',      "cache/tmp\n",           ['a/cache/tmp/x'],      'a/cache/tmp',   1, qr/in the middle/],
    ['folder only',       "notes/\n",              ['notes'],              'notes',         1, qr/this is a file.*better  notes\n/s],
    ['star is shallow',   "out/*.o\n",             ['out/a/b/x.o'],        'out/a/b/x.o',   1, qr/better  out\/\*\*\/\*\.o\n/],
);
done_testing;
