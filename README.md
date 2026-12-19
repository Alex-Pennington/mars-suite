# MARSCOM APP — Military Amateur Radio Station Communications Appliance

Open-source HF digital station software for the Amateur Radio Service: ALE, MIL-STD-188-110A data and digital voice, on one appliance.

**Start here: [marscom.app](https://marscom.app)** — what the appliance is, alpha sign-up, supported devices, roadmap, tutorials, and [Skywave Proofs](https://marscom.app/skywaves).

**Developer:** Alex Pennington (KY4OLB, formerly AAR4TE / NNN0VOC)  
**Contact:** projects@organicengineer.com

---

## How to get a station (alpha)

1. **Sign up** at [marscom.app](https://marscom.app). Check [Supported devices](https://marscom.app/devices) first.
2. **Use a spare device.** A Raspberry Pi or a PC kept just for the station. Never your everyday computer.
3. **Set it up from your status page.** Once you are approved, your page on marscom.app gives you one setup step for your device. On a Raspberry Pi it is a file for the SD card; the first boot does the rest.
4. **Nothing else to change.** The station connects out to us through its own tunnel. Nothing connects in, and you change nothing on your router.
5. **We run the checks.** We test the station from our side, and the results appear on your status page.

---

## Install from the command line

Use this to build the station software on a Linux PC. It is tested on Ubuntu 24.04 only. It took 14 to 18 minutes on a box with 4 cores and 8 GB of memory. Other releases are not tested yet.

**A plain run does not set up a radio.** You get the message core and the operator screen, and the box cannot transmit. To add a radio, run the same line with `--radio` (see step 13). That radio step is new and has not been run on a real radio yet. To join the alpha with a radio the tested way, sign up at [marscom.app](https://marscom.app) instead (see above).

1. **Get a PC for it.** Use a spare PC with Ubuntu 24.04, kept for the station.
2. **Check what you need.** You need about 6 GB of free disk space, an account that can use `sudo`, and an internet connection.
3. **Open a terminal.** On Ubuntu, press Ctrl+Alt+T.
4. **Type this line.** It copies the files. Do not add `--recursive`.

       git clone https://github.com/Alex-Pennington/mars-suite.git

5. **Type this line.** It builds the station software.

       bash mars-suite/install/build.sh

6. **Type your password when it asks.** It asks once, near the start.
7. **Wait.** Most of the time is compiling. Lines starting `build.sh: ==` show its progress.
8. **Check the last lines.** They start with `build.sh: done.` That means it worked.
9. **If a line says `build.sh: FAILED`,** it names the step. Fix what it says. Then type the `bash mars-suite/install/build.sh` line again. Running it again is safe. If you cannot fix it, report it (see the next section).
10. **If the last lines say there is no systemd user session,** log out and back in. Then type `systemctl --user enable --now appliance-core`.
11. **Give your station its call.** Use your own call in place of `YOUR-CALL`.

        ~/.local/bin/appliance-cli setup YOUR-CALL

12. **Open the operator screen.** In a browser on the same PC, go to http://127.0.0.1:4101/
13. **To set up a radio too (optional).** Type `bash mars-suite/install/build.sh --radio-list` to see the radio models. Then type the build line again with your model and its PTT line (`rts` or `dtr`), for example `bash mars-suite/install/build.sh --radio ft897d --ptt-line rts`. Run it as that line says, with the radio plugged in by USB and switched on. If the installer needs the ports or sound card named, add `--` and its flags at the end, for example `-- --cat-port /dev/serial/by-id/YOUR-LINK`. The last lines say what to do next. The radio step sets things up and keys nothing.

For options, and for what the build puts on your PC, read [install/README.md](install/README.md).

---

## Report a problem or ask a question

**Report a bug**

1. **Open the page.** Go to [mars-suite issues](https://github.com/Alex-Pennington/mars-suite/issues). You need a GitHub account.
2. **Click "New issue".**
3. **Choose "Bug Report".**
4. **Pick the repo.** In the box "Which repo does this belong in?" choose the part of the station the bug is about. If you are not sure, choose "Not sure". A failed install belongs in "mars-suite".
5. **Fill in the other boxes.** Most are required. They are:
   - "What Happened? (Actual Result)"
   - "Where Did It Happen? (Location/Context)"
   - "What Did You Expect? (Expected Result)"
   - "Reproduction Steps"
   - "Software Version"
   - "Operating System"
   - "System Hardware"

   For "Software Version", a build from `install/build.sh` is "Development Branch". Choose it, and write `installed with install/build.sh` in "Additional Context".
6. **For a failed install, paste this in "Logs/Screenshots".**
   - The `build.sh: FAILED` line, and the lines before it.
   - The output of `grep PRETTY_NAME /etc/os-release`
   - The output of `nproc`
   - The output of `free -h`
7. **Do not paste secrets.** Leave out passwords, keys, station cards and fingerprints.
8. **Click "Create".**

**Ask a question**

- Use the same issues page. Please don't open issues in the other repositories.

**Report in private**

- Alpha testers can also write to us from their status page on [marscom.app](https://marscom.app).

---

## Repositories

| Repository | What it is |
|------------|------------|
| [**mars-suite**](https://github.com/Alex-Pennington/mars-suite) | This page. The index, and the one place for issues. Releases will be published here. |
| [**mARScom**](https://github.com/Alex-Pennington/mARScom) | The appliance index: tested releases, evidence and the child repositories below. |
| [mARScom-modem](https://github.com/Alex-Pennington/mARScom-modem) · [mARScom-link](https://github.com/Alex-Pennington/mARScom-link) · [mARScom-station](https://github.com/Alex-Pennington/mARScom-station) | The station: modems and DSP; ALE, LQA and STANAG 5066; radio drivers, scanner, scheduling and transmit interlocks. |
| [mARScom-network](https://github.com/Alex-Pennington/mARScom-network) · [mARScom-apps](https://github.com/Alex-Pennington/mARScom-apps) | The message core: routing, queue, precedence, retries and receipts; sessions, ACP, files, BBS, forms, voice and the API host. |
| [mARScom-web](https://github.com/Alex-Pennington/mARScom-web) | The operator terminal and browser client. |
| [**gale-web-tutorials**](https://github.com/Alex-Pennington/gale-web-tutorials) | Operator tutorials for the station kiosk. |
| [**phoenix-wwv**](https://github.com/Alex-Pennington/phoenix-wwv) | WWV/WWVH time-signal detection, used for station timing. |
| [**openALE**](https://github.com/Alex-Pennington/openALE) | Fork of [dl3hc/openALE](https://github.com/dl3hc/openALE), used by the station for ALE receive. openALE began as a fork of PC-ALE (below). |

**MELPe voice:** the MELPe reference code is not part of any public repository. MARS members add it to their own station.

---

## Where it came from

These repositories are where the work started. They are kept for history; current development is in the repositories above.

- [PC-ALE](https://github.com/Alex-Pennington/PC-ALE) — clean-room ALE (MIL-STD-188-141B) and FS-1052 ARQ, December 2025. The origin of openALE.
- [greybeard-ale-public](https://github.com/Alex-Pennington/greybeard-ale-public) — the station. Archived; its code moved to the mARScom repositories.
- [phoenix_nest_mars](https://github.com/Alex-Pennington/phoenix_nest_mars) — the message core. Archived; its code moved to the mARScom repositories.
- [pennington_m110a_demod](https://github.com/Alex-Pennington/pennington_m110a_demod) — the MIL-STD-188-110A modem. Frozen; the modem now lives in [mARScom-modem](https://github.com/Alex-Pennington/mARScom-modem).

---

## Earlier work

Earlier public repositories from this project, no longer part of the station. They are archived (read-only).

- [brain_core](https://github.com/Alex-Pennington/brain_core): TCP wrapper around the Brain reference modem, for cross-modem testing
- [phoenix_sdr](https://github.com/Alex-Pennington/phoenix_sdr): original SDR monolith, split into the phoenix-* repos below
- [phoenix-kiss-fft](https://github.com/Alex-Pennington/phoenix-kiss-fft), [phoenix-sdr-core](https://github.com/Alex-Pennington/phoenix-sdr-core), [phoenix-waterfall](https://github.com/Alex-Pennington/phoenix-waterfall), [phoenix-sdr-net](https://github.com/Alex-Pennington/phoenix-sdr-net), [phoenix-sdr-utils](https://github.com/Alex-Pennington/phoenix-sdr-utils), [phoenix-reference-library](https://github.com/Alex-Pennington/phoenix-reference-library): the December 2025 Phoenix SDR suite
- [MARS_GIS](https://github.com/Alex-Pennington/MARS_GIS): QGIS project and Python scripts for FEMA region maps
- [MARS-History-Project](https://github.com/Alex-Pennington/MARS-History-Project): SME interview system for knowledge capture

---

## License

See the LICENSE file in each repository.

## Acknowledgments

- **Steve Hajducek (N2CKH)** — MS-DMT, MARS-ALE, Chief Army MARS staff for ALE/MIL-STD development, introduction to this project space
- **Charles Brain (G4GUO)** — brain_core reference implementation, PC-ALE, cross-modem interoperability validation
- **David Mills** — NTP driver36 architecture that inspired WWV detection design
- The MARS community

---

*Last updated: December 5, 2026*
