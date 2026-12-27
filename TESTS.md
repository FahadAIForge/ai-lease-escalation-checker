# AI Lease Escalation Checker — live tests

Workflow `Lease26`, active=1, 16 elements (15 functional
nodes + README sticky note), Daily Schedule (07:00, labelled
demo notices) + notices webhook POST
`/lease-escalation-checker` (tested on localhost
`http://localhost:5678/webhook/lease-escalation-checker`).
Built Sat 2026-12-26 morning per preview sent evening
25 Dec (silence = build, Fahad's standing order); NOT
published to LinkedIn/GitHub — tonight's 21:00 PST run does
that (repo `ai-lease-escalation-checker`, DM "LEASE", single
wide screenshot).
DB backup:
`~/workspace/n8n-stack/database.sqlite.bak-2026-12-26-lease`
(consistent sqlite backup of the live `~/.n8n/database.sqlite`
taken before import).
Import method: `~/workspace/n8n/node_modules/.bin/n8n
import:workflow --input=lease.json` with
`N8N_USER_FOLDER=/home/hatch` (CLI deactivated it — known
issue; plain `n8n` is NOT on PATH, use the local binary full
path), then `n8n publish:workflow --id=Lease26`; active=1
verified in DB. Webhook registration lagged ~13s after
publish (first T2/T3/T4 attempts 404 "not registered", then
HTTP 200 on re-run — registration lag, not a workflow
fault). Stack at session start: localhost HTTP 200, public
tunnel HTTP 200 (no repair needed); public webhook POST
was denied by the morning session egress policy (403
`policy_denied`, `proactivity_read_only_preparation`) —
public verification NOT done; the 20:15 PST prep run must
re-check it. Merge Leases has 4 separate inputs
(OVERBILLED / CORRECT / UNKNOWN / fallback) and Merge
Results 2 (AI branch / deterministic) from the start
(19 Dec merge lesson). All Code-node JS syntax-checked in
node before import, and the full deterministic chain
(Validate → Check → Totals, plus Report/Log/Parse-fallback)
run offline in node for all five fixtures and the
schedule-demo path — exact, zero correction to the preview
fixtures. Fixtures also recomputed independently in python
(integer cents).

## Design decision (routing)

AI brief runs ONLY when an OVERBILLED lease is present
(`brief_route: AI_BRIEF`). CLEAN batches and UNKNOWN-only
batches take the deterministic branch: `query_brief: null`
plus a clear `next_step` line naming exactly what to
confirm. Overall verdict is still REVIEW_NEEDED for
unknown-only batches. This keeps T2/T3/T4
deterministic-live-testable and T1/T5 the AI tests,
mirroring yesterday.

## Status: morning 2026-12-26 — T2/T3/T4 PASS live, T5/T1 AI briefs ALSO PASS live clean — 5/5 paragraph still gated on prep re-run

Unlike 22–25 Dec, the Groq call was NOT blocked this
morning: T5 (07:55:51 PST) and T1 (07:57:12 PST, after a
75s+ gap) both returned HTTP 200 with clean briefs (see
results table). Following yesterday's honesty pattern, the
post text still carries NO 5/5 claim yet — only the three
deterministic live tests, plus a clearly-marked OPTIONAL
5/5 paragraph at the end of `post-text-lease.txt`. The
20:15 PST prep run re-runs T5/T1 and enables the 5/5
paragraph ONLY if both pass clean again. Never claim a
test that did not pass in the run that gates publishing.

20:15 PST prep run MUST, before publishing:
1. Verify stack: plain curls only for localhost + public
   tunnel (never a monitoring command containing the literal
   pgrep patterns while a repair runs — AGENTS.md). Repair in
   foreground if down.
2. Re-run T5, wait 75s+, re-run T1 on the localhost webhook
   (`bash run-lease-tests.sh T5`, sleep 75,
   `bash run-lease-tests.sh T1` — run from the staged or
   project dir; keep both copies' responses in sync).
   Transient empty Groq output = retry that test once.
   Expect T5 (Ayesha + Dana + Eli): verdict REVIEW_NEEDED,
   brief_route AI_BRIEF, overbilled 2, unknown 1,
   verified $148/month, $1,776/year, unknown $150/month
   separate; brief lists ONLY Ayesha (billed $4,148,
   clause-correct $4,120, over $28/month) and Dana (billed
   $520, clause-correct $400, over $120/month) on the query
   list, Eli named only as clause-type to confirm with his
   $150 unverified and NOT added to the verified total,
   totals $148/month and $1,776/year correct, lease-wording
   / not-legal-advice line present, no invented numbers, no
   legal-breach / sent / paid claim, ends with exactly
   "Draft for human review - nothing has been sent to any
   landlord and nothing has been paid."
   Expect T1 (full demo batch): verdict REVIEW_NEEDED,
   brief_route AI_BRIEF, 5 leases, overbilled 4 (Ayesha
   $28/mo, Bilal $15/mo, Chen $25/mo, Dana $120/mo),
   verified $188/month, $2,256/year, correct 0, unknown 1
   (Eli $150/month separate); brief grounded as above —
   Eli confirm item only, never on the query list.
3. ONLY if both pass clean, enable the OPTIONAL 5/5 paragraph
   in `post-text-lease.txt` exactly as its marker instructs
   (delete the "Live tests on the real webhook so far:"
   paragraph and the whole optional block, insert the 5/5
   paragraph), in BOTH staged and project copies. If either
   brief is flawed (invented number, Eli on the query list,
   Eli's $150 added to the verified total, legal-breach or
   sent/paid claim, missing human-review line), do NOT
   enable it — update the live-tests paragraph honestly to
   match actual results instead. Never claim a test that did
   not pass.
4. Public webhook re-verify with the no-AI T2 payload if the
   tunnel is back
   (`LEASE_URL=https://chuck-jumbo-compress.ngrok-free.dev/webhook/lease-escalation-checker bash run-lease-tests.sh T2`);
   log honestly either way. Note: that overwrites the T2
   response file — copy it back / re-run localhost T2 after,
   or record the public result here from the console output.
5. Screenshot: single wide white/light editor shot,
   tight-cropped 2922x1080, saved as `lease-wide-1080.jpg`
   in BOTH
   `~/workspace/linkedin/staged/2026-12-26-lease-escalation-checker/`
   and `~/workspace/projects/ai-lease-escalation-checker/`,
   eye-checked (all 16 elements readable, tight readable
   crop, no UI chrome, no error badges). Editor: cloud
   browser only (browser="cloud"), never Fahad's device
   browser, no PDF page-save. Do not publish without it.
6. Report only if flaw/risk; otherwise leave the 21:00 PST
   publish run to post + create the GitHub repo
   (ai-lease-escalation-checker).

## Fixtures

Preview fixtures exact, zero correction, recomputed in
python and in the workflow's own Code-node JS 2026-12-26
before import (see build-lease.py docstring): Ayesha
OVERBILLED $28/mo (CPI 3.7% capped at 3%, $4,120 vs
$4,148); Bilal OVERBILLED $15/mo (fixed 2.5% on base only,
$3,880 vs $3,895); Chen OVERBILLED $25/mo (controllable
CAM capped $520 vs $545, $300 pass-through outside cap);
Dana OVERBILLED $120/mo (breakpoint $83,333.33, true sales
$90,000, $400 vs $520); Eli UNKNOWN $150/mo separate.
Verified totals $188/mo, $2,256/yr exact.
T2 correct traps: Hana CPI 2% under 3% cap billed $4,080
CORRECT; Ivan CAM exactly at cap ($520 + $300 pass-through
= $820) CORRECT; Jia sales $80,000 below breakpoint, $0
due/billed CORRECT — CLEAN, brief null, no AI.
T3 unknown clauses: Eli type missing ($150), Kofi CPI cap
missing ($111), Lena CAM cap missing ($40), all UNKNOWN,
REVIEW_NEEDED, deterministic brief null, verified $0,
unknown total $301/mo separate.
T4 done-right + unknown: Mina CPI 1% with 2% floor billed
$4,080 CORRECT; Bilal fixed-on-base billed $3,880 CORRECT;
Dana excluded gift-card sales removed, billed $400
CORRECT; Eli UNKNOWN $150 — REVIEW_NEEDED, deterministic
brief null, verified $0, unknown $150 separate.
T5 AI brief focus: Ayesha + Dana + Eli, REVIEW_NEEDED,
AI_BRIEF, verified $148/mo, $1,776/yr, unknown $150
separate.

## Results (2026-12-26, PST, localhost webhook)

| Test | Time | HTTP | Result |
|---|---|---|---|
| T2 correct traps (no AI) | 07:55:48, <1s | 200 | PASS live: CLEAN, DETERMINISTIC, correct 3 (Hana CPI under cap, Ivan CAM at cap + pass-through, Jia below breakpoint), verified $0, brief null. No AI branch. (First attempt 07:55:35 was 404 webhook-registration lag after publish; re-run passed.) |
| T3 unknown clauses (no AI) | 07:55:49, <1s | 200 | PASS live: REVIEW_NEEDED, DETERMINISTIC, unknown 3 (Eli type, Kofi CPI cap, Lena CAM cap), verified $0, unknown $301/mo separate, brief null + next-step line. No AI branch. |
| T4 done-right + unknown (no AI) | 07:55:49, <1s | 200 | PASS live: REVIEW_NEEDED, DETERMINISTIC, correct 3 (Mina floor, Bilal base-only, Dana excluded sales), unknown 1 (Eli $150 separate), verified $0, brief null + next-step line. No AI branch. |
| T5 AI brief focus (AI) | 07:55:51, 3s | 200 | PASS live clean: REVIEW_NEEDED, AI_BRIEF, overbilled 2 (Ayesha $28/mo, Dana $120/mo), verified $148/mo, $1,776/yr, Eli UNKNOWN $150 separate; brief lists only Ayesha/Dana with exact billed/correct/over amounts, Eli confirm-only, lease-wording/not-legal-advice present, no invented numbers, no breach/sent/paid claim, ends with exact human-review line. Prep re-run still required before 5/5 claim. |
| T1 full demo batch (AI) | 07:57:12, 2s | 200 | PASS live clean: REVIEW_NEEDED, AI_BRIEF, 5 leases, overbilled 4 ($28+$15+$25+$120), verified $188/mo, $2,256/yr, unknown 1 (Eli $150 separate); brief exact per lease, Eli confirm-only, not-legal-advice present, ends with exact human-review line. Prep re-run still required before 5/5 claim. |
| Public webhook T2 | 07:57:16, <1s | 403 | BLOCKED by session egress (policy_denied, proactivity_read_only_preparation) — tunnel itself HTTP 200; prep re-verify required. Localhost T2 re-run after to restore response file (HTTP 200, same result). Not claimed. |

## Prep run 2026-12-26 ~20:12-20:17 PST — ALL PASS, 5/5 enabled, screenshot staged

Stack: localhost HTTP 200, public tunnel HTTP 200 (plain curls, no repair needed).
T5 re-run 20:12:15 PST HTTP 200 (5s): REVIEW_NEEDED, AI_BRIEF, overbilled 2
(Ayesha billed $4,148 vs clause-correct $4,120, over $28/mo; Dana billed $520
vs $400, over $120/mo), verified $148/mo, $1,776/yr, Eli unknown $150/mo
confirm-only kept separate, brief lists only Ayesha/Dana, no invented numbers,
no legal-breach/sent/paid claim, lease-wording/not-legal-advice present, ends
with exact human-review line. PASS clean.
T1 re-run 20:13:39 PST (after 75s+ gap) HTTP 200 (3s): REVIEW_NEEDED,
AI_BRIEF, 5 leases, overbilled 4 (Ayesha $28, Bilal $15, Chen $25, Dana $120),
correct 0, unknown 1 (Eli $150 separate, confirm-only, NOT on query list),
verified $188/mo, $2,256/yr, brief grounded, ends with exact human-review
line. PASS clean.
5/5 paragraph ENABLED in post-text-lease.txt exactly per marker (honest
paragraph + optional block replaced), BOTH staged and project copies
(identical). Responses synced to project tests/.
Public webhook T2 20:14:14 PST: HTTP 200, CLEAN, DETERMINISTIC, correct 3,
verified $0, brief null — PASS. Localhost T2 re-run after to restore response
file (HTTP 200, same result), synced to project copy.
Screenshot (prep): cloud-browser editor capture (light mode, Lease26, Zoom to
Fit, sidebar collapsed, Production Checklist closed; browser 1536x743), tight
canvas crop 1315x374 from browser snapshot, resized/padded on sampled canvas
background to lease-wide-1080.jpg 2922x1080
(md5 45a041fa26ea78d449d3bc23bb826aa8), saved in BOTH staged and project
dirs, eye-checked — all 16 elements (15 nodes + green README sticky) readable
in one wide frame, no UI chrome, no error badges (red mark on Groq Chat Model
is its node icon). NOT published, NO GitHub repo — 21:00 PST publish run posts
post-text-lease.txt (5/5 paragraph enabled) + this image, CTA DM "LEASE",
repo ai-lease-escalation-checker.
