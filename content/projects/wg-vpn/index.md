+++
title = "wg-vpn"
description = "A WireGuard client manager with a kill-switch: if the tunnel drops, your traffic stops instead of leaking."
weight = 20
lane = 4
next = "Rewrite in Go"
still = "0:27"
demo_note = "Recorded in an isolated network with a real `ufw` firewall. NetworkManager and the tunnel are stand-ins, like in the project's own tests."
+++

It started as a toggle script, for switching the VPN off to play competitive Rocket League, and then switching it back on afterward without leaving the firewall in a mess.

## What it does

- **Blocks everything else.** With the VPN up, `ufw` only lets traffic out through the tunnel, to its endpoint, and to the local networks you allow.
- **Cuts old connections too.** With `conntrack-tools` installed, connections opened before the kill-switch are closed instead of living on outside the tunnel.
- **Puts things back.** If any step fails, it undoes the ones before it. Turning it off restores the firewall you had, even after a crash or a reboot.

## Testing that nothing gets through

A blocked packet and a broken test look the same: nothing arrives. So every "this is blocked" check first proves that the same traffic gets through with the kill-switch down. The suite runs against a real firewall in a container, so it can't touch the machine it's on.

## What's next

I'm starting a custom lesson-based rewrite in Go. After that: health checks, automatic restarts, and maybe obfuscation.
