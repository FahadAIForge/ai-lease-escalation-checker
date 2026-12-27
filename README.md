# AI Lease Escalation Checker

An n8n workflow that checks landlord January rent notices
against the lease escalation clauses as entered, before the
first January bill is paid at the landlord's number.

## The problem

The January escalation trap: four demo rent bills are
**$188/month ($2,256/year)** above the lease clauses
themselves, and a fifth increase cannot be checked at all
because its clause type is missing.

Clause maths the checker applies:

- **CPI cap/floor** — CPI applies only up to its cap and at
  least its floor. Demo input is the published BLS CPI-U
  Nov 2026 figure: **+3.7%** over 12 months, index
  **336.040** (release 10 Dec 2026,
  https://www.bls.gov/news.release/pdf/cpi.pdf). Each real
  lease must use its own named index and reference months.
- **Fixed step on base only** — never on gross rent/CAM.
- **CAM controllable cap** — controllable CAM is capped;
  non-controllable pass-throughs (taxes/insurance) stay
  outside the cap, unchanged.
- **Percentage rent** — due only on sales above the natural
  breakpoint (base rent / rate), with excluded gift-card
  sales removed first.

**Honest limits:** missing clause type/cap/rate =
**UNKNOWN**, never guessed, and the unverified amount is
kept separate from the verified overbilling total. The AI
never declares a legal breach. Nothing is sent to any
landlord and nothing is paid. Not legal advice; the lease
wording controls.

## How it works

Trigger: notices webhook `POST /lease-escalation-checker`
plus a daily Schedule Trigger (07:00) that runs the
labelled demo notices until a real property-management
feed is connected.

Input: `batch_label`, `effective_date`, `leases` — lease
id, tenant, `escalation_type`
(`cpi` / `fixed` / `cam` / `percentage`, or null),
`base_rent`, `cpi_percent`, `cap_percent`, `floor_percent`,
`billed_rent`, `cam_amount`, `fixed_percent`,
`billed_total`, `controllable_cam_prior`, `cam_cap_percent`,
`billed_controllable_cam`, `noncontrollable_amount`,
`percentage_rate_percent`, `reported_sales`,
`excluded_sales`, `billed_percentage_rent`,
`billed_increase`.

Deterministic Code decides in integer cents (percents as
basis points) — AI never touches the numbers:

- **OVERBILLED** — billed above the clause-correct amount,
  exact monthly/yearly overbilling named
- **CORRECT** — billed matches the clause as entered
- **UNKNOWN** — clause type/cap/rate missing, never
  guessed, unverified amount kept separate

Overall verdict **REVIEW_NEEDED** when any lease is
overbilled/unknown, else **CLEAN**. The AI (Groq) only
drafts the landlord query brief when an overbilled lease
is present, only from the verified numbers;
correct/unknown-only batches get the deterministic report
with `query_brief: null` and a clear next-step line.
No Gmail/Sheets nodes.

## Demo notices (Sat 26 Dec 2026, effective 1 Jan 2027)

| Tenant | Clause | Billed | Clause-correct | Status |
|---|---|---|---|---|
| Ayesha | CPI 3.7% capped at 3% on $4,000 base | $4,148 | $4,120 | OVERBILLED $28/mo |
| Bilal | Fixed 2.5% on $3,200 base only, $600 CAM outside | $3,895 | $3,880 | OVERBILLED $15/mo |
| Chen | Controllable CAM $500 capped +4%, $300 pass-through outside | $845 | $820 | OVERBILLED $25/mo |
| Dana | 6% over breakpoint $83,333.33, true sales $90,000 | $520 | $400 | OVERBILLED $120/mo |
| Eli | Clause type missing | +$150/mo increase | UNKNOWN | UNKNOWN (separate) |

Verified overbilling: **$188/month, $2,256/year** exact,
kept separate from Eli's unverified $150/month.

## Run it

Import `lease.json` into n8n (workflow `Lease26`), publish
it, then:

```bash
bash run-lease-tests.sh        # T2 T3 T4 T5, 75s gap, T1
LEASE_URL=https://your-n8n/webhook/lease-escalation-checker bash run-lease-tests.sh T1
```

See `TESTS.md` for fixtures and live results.
