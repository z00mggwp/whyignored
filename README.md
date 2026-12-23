> **Note:** This project is no longer actively developed. The code and releases stay available.

# git whyignored

Your `.gitignore` does not work? This tells you why, and what to change.

![node_modules is still tracked, and a rule with a comment behind it does not match](docs/answer.png)

## Install

It is one file. It needs Perl, which comes with Git for Windows, and is already there on macOS and most Linux systems.

```sh
curl -fsSLo ~/git-whyignored https://github.com/z00mggwp/whyignored/releases/latest/download/git-whyignored
git config --global alias.whyignored '!perl ~/git-whyignored'
```

On Windows, run these two lines in Git Bash. After that it works in every terminal.

## Use

```sh
git whyignored FILE     # why is this ignored, or why not?
git whyignored          # look for mistakes in all rules of this repository
```

It only reads. Nothing in your repository is changed, it prints the commands for you.

## What it finds

**The file is not ignored although it should be**

- Git already tracks it. This is the usual reason, and changing `.gitignore` does not help.
- A comment behind the rule: `logs/ # mine`
- Spaces at the start, a tab at the end, quotes
- `logs\debug` instead of `logs/debug`
- `notes/` although `notes` is a file or a link
- `/temp` or `cache/tmp`, which do not count in folders below
- `out/*.o`, which does not reach into `out/a/b/`
- `.log` instead of `*.log`, `*.{log,tmp}`, two rules on one line, regular expressions
- The name of the repository in front: `my-project/dist`
- Capital and small letters
- `!` lines further down that bring the file back
- A `.gitignore` that git cannot read, because `echo dist > .gitignore` in Windows PowerShell writes UTF-16
- `.gitignore.txt`

**The file is ignored although it should not be**

It names the file and line of the rule, also from `.git/info/exclude` and your own rules for all repositories. If a `!build/keep/` does nothing because `build/` is ignored as a whole, it says so and writes the lines that do work.

## Why you can trust the answer

It does not have its own idea of how ignore rules work. It copies your rules into an empty temporary repository, puts the better line in, and asks your git. A line is only proposed if git then ignores the file.

The tests also make up random repositories with random mistakes, and compare every answer with what git really does. They run on Linux, macOS and Windows, and with Perl 5.10 and git 2.20.

`git check-ignore -v` is part of git and also names the rule that matches. It says nothing if none does, and that is when you need help.

## Limits

- It guesses what you meant. If two rules could have been meant, it names one.
- Without a file name it looks at the first 40 new files or folders.
- Files inside submodules: ask from inside the submodule.

## Help

A rule that it does not understand is the best report: [open an issue](https://github.com/z00mggwp/whyignored/issues) with the rule and the path. See [CONTRIBUTING.md](CONTRIBUTING.md).

[MIT](LICENSE)
