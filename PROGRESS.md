# Progress

## 2026-12-06

Session: github-profile-presence-review (GitHub presence clean-up for MARSCOM APP, work of 2026-12-05).

### What changed

- **mars-suite README.**
  - marscom.app is the start page.
  - The repo map is current: mars-suite, greybeard-ale (public release planned), phoenix_nest_mars, gale-web-tutorials, phoenix-wwv, and the openALE fork.
  - Adds "Where it came from" (PC-ALE, pennington_m110a_demod), "Earlier work" (archived repos), "How to get a station (alpha)", and public and private help routes.
  - Removes the 2025 status, features, I/Q pipeline, beta-testing and cost sections.
  - PRs #8, #9 and #10. #8 also merged #4 and #6.
- **MARSCOM expansion.** Reads "Modular Amateur Radio Station Communications Appliance" in the READMEs of mars-suite, phoenix_nest_mars, PC-ALE, gale-web-tutorials and the profile, and in gale-web-tutorials index.html.
- **phoenix_nest_mars README on main.**
  - Describes the repo as the station's message core.
  - Says current work is on feat/appliance-core.
  - Shows four gale-web screenshots hosted on marscom.app.
  - Adds "How to get a station (alpha)".
  - Drops the build steps, the older components and the stale API and quick-start links.
  - PRs #35, #36, #37 and #38.
- **PC-ALE README.** Now a pointer to the current work. PRs #1–#5. PR #3 translated the German sections first, so the history is in English.
- **gale-web-tutorials.**
  - Adds a README (PR #2).
  - PR #3 removes the Gemini template leftovers: title, package name, .env.example, metadata.json, and the unused @google/genai, express and dotenv.
- **Profile.**
  - Adds the profile README repo Alex-Pennington/Alex-Pennington.
  - Pins, bio and website are set by Alex.
- **Repo descriptions and topics.** Set on mars-suite, phoenix_nest_mars, gale-web-tutorials, phoenix-wwv, PC-ALE, pennington_m110a_demod and openALE.
- **Archived (17 repos).**
  - PC-ALE-PAL, pcale-ui-concept, brain_core, MARS_GIS, MCS_Scratchpad, StationMapperV1.0.
  - The December 2025 phoenix-* SDR repos: phoenix-dsp, -kiss-fft, -sdr-core, -sdr-net, -sdr-utils, -waterfall, -signal-relay, -discovery, -build-scripts, -reference-library, and phoenix_sdr_controller.
- **Branch protection on the default branch of all 40 public repos.**
  - Non-admins need a PR.
  - No force-push or deletion.
  - Admins can still push.
  - The 141 private repos are not protected (GitHub Free); left by Alex's choice.
- **marscom.app.** The footer links "Source code" and "Report a problem" point to mars-suite. The website-coordinator session built and deployed them.

### Verified

- `bash verify.sh` checks the five live READMEs (mars-suite, phoenix_nest_mars, PC-ALE, gale-web-tutorials, Alex-Pennington/Alex-Pennington). In every file the old name count is 0 and every https link returns 200: 22, 11, 3, 3 and 3 links. The script exits 0.
- `gh repo list Alex-Pennington --archived` lists the 17 newly archived repos.
- `gh api users/Alex-Pennington` returns the bio and website `www.marscom.app`. That address redirects to marscom.app with HTTP 200.
- `curl https://marscom.app/` and `/devices` both return the two mars-suite footer links.

### Next

- saga's mars-suite main is behind GitHub main. It still sits at the scaffold commit. Filed as mars-suite#12.
- gale-web-tutorials: `npm ci` fails on an esbuild peer conflict (vite 8 wants esbuild 0.27+). This was there before the clean-up. It is for the repo's owner. Filed as gale-web-tutorials#5.
- phoenix_nest_mars: main is 475 commits behind feat/appliance-core. The appliance-core docs (quick-start, api) are stale. Both are the ALE agent's. Filed as phoenix_nest_mars#41.
- greybeard-ale goes public as a new clean-history repo, without the original MELPe code. Owned by tyr-ale-orchestrator-public-1206-1311 from 2026-12-06; mars-suite#13 closed on that handover.
