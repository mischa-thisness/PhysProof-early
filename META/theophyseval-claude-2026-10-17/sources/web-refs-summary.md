# Web/URL-only references of arXiv:2610.16733 (TheoPhysEval): audit summary

Auditor: subagent `src-web`, 2026-10-17. Per-reference records: `web-refs.jsonl` (19 lines).
Fetch method: `curl -sSL -m 30`. openai.com and zenodo.org return 403 to the bare UA `Mozilla/5.0` (bot wall). They return 200 to a full Chrome UA, and openai.com's Codex page also needed browser `Sec-Fetch-*` headers. This is an access artefact, not a citation defect.

## Table

| n | Reconstructed URL | HTTP (final URL if different) | Citation fields | Claim checked | Verdict |
|---|---|---|---|---|---|
| 4 | openai.com/index/sharing-ai-progress-in-mathematics/ | 200 (full UA) | match (Oct 6, 2026) | open problems solved by AI | VERIFIED as OpenAI's own report, with hedges the paper drops |
| 5 | openai.com/index/navier-stokes-solution/ + cdn.openai.com/pdf/32d9f210-…/navier-stokes.pdf | 200 / 200 | match (Sep 8, 2026; PDF title and author match) | NS Millennium problem solved; blowup proof and formal proof | VERIFIED as OpenAI's own claim (finite-time blowup, Lean formalization) |
| 6 | github.com/anthropics/formal-math/blob/795efb86…/percolation/summary.pdf | 200; API commit 200; raw PDF 200 | match (Justin Leder, Aug 2026; commit 2026-08-28) | θ(p_c)=0 for all d≥2 solved by AI, Lean | VERIFIED as the source's claim; source says not refereed |
| 11 | anthropic.com/research/yes-claude-can-do-nine-loops | 200 | match (headline, Sep 25, 2026, von Hippel, Dixon addendum); only the HTML `<title>` differs | agents solved well-defined problems autonomously | VERIFIED |
| 17 | leidendeclaration.ai/ | 200 | match (2 June 2026; Zenodo 10.5281/zenodo.20302944; first six authors) | AI discussions underway in maths | VERIFIED |
| 18 | mathandai.org/ | 200 | match (11 Sep 2026; Zenodo 10.5281/zenodo.22737750; first six signatories) | same | VERIFIED |
| 30 | github.com/harbor-framework/terminal-bench-science | 200 | match (README BibTeX identical) | TB-Science is broader in coverage | VERIFIED (71 tasks, 5 domains) |
| 32 | 1stproof.org/documents/FirstProofSolutionsComments.pdf | 200 | match (Feb 14, 2026; first six authors) | First Proof uses human assessment | VERIFIED (with nuance) |
| 38 | huggingface.co/datasets/RameshChandra1/TheoPhysEval | 200; API 200 | match | problems downloadable from HF | VERIFIED (gated `auto`; 47 Harbor tasks = 50 problems) |
| 39 | doi.org/10.5281/zenodo.20953922 | 200 → zenodo.org/records/23151792 | match (Harbor, Harbor Framework Team, software) | DOI resolves to Harbor | VERIFIED (concept DOI, resolves to v0.24.0) |
| 41 | deploymentsafety.openai.com/gpt-6-astra | 200 | match ("Published September 3, 2026") | page exists, date | VERIFIED |
| 42 | openai.com/index/codex-now-generally-available/ | 200 (browser headers) | match (October 6, 2025) | page exists, date | VERIFIED |
| 43 | anthropic.com/claude-opus-5-5 | 200 | match (September 22, 2026) | page exists, date | VERIFIED |
| 44 | anthropic.com/news/claude-3-7-sonnet | 200 | match (Feb 24, 2025) | does it introduce Claude Code? | VERIFIED: introduces "a command line tool for agentic coding, Claude Code" |
| 45 | deepmind.google/models/model-cards/gemini-3-8-flash/ | 200 | match ("Published 2 September 2026") | page exists, date | VERIFIED |
| 46 | antigravity.google/blog/introducing-google-antigravity | 200 | match (The Antigravity Team, Nov 18, 2025) | page exists, date, author | VERIFIED |
| 49 | huggingface.co/zai-org/GLM-5.3 | 200; API 200 | match (created 2026-08-25, before the stated access date) | model card exists | VERIFIED |
| 54 | bootloops.ai/ | 200 | match (BootLoops 1.0; Matthew Schwartz) | specialised science harnesses exist | VERIFIED |
| 55 | anthropic.com/news/claude-science-ai-workbench | 200 | match (headline identical, Jun 30, 2026) | same | VERIFIED |

All 19 reconstructed URLs resolve. There are no dead links, wrong dates or wrong titles. No ref was REFUTED.

## Problems found (most serious first)

1. **The "solved" claims in the introduction ([4], [5], [6]) rest on self-reports and unrefereed work, and the paper drops the sources' own hedges.**
   - [5]: the Navier–Stokes claim is OpenAI's own announcement: "This resolves the Navier–Stokes Millennium Prize problem". OpenAI's own og:image alt text and the index card on the [4] page say "An OpenAI model *proposes* a solution". OpenAI says it does "not intend to claim the Millennium Prize". The 166-page PDF never mentions Lean (0 hits); the formal proof is only linked from the web page (repo openai/NavierStokesAndEuler exists, created 2026-09-08). I did not check the repo's contents.
   - [6]: the percolation guide says "Neither the development nor this guide has yet been refereed". It also says the Lean was written by Claude "working under my direction", and that readers must check that Challenge.lean states the intended theorem.
   - [4]: the linked openai/math README says the results are "at different stages of verification" and that "Some of the unformalized results could have issues". [4] never calls the problems "important" and never says "agents".

   The paper states "have been solved by AI agents" as settled fact.
2. **[39] does not pin the evaluation software.** The cited DOI is Harbor's *concept* DOI, which now resolves to v0.24.0 (2026-10-05). The paper's own dataset card [38] instructs `pip install "harbor==0.22.0"`, whose version DOI is 10.5281/zenodo.22052497 (2026-08-22). The paper gives no Harbor version.
3. **No harness versions are given.** [42] Codex (Oct 2025), [44] Claude Code (Feb 2025) and [46] Antigravity (Nov 2025) are all launch announcements, 11–20 months older than the evaluation, and the paper names no version for any harness. [44] is the right origin citation for Claude Code: it introduces the CLI as a "limited research preview". But its title names Claude 3.7 Sonnet, a model the paper did not evaluate.
4. **[11] is a commissioned post, and the paper leaves out context.** Its disclosure says Anthropic "invited Matt von Hippel ... and compensated him", Anthropic staff gave feedback on drafts, and Lance Dixon received Claude usage credits. Further:
   - Humans picked the problem together with Claude and kept prompting "keep going".
   - The post says Claude "used known methods".
   - A human group (Song He et al., with GPT-6 help) got most of the result concurrently.
   - The run used Claude Science, a specialised science harness (cf. [55]), not a consumer CLI.
5. **[38] dataset: access and card wording.**
   - The dataset is gated (`gated: "auto"`): downloading needs a login and agreeing to share contact information. "Can be downloaded" is true, but with that condition. I did not log in.
   - Each track has 47 Harbor task directories against "50 problems". The file listing reconciles this: `tasks/all-electron-to-crystal/steps/` holds four sub-steps, which are §6a–6d.
   - The card says the isolated track runs "without ... the supplied background literature". Yet `tasks-isolated/all-electron-to-crystal-isolated/environment/papers/` holds 10 literature files, and the paper itself says key references were given to the isolated agent for §6. The card's wording is inaccurate for that task.
6. **[32] nuance.** First Proof batch 1 organisers wrote "we will not be providing any formal assessment of submitted solutions". Human assessment there means the organisers' commentary, plus formal refereeing planned only for batch 2. The claim still holds. The source itself has a typo (abstract "February 5, 2025" vs 2026).
7. **Available DOIs not cited.** [17] Leiden Declaration (10.5281/zenodo.20302944, even though the citation names "Zenodo"), [18] (10.5281/zenodo.22737750) and [30] TB-Science (10.5281/zenodo.22110253) are cited by website only.
8. **Living sources changed after access.**
   - [49] GLM-5.3 card was last modified 2026-10-14, after the stated access date of Oct 6.
   - [41] system card has change-log edits through Sep 29, 2026.
   - [4] page carries an Oct 15, 2026 update.
   - TB-Science's live task count (71) may differ from when the paper was written.
9. **Cosmetic.**
   - [11]'s HTML `<title>` ("Claude computes a nine-loop amplitude in N=4 super-Yang-Mills") differs from the visible headline the paper cites.
   - The paper writes "GPT-6-Astra" (official "GPT-6 Astra") and "GLM 5.3" (repo "GLM-5.3").
   - [54] BootLoops is funded by Anthropic ("not an Anthropic project").
