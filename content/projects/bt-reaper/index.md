+++
title = "bt-reaper"
description = "Turns Bluetooth off once nothing has been connected for a while."
weight = 50
lane = 5
still = "0:18"
demo_note = "The real program, with a stand-in for the Bluetooth adapter and the clock moved forward an hour."
+++

A small POSIX sh script, running as a systemd user service. It checks Bluetooth every 30 seconds and turns it off when your timeout runs out.

## What it does

- **Waits for the last device.** The countdown starts when nothing is connected, and a new connection cancels it, so it never cuts off headphones mid-call.
- **Changes apply right away.** `bt-reaper set timeout 60` takes effect at the next check, with no restart.
- **Warns you first.** You get a notification about a minute before, and `bt-reaper reset` keeps it on.
- **Never needs root.** It runs as your user, and your desktop's Bluetooth switch shows the change.
