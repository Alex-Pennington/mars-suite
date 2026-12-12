# Why the station screen looks like a terminal, on the alpha build

## Issue

Why does the station look like an old green-screen terminal? Is there anything behind it?

## Environment

Alpha build, any service, any screen.

## Resolution

- The screen is the top layer, not the station. The work is in the signalling and the controllers: ALE, the data modems, STANAG 5066, and the controllers that choose the radio, the channel and the time to key.
- The station is built in the layers of MIL-STD-187-721D. A program talks only to the layer next to it.
- The screen talks only to the message core. The core never reaches the radio's CAT or PTT. It hands a message to the station controller, which builds the burst and keys the radio.
- The screen is text because that makes every screen scriptable and testable. A test script presses the same keys an operator would and reads the screen's text back, so one script proves a change.
- Another interface could use the same core. Nothing in the station needs this screen.

## Cause

The look is a testing choice. It is not a limit of the station.

## Metadata

- ID: KB-0003
- State: Draft
- Audience: member
- Sources:
  - https://marscom.app/why-a-terminal
- Last checked: 2026-12-12
- Related GUIDE page: none
