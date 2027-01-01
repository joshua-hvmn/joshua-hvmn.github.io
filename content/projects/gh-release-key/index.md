+++
title = "gh-release-key"
description = "A GitHub CLI extension that gives each repository its own signing key, so one leak never means all of them."
weight = 30
lane = 6
still = "0:25"
demo_note = "From the recorded trial run on a real repository, cut down to the dry run and the run that worked, with typing sped up. [Every step, failures included, is in the repository](https://github.com/joshua-hvmn/gh-release-key/blob/main/docs/trial-run.md)."
links = [{ name = "The notation, specified", url = "https://github.com/joshua-hvmn/gh-release-key/blob/main/docs/notation.md" }]
+++

Signing releases in CI usually means putting a key where CI can reach it. If that key signs all your projects, one careless workflow can lose the lot. With gh-release-key, the key for each repository exists in one place: that repository's `release` environment on GitHub, which waits for your approval before a job can read it.

```sh
gh extension install joshua-hvmn/gh-release-key
gh release-key new you/your-repo
```

## What it does

- **One master key, one subkey per repository.** People trust a single fingerprint. A leak means revoking one subkey, not your identity.
- **The key says what it's for.** Your master key's signature on each subkey names the one repository it signs for, so anyone verifying a release can reject one signed with another project's key.
- **No copy left behind.** The new key is protected from the moment it's made, tested the way CI will use it, sent to GitHub, and then deleted from your machine.
- **Undone if it fails.** Publishing is the one step that can't be reversed, so it comes last.
