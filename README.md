# logi_fix

Restarts the Logi Options+ agent each time Spotlight Effects ends, so the keyboard keeps working.

## The problem

On Logi Options+ 2.9 under macOS 27, using **Spotlight Effects** (the pointer highlight on an MX Master's thumb button) leaves the keyboard slow and unreliable. It stays that way until the Options+ agent (`logioptionsplus_agent`) is stopped. macOS relaunches the agent by itself within seconds, and the keyboard is fine again until the next use.

Found on 2026-11-29. Why the effect breaks the keyboard isn't known. It isn't the agent's keystroke hook, which stays off during and after the effect. No public report of the bug turned up, and Logitech's download offered nothing newer than 2.9.

## What this does

A small program runs in the background from login. Five times a second it reads the list of programs listening to input. While Spotlight Effects shows, the agent switches on a pointer-movement listener (an event tap with mask `0x600003e`); when that switches off, the effect has ended and the program stops the agent. macOS starts a fresh one.

After each use of the effect, the mouse's custom buttons and gestures drop out for a few seconds while the agent restarts.

## Install

```
./install.sh
```

It builds the program with `swiftc` (Xcode's command line tools), copies it to `~/Library/Application Support/logi_fix`, and adds the login item `com.brianfrank.logi-fix`. Run it again after changing `logi_fix.swift`.

## Check it

```
tail ~/Library/Logs/logi_fix.log
```

Each use of the effect writes two lines: one when it starts, one when the agent is stopped.

## Remove

```
./uninstall.sh
```

Remove it when Logitech fixes the bug: use Spotlight Effects once with this uninstalled, and if the keyboard stays fine, it's no longer needed.

## If it stops working

An Options+ update may change the listener's mask. `logi_fix <minutes>` runs the program in a terminal for a trial. To find a new mask, list the agent's event taps before and during the effect (`CGGetEventTapList`) and look for the one that appears.
