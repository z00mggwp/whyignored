# Contributing

Everything is in `git-whyignored`. Run the tests with:

```sh
prove -j4 t
```

If `prove` is missing, as in Git for Windows: `for t in t/*.t; do perl $t; done`

To teach it a new mistake, add a guess to `guesses` and a line to `t/lines1.t`. A guess is a text and the rule that was probably meant. It may be wrong, because git is asked before anything is shown. It has to run with Perl 5.10 and without modules from CPAN.

`SEED=5 ROUNDS=500 perl t/referee.t` tries other random repositories.
