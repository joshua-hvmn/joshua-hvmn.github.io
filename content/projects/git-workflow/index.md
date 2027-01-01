+++
title = "git-workflow"
description = "Git subcommands that make your branching model the easy path, and your release exactly what you tested."
weight = 10
lane = 2
next = "Release flow"
still = "0:21"
demo_note = "Recorded in a throwaway repository. `git b pre` tags a release candidate that CI can build, and `git b finish` merges, tags and pushes in one go."
+++

It started as a set of git aliases. Now the commands know the flow: which branch a release starts from, what gets tagged, and where it all has to be merged back to.

## What it does

- **Any flow, as a file of settings.** git flow, GitHub flow and GitLab flow are built in, or you can write your own. Commit it as `.gitworkflow`, and everyone who uses the tool on that repository follows it.
- **Prereleases first.** `git b pre` tags `v1.3.0-rc.1` from the release branch and pushes only the tag, so your pipeline builds the real thing before anything reaches `main`.
- **All or nothing.** Finishing a release is one atomic push. If a step fails, everything is rolled back.
- **Warnings, not walls.** It tells you when you're committing on `main` or a version doesn't match, and only refuses if you ask it to be strict.

## Making its tests three times faster

CI runs the suite on Linux and macOS, from the source tree and against an installed copy. It had grown to over 6 minutes: one test at a time, and half of every test went to building the same repository from scratch. Now each file of tests builds it once, and all four combinations run side by side, with three tests per CPU. It's three because bats only looks for a free slot once a second, which would leave a single test per CPU idle about half the time. The same 161 tests now take [about 2 minutes](https://github.com/joshua-hvmn/git-workflow/pull/11).

## What's next

Support for Microsoft release flow, and neovim style release flow with nightly builds.
