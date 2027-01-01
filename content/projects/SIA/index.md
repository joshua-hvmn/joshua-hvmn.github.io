+++
title = "SIA"
description = "Private AI chat and web search on your own machine, set up and run by one shell script."
weight = 40
lane = 1
next = "Hardware detection"
still = "0:04"
demo_note = "Recorded in SIA's own test mode, where `docker` only prints what it would do."
+++

Running a model locally is easy. Running it with a decent chat interface, web search that doesn't track you, and HTTPS in front is six services that all need to agree with each other. SIA sets up Ollama, Open WebUI, SearXNG, Valkey and Caddy with Docker Compose, on CPU, NVIDIA or AMD.

## What it does

- **Menus or commands.** `./sia` opens a menu. Everything in it is also a command, so you can script it.
- **Looks after its settings.** It generates the secret key, replaces a damaged one, and changes settings without you editing files by hand.
- **Nothing but a POSIX shell and Docker.** It's written in plain `sh`, including the menus.

## What's next

The next release detects your hardware, tunes the model settings to it, and adds service profiles, so you only run the parts you use. I will be adding tests, a Makefile, and releases signed by [gh-release-key](/projects/gh-release-key).
