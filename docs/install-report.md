# Installing from the command line on a bare Linux box

The install itself is [install/build.sh](../install/build.sh), with its guide in
[install/README.md](../install/README.md). This report is the evaluation behind it, and the record of
its last bare-box run.

Asked by Alex, 2026-12-17: *"investigate how users could install this software on a bare linux box
from the command line. this report should evaluate installation and setup from the command line to
the first transmission."* Scope he set the same day: the message core is included, and so is
pc-ale-2. A first transmission needs a real radio, so a box with no radio stops at install and setup.
Users can reach the public repos only.

Labels: **measured** means a command was run on the test box. **Read** means it was read in a file,
cited by path and line. Users can reach only the public repos, so every greybeard-ale citation is to
`greybeard-ale-public` at a57d42a, the commit in `install/pins`. greybeard-ale itself is private.

## The short answer

A user with only the public repos **can build** everything and **can start** the message core with
its operator screen, in about 15 minutes of machine time. They **cannot reach a first transmission**.
The radio side (the keying service, the station controller, the service tables, the receiver) has no
command-line install a member can follow. Those installers are written for our two stations, for an
SCU-17, or for files on saga or munin. The project's own route for a member is not a self-install:
sign up at marscom.app and run the one setup step from the status page, which opens the box to us for
testing (`README.md:27-32`).

## install/build.sh on a bare box (measured)

The last run of the script. Rerun it on a bare box whenever `install/pins` moves.

- DigitalOcean, Ubuntu 24.04.5 LTS, 4 cores, 8 GB, no first-boot profile. A normal user with
  passwordless sudo, reached by ssh, with a systemd user session.
- A copy of mars-suite's `install/` folder, then `bash install/build.sh`. No other step.
- At the pins in `install/pins`, it ran with 3 compile jobs (its limit for 8 GB) and finished with
  exit 0 in 852 s (14 min). Earlier runs of the script on the previous greybeard-ale-public pin, on
  fresh boxes of the same size, took 1006 s and 1050 s. None ran short of memory.
- After the run: the core ran as the user's service, "ready to run"; the operator screen answered
  HTTP 200 on 127.0.0.1:4101; 4 GB of the disk was in use, Ubuntu included.
- `appliance-cli setup AAR4XX` set the call and made the keys. The core then stayed up with no
  restarts (finding 4 does not occur: the script sets `captures` first).
- `appliance-cli` was not on the PATH in the same login (finding 9). The script and the guide give
  its full path.
- A second run on the same box (an earlier version of the script, on the previous pin) finished
  with exit 0 in 398 s. The station call and every setting were kept, and the core came back up.

## The first run, by hand

Before the script existed, the steps below were run by hand on bare boxes, to find what a user has to
do. The findings come from these runs.

### The test box (measured)

- DigitalOcean, Ubuntu 24.04.5 LTS, no first-boot profile. A normal user `op` with sudo, reached by
  ssh.
- First box: 4 cores, 8 GB. It ran out of memory in the core installer (finding 3). Second box:
  8 cores, 64 GB.
- Only these public repos, cloned over HTTPS with no login:
  - `greybeard-ale-public` main at 7ab3ac4
  - `phoenix_nest_mars` `feat/appliance-core` at 34272b7
  - `pc-ale-2` main at 7c6b847

### What a user had to do, step by step (measured)

| # | Step | Result | Time (8 cores) |
|---|---|---|---|
| 1 | `git clone` greybeard-ale-public; `cmake -S . -B build && cmake --build build` (README) | Fails: no compiler or cmake. The README names no packages | |
| 2 | `apt install build-essential cmake`, build again | Builds. No receiver: "SDRplay API not found", "librtlsdr not found" | 40 s (67 s on 4 cores) |
| 3 | `tools/m110a_tx/build.sh` (the 110A modem; named in the core's README and `docs/gale-tx.md`) | Builds `m110a_tx_file` and `m110a_rx` | 24 s |
| 4 | Clone the core; quick start: `apt install build-essential cmake libsqlite3-dev libssl-dev`; `packaging/install.sh` | Fails: "Could NOT find ZLIB". The quick start's list is short by two packages | |
| 5 | Add `zlib1g-dev libexpat1-dev`, run `packaging/install.sh` again | Builds, tests pass, installs for the user | 455 s |
| 6 | `systemctl --user enable --now appliance-core`; `appliance-cli setup AAR4XX` | Call set, keys and card made. Then the core **restarts every 5 s**: "--station needs --tx-mode and --captures" | |
| 7 | Edit `appliance.conf`: `captures`, and `tx-cmd` as the full path to `tools/gale_tx.py` | `--check` says "ready to run"; the core stays up | |
| 8 | `apt install python3-numpy python3-scipy` (gale-tx needs them; named in the core's README and `docs/gale-tx.md:858`) | Installed | |
| 9 | Copy `plans/services/amateur.json` into `/etc/greybeard-ale/services/` by hand, as root | The core reads the amateur service | |
| 10 | `apt install nodejs npm` (Node 18); `npm ci && npm run build` in `apps/gale-web`; copy `dist/` to `/opt/gale/web`; add `web-port`/`web-root` to `appliance.conf` | Builds and passes its offline check. The core serves the screen: HTTP 200 on 127.0.0.1:4101 | 4 s |
| 11 | `install_gale_key.sh` (keying) | Needs an SCU-17: `--ptt-line` "must match switch S1001 in the SCU-17", and `--scu17-serial` is required | |
| 12 | `install_rx_sched.sh` (station controller) | Renders a unit for "the host that holds the FT-897D" | |
| 13 | pc-ale-2: `git clone --recursive` | Fails on `.ai-rules` (private `greybeard-ai-rules`). `greybeard-ale-public/` is left empty, and `phoenix_nest_mars/` is checked out at a commit other than its pin | |
| 14 | pc-ale-2: `scripts/build-core.sh`, `build-ale.sh`, `build-host.sh` | `build-core.sh` fails ("no CMakeLists.txt") until `git submodule update --init --force greybeard-ale-public`. Then all three build and their tests pass | 137 s, 95 s, 115 s |

After step 10 the core's own check still says: "the controller's socket isn't there: until
greybeard-ale's gale-rx runs, bursts stay written". That is where a box with no radio stops.

## Findings

Each is a problem found and left as it is. Nothing was changed in any repo.

### Install and setup (measured)

1. **The greybeard-ale-public README names no packages.** `README.md:37` gives only the cmake line. A bare
   box needs `build-essential` and `cmake`. For a receiver it also needs librtlsdr or the SDRplay
   API. The SDRplay API is not redistributable, and Alex installs it by hand (`ROADMAP.md:816`).
2. **The core's quick start lists too few packages.** It names `build-essential cmake
   libsqlite3-dev libssl-dev`. The build also needs `zlib1g-dev` and `libexpat1-dev`
   (`src/appliance-core/CMakeLists.txt:24-25` on `feat/appliance-core`).
3. **The core installer can freeze a small box.** `packaging/install.sh:62` runs `cmake --build
   "$BUILD" -j` with no number, so every compile job starts at once. On 4 cores and 8 GB the box
   swapped to a load of 53 and stopped answering ssh. A member's Pi or small PC would do the same.
4. **The setup form leaves the core in a restart loop.** The quick start says a member "never edits
   a file". After `appliance-cli setup`, the service exits every 5 s until the user edits
   `captures` (and `tx-cmd`) in `appliance.conf`.
5. **No member-facing step installs gale-tx.** The core's settings expect `gale-tx` on the PATH.
   The public `scripts/install_dev_modem.sh` does put it in `~/.local/bin` and builds the modem, but
   its header says it is "on saga, for dev and test work", and no README or quick start points a user
   to it. Read, not run: had it run before the core installer, the installer would have filled in
   `tx-cmd` (quick start, section 2). On the test box the user had to find `tools/gale_tx.py` and give
   its full path.
6. **No public route installs service tables.** Without them "every send is refused". The only
   installer that writes them is `scripts/install_rx_root_gangleri.sh`. `docs/services.md:263` says
   the installer copies public tables from the repo. A user must copy them by hand as root.
7. **gale-web has no install step for a member.** Building it, copying `dist/` to `/opt/gale/web`
   and turning on `web-port` in the settings were all manual. It built with Ubuntu 24.04's Node 18.
   The pin `deploy/runtimes/node-linux-x64.pin` gives Node 20 or later as what `@playwright/test`
   needs.
8. **pc-ale-2 cannot be cloned the usual way.** Its `.gitmodules` points `.ai-rules` at the private
   `greybeard-ai-rules`. `git clone --recursive` fails there. It leaves `greybeard-ale-public/` empty, and
   `build-core.sh`'s own `git submodule update --init` does not fill it. A plain clone,
   then `git submodule update --init greybeard-ale-public phoenix_nest_mars`, avoids it. Its README
   has no build steps, and it has no install or run step yet. mars-suite has the same private
   `.ai-rules` submodule (branch `project/mars-suite`), so its guide says to clone without
   `--recursive`.

9. **The core's command is not on the PATH after a first install.** Ubuntu adds `~/.local/bin` to
   the PATH at login, and only when the folder exists then. On a new account it does not, so
   `appliance-cli` is "command not found" until the user logs in again.

### From setup to first transmission (read; needs a radio)

10. **Keying is tied to one radio interface.** `install_gale_key.sh` requires `--scu17-serial` in
   every case, and a PTT line that "must match switch S1001 in the SCU-17"
   (`scripts/install_gale_key.sh:7` and following). It offers CAT PTT (`--cat-ptt on`) in place of the
   line, but still requires the SCU-17 serial, and its udev rules name the SCU-17's ports. A station
   with another interface (an Icom's built-in USB audio, a SignaLink) has no documented route. The
   public `plans/radios/` holds tables for seven radios; the keying installer serves the SCU-17.
11. **The station controller is installed for Gangleri.** `install_rx_sched.sh` installs gale-rx on
    "the host that holds the FT-897D" (`scripts/install_rx_sched.sh:4`). Its root steps are in
    `install_rx_root_gangleri.sh`. Without gale-rx the core writes bursts and nothing keys them.
12. **The station scripts are written for our machines.** `station_setup.sh:75-77` holds Gangleri's
    disk serial, its Dell model and its hostname. `become_gangleri.sh:21-22` refuses any other disk
    or model. `install_core.sh:4` runs "from munin over ssh". `deploy_station.sh` reads per-station
    maps and the station file sets on saga (`scripts/deploy_station.sh:14-20`). None can be used from
    the public repos alone.
13. **The first keyed transmission goes through kiosk steps.** `docs/gale-tx.md:853-906` sets the
    order: install gale-key, connect a dummy load, replug the SCU-17, set the call, make the
    dummy-load step, bench-key, confirm PTT, then the first on-air step. The first on-air step is
    "attested by an agent" before `ON_AIR_ENABLED` exists. A member installing alone has no agent to
    attest it.

### What the project has planned (read)

- The tester route is not a self-install. `marscom-setup.sh` (PC) and `vendor-data` (Pi) set up only
  a tunnel, an ssh user and the SDR tools, so that we can test the station from our side
  (`deploy/tester-pc/README.md`, `deploy/tester-card/README.md`).
- The roadmap rehearses install, upgrade and rollback "on a clean box, once, against the finished
  system", and says boxes reach members by Alex shipping them or installing over the MARS VPN
  (`ROADMAP.md:812-814`).

## What a command-line install to first transmission would need

Inference, from the findings above. It is not a plan. `install/build.sh` now covers the package list,
the job limit, the settings the setup form left out, gale-tx, the amateur table and gale-web, with
stand-ins for findings 3 to 7 until the owning repos have those steps. What is still missing:

- In the owning repos, the steps the script stands in for: complete package lists in each README,
  a job limit in the core installer, a first start that needs no file edit after the setup form, and
  public install steps for gale-tx, the service tables and gale-web.
- One public installer for the radio side: gale-rx and gale-key from a radio table, not from SCU-17
  or Gangleri settings.
- A first on-air step a member can complete at their own station.
- pc-ale-2 and mars-suite cloneable with `--recursive` by a user with no access to private repos.
- Runs of the script on other releases (Ubuntu 22.04, Debian 12) and on a Raspberry Pi.
