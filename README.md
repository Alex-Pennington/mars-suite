# MARSCOM APP — MARS Amateur Radio Communication Appliance

Open-source HF digital station software for Military Auxiliary Radio System (MARS) operations: ALE, MIL-STD-188-110A data and digital voice, on one appliance.

**Start here: [marscom.app](https://marscom.app)** — what the appliance is, alpha sign-up, supported devices, roadmap, tutorials.

**Developer:** Alex Pennington (KY4OLB, formerly AAR4TE / NNN0VO)  
**Contact:** projects@organicengineer.com

---

## Report a problem or ask a question

All questions and bug reports go in **[mars-suite issues](https://github.com/Alex-Pennington/mars-suite/issues)** — one place, whatever part of the station it is about. Please don't open issues in the other repositories.

---

## Repositories

| Repository | What it is |
|------------|------------|
| [**mars-suite**](https://github.com/Alex-Pennington/mars-suite) | This page. The index, and the one place for issues. Releases will be published here. |
| **greybeard-ale** | The station: ALE scan and link, 110A/110D modems, Codec2 voice, the operator kiosk, deploy tools. Public release planned. |
| [**phoenix_nest_mars**](https://github.com/Alex-Pennington/phoenix_nest_mars) | Appliance core: the station's message core (Communications Processor), Station Mapper Linux, propagation. Current work is on branch [`feat/appliance-core`](https://github.com/Alex-Pennington/phoenix_nest_mars/tree/feat/appliance-core). |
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

Earlier public repositories from this project, no longer part of the station:

- [brain_core](https://github.com/Alex-Pennington/brain_core): TCP wrapper around the Brain reference modem, for cross-modem testing
- [phoenix_sdr](https://github.com/Alex-Pennington/phoenix_sdr): original SDR monolith, archived and split into the phoenix-* repos below
- [phoenix-kiss-fft](https://github.com/Alex-Pennington/phoenix-kiss-fft), [phoenix-sdr-core](https://github.com/Alex-Pennington/phoenix-sdr-core), [phoenix-waterfall](https://github.com/Alex-Pennington/phoenix-waterfall), [phoenix-sdr-net](https://github.com/Alex-Pennington/phoenix-sdr-net), [phoenix-sdr-utils](https://github.com/Alex-Pennington/phoenix-sdr-utils), [phoenix-reference-library](https://github.com/Alex-Pennington/phoenix-reference-library): the December 2025 Phoenix SDR suite
- [MARS_GIS](https://github.com/Alex-Pennington/MARS_GIS): QGIS project and Python scripts for FEMA region maps
- [MARS-History-Project](https://github.com/Alex-Pennington/MARS-History-Project): SME interview system for knowledge capture

---

## Development Cost Tracking

This project was developed using AI-assisted coding tools. In the interest of transparency, here's the running cost breakdown:

### Subscription Costs (3 months: Oct-Dec 2025)

| Subscription | Monthly | 3 Months |
|--------------|---------|----------|
| Claude Max | $100 | $300 |
| GitHub Copilot | $50 | $150 |
| **Subtotal** | | **$450** |

### API/Usage Costs by Component

| Component | Repository | Cost | Notes |
|-----------|------------|------|-------|
| **Pennington Modem Core** | pennington_m110a_demod | $150 | Full 110A implementation, 12 modes |
| **Phoenix SDR Suite** | phoenix-* repos | $75 | SDR interface, WWV detection, waterfall |
| **Brain Core Wrapper** | brain_core | $20 | TCP/IP wrapper for reference modem |
| **HF Channel Simulator** | (in modem repo) | $5 | Watterson model, CCIR presets |
| **Subtotal** | | **$250** | |

### Total Investment

| Category | Amount |
|----------|--------|
| Subscriptions (3 months) | $450 |
| API/Usage Costs | $250 |
| **Grand Total** | **$700+** |

### What AI Does vs. Human Expertise

**AI accelerates:**
- Boilerplate code generation
- Documentation drafting
- Algorithm implementation from specifications
- Code refactoring and test generation

**Human expertise required:**
- MIL-STD-188-110A domain knowledge (AI doesn't know this standard)
- Architecture decisions and design choices
- Validation against real RF signals
- Integration with existing MARS infrastructure
- 35 years of programming experience directing the work

---

## License

See the LICENSE file in each repository.

## Acknowledgments

- **Steve Hajducek (N2CKH)** — MS-DMT, MARS-ALE, Chief Navy MARS staff for ALE/MIL-STD development, introduction to this project space
- **Charles Brain (G4GUO)** — brain_core reference implementation, PC-ALE, cross-modem interoperability validation
- **David Mills** — NTP driver36 architecture that inspired WWV detection design
- The MARS community

---

*Last updated: December 5, 2026*
