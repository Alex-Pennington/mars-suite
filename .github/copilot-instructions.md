# Phoenix Nest MARS Suite - Copilot Instructions

## Project Overview

This repository, **mars-suite**, is the index and the one place for issues for **MARSCOM APP** (Military Amateur Radio Station Communications Appliance). The actual code lives in separate repositories; this repo holds project-level documentation, development guides, and AI coding primers.

**Goal:** Open-source HF digital station software for the Amateur Radio Service on one appliance. The station is ALE scan and link, 110A/110D modems, Codec2 voice, and the operator kiosk.

**MELPe voice:** the MELPe reference code is not part of any public repository. MARS members add it to their own station.

## Repository Ecosystem

| Repository | Purpose |
|------------|---------|
| `mars-suite` | The index, and the one place for issues |
| `greybeard-ale-public` | The station: ALE scan and link, 110A/110D modems, Codec2 voice, the operator kiosk, deploy tools |
| `phoenix_nest_mars` | The station's message core: message store, precedence queue, retries and acks |
| `gale-web-tutorials` | Operator tutorials for the station kiosk |
| `phoenix-wwv` | WWV/WWVH time-signal detection, used for station timing |
| `openALE` | Fork of dl3hc/openALE, used by the station for ALE receive |

Frozen or archived repositories (for example `pennington_m110a_demod`, `PC-ALE`, `brain_core`, `phoenix_sdr`) are history only: new work and issues do not go there. File issues on `mars-suite`.

## Tested Modes, Standards and Features

[Skywave Proofs](https://marscom.app/skywaves) is the current list of tested modes, standards and features. Do not state modem parameters from memory or from older repositories; link that page instead.

## AI-Assisted Development Context

This project documents AI coding workflows. When referencing or updating AI guidance:
- AI handles: boilerplate, algorithm implementation, documentation, test generation
- Human handles: MIL-STD-188-110A domain knowledge, architecture decisions, RF validation
- AI tools don't have MIL-STD-188-110A in training data—always provide spec context

## Documentation Standards

- Keep markdown consistent with existing files (use tables for structured data)
- Include accessibility notes where relevant (project supports OpenDyslexic font)
- Technical accuracy is critical—this is military-adjacent communications
- Reference specific repositories when discussing code or implementations

## What NOT to Include

Per [AI_Coding_Tools_Primer.md](AI_Coding_Tools_Primer.md#section-5-security-considerations):
- No classified information, COMSEC material, or key management details
- No specific operational procedures, callsigns, frequencies, or net schedules
- No FOUO/CUI material
