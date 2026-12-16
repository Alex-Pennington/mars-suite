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

## Report a problem or ask a question

- **Public:** questions and bug reports go in **[mars-suite issues](https://github.com/Alex-Pennington/mars-suite/issues)**: one place, whatever part of the station it is about. Please don't open issues in the other repositories. You need a GitHub account.
- **Private:** alpha testers can also write to us from their status page on [marscom.app](https://marscom.app).

---

## Repositories

| Repository | What it is |
|------------|------------|
| [**mars-suite**](https://github.com/Alex-Pennington/mars-suite) | This page. The index, and the one place for issues. Releases will be published here. |
| [**greybeard-ale-public**](https://github.com/Alex-Pennington/greybeard-ale-public) | The station: ALE scan and link, 110A/110D modems, Codec2 voice, the operator kiosk, deploy tools. |
| [**phoenix_nest_mars**](https://github.com/Alex-Pennington/phoenix_nest_mars) | The station's message core: message store, precedence queue, retries and acks. Current work is on branch [`feat/appliance-core`](https://github.com/Alex-Pennington/phoenix_nest_mars/tree/feat/appliance-core). |
| [**gale-web-tutorials**](https://github.com/Alex-Pennington/gale-web-tutorials) | Operator tutorials for the station kiosk. |
| [**phoenix-wwv**](https://github.com/Alex-Pennington/phoenix-wwv) | WWV/WWVH time-signal detection, used for station timing. |
| [**openALE**](https://github.com/Alex-Pennington/openALE) | Fork of [dl3hc/openALE](https://github.com/dl3hc/openALE), used by the station for ALE receive. openALE began as a fork of PC-ALE (below). |

**MELPe voice:** the MELPe reference code is not part of any public repository. MARS members add it to their own station.

---

## Where it came from

These repositories are where the work started. They are kept for history; current development is in the repositories above.

- [PC-ALE](https://github.com/Alex-Pennington/PC-ALE) — clean-room ALE (MIL-STD-188-141B) and FS-1052 ARQ, December 2025. The origin of openALE.
- [pennington_m110a_demod](https://github.com/Alex-Pennington/pennington_m110a_demod) — the MIL-STD-188-110A modem. Frozen; the modem now lives in greybeard-ale.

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
