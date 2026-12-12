# How alpha testing works, on the alpha build

## Issue

How do I become an alpha tester, and what happens to my PC?

## Environment

Alpha build, before and during first setup.

## Resolution

1. Sign up on marscom.app. Check the supported devices page first. Sign up makes your account, then asks about your station.
2. Use a dedicated device: a spare PC or a Raspberry Pi. It gets wiped. It must never be your everyday computer.
3. After approval, your status page gives you one setup step for your device. On a Raspberry Pi it is a file for the SD card, and the first boot does the rest. On a PC you run one command. After that the station runs hands-off.
4. The station connects out through its own tunnel. Nothing connects in, and you change nothing on your router.
5. The project runs code as root on the device, and tests the station from its side. The results appear on your status page.
6. Questions and bug reports go in the public mars-suite issues. Alpha testers can also write from their status page.

## Cause

Not applicable.

## Metadata

- ID: KB-0004
- State: Draft
- Audience: member
- Sources:
  - https://marscom.app/
  - mars-suite repository, README.md
- Last checked: 2026-12-12
- Related GUIDE page: none
