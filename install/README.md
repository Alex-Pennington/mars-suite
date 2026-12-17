# Build the station software on a Linux box

This builds MARSCOM APP's station software from its public repos and starts the message core and
the operator screen. It is tested on Ubuntu 24.04, where it took 14 to 18 minutes on a 4-core box
with 8 GB of memory, most of it compiling. Other Ubuntu and Debian releases are not tested yet.

**It does not set up a radio yet.** The box will run the operator screen and the message core, but
it cannot transmit. The radio side has no public installer for a member's station yet. To join the
alpha with a radio, sign up at [marscom.app](https://marscom.app) instead.

## What you need

- A PC kept for the station, with Ubuntu 24.04. 8 GB of memory is tested; a smaller box builds
  with fewer compile jobs and takes longer.
- About 6 GB of free disk space (the tested box had 4 GB of its disk in use after the build, Ubuntu itself included).
- An account that can use `sudo`, and an internet connection.

## Build it

Open a terminal and type:

    git clone https://github.com/Alex-Pennington/mars-suite.git
    bash mars-suite/install/build.sh

Use a plain `git clone`, without `--recursive`. mars-suite holds one private folder, `.ai-rules`,
that the build does not need.

It asks for your password for `sudo` near the start; every step that needs `sudo` comes before the
long compiles. It prints lines starting `build.sh: ==` as it works through its ten steps. It has
worked when the last lines start with `build.sh: done.`

If a line says `build.sh: FAILED`, it names the step. Fix what it says, then type the
`bash mars-suite/install/build.sh` line again. Running it again is safe: it keeps your settings,
your station and your messages. It does replace the amateur service table and the operator screen
with the versions it builds, as an installer does.

If the last lines say there is no systemd user session, log out and back in, then type
`systemctl --user enable --now appliance-core` before the steps below.

## Then

1. Give your station its call:

       ~/.local/bin/appliance-cli setup YOUR-CALL

   After you next log out and back in, plain `appliance-cli` works too.

   It makes your station's keys and card, and prints a fingerprint to read to your keymaster.
2. Open the operator screen in a browser on the same box: http://127.0.0.1:4101/
3. To keep the core running when nobody is logged in, type once:

       sudo loginctl enable-linger $USER

## What it puts on your box

| What | Where |
|---|---|
| The source code | `~/marscom/` (change it with `--dir`) |
| The message core and its command | `~/.local/bin/appliance-core`, `~/.local/bin/appliance-cli` |
| The core's settings | `~/.config/phoenix-nest-mars/appliance.conf` |
| Your messages, station book and logs | `~/.local/share/phoenix-nest-mars/` |
| gale-tx and the 110A modem | `~/.local/lib/greybeard-ale/`, `~/.local/bin/gale-tx` |
| The amateur service table | `/etc/greybeard-ale/services/amateur.json` |
| The operator screen | `/opt/gale/web/` |
| The core's service | `appliance-core`, a systemd service for your user |

It also installs the packages in `packages.txt` with apt.

## Options

    bash mars-suite/install/build.sh --help

- `--dir DIR`: clone the source code into DIR instead of `~/marscom`.
- `--jobs N`: compile N files at once. The default is your cores, but never more than one per 2 GB of
  memory, so a small box does not run out of memory.
- `--no-pc-ale`: skip PC-ALE 2.0, the ALE terminal.

## Which versions it builds

`pins` names each repo and the exact commit it builds. Those are the commits last tested on a bare
box. [docs/install-report.md](../docs/install-report.md) records that test.

## Problems

Report them in [mars-suite issues](https://github.com/Alex-Pennington/mars-suite/issues).
