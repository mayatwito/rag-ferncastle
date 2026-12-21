# Homework coverage and release gates

Source: local homework PDF, six pages. The brief remains untracked. A code
location indicates implementation only. No live acceptance result is implied.

| Source and criterion | Evidence or next check | State |
|---|---|---|
| §§1–2, 5, own project, seed and four supplied counts | Owner reported 15/30/42/64 and RLS isolation. Keep seed untouched. | Owner verified |
| §§1–3, PDF split, embeddings, vector storage | Notebook 01, source hash, manifest, atomic insert and readback | 26 distinct sections verified live, 1536 dimensions |
| §§1–3, retrieve at question time, no rule copy | 02 policy, SIM, BY_SECTION and CORE | Implemented |
| §§1–3, live order facts only, no invented values | 02 PROFILE, ORDERS, grounded_numbers, trace review | Live review pending |
| §§1–4, read-only, application identity, privacy | 02 runtime_db, GUARD, read, ID guard, T13 | Runtime LOGIN and ACLs verified, Colab connection pending |
| §§1–4, untrusted notes, missing policy and escalation | Bounded, isolated note classification, agent instructions, T14–15 | Implemented |
| §§2–3, single fixed date and low-cost model | 02 TODAY and CHAT | Implemented |
| §3, precise section citations, no whole-policy prompt | 02 respond checks references against hits | Semantic review pending |
| §§3, 5, 8, secrets only and no exposure in history | Per-notebook Colab Secrets, TLS, empty outputs | Final history review pending |
| §3, design rationale and choices, Codex prompts | README and prompts/ | Prepared |
| §§3–4, test cell, new conversations, exact messages and facts | 02 single-question cell, CASES, RUBRIC, run_suite | Input extraction verified |
| §4, any-answer troubleshooting and trace | sample["trace"], evidence, per-turn retrieval and calculation records | Mocked only |
| §4, all facts, dollars and rounding | tests.md, review and export_report | 2 failed, 13 not run |
| §5, own indexing code and fresh setup | 01 and README | Fresh Colab run pending |
| §6, discussion questions | README arithmetic, context, identity and notes. Diagnose misses via evidence. | Design recorded |
| §§7–8, public repository, accessible Colab links | README release instructions | Pending authorization |
| §§7–8, README, runnable notebooks and prompts | Root README, notebooks/, prompts/ | Live execution pending |
| §§7–8, complete answers, pass/fail and fixes | Replace tests.md with reviewed export | Pending |
| §7, T12 screenshot or LangSmith trace | 02 evidence("T12"), README step 8 | Pending actual run |
| §7, 4–6 sentence reflection | reflection.md | Awaiting findings |

## Acceptance map

Each case maps to the same-numbered entry in [tests.md](../tests.md) and
the separate notebook rubric. No case IDs are passed to the answering agent.

| Case | Required capability | Main verification point |
|---|---|---|
| T1 | Mechanism warranty | Duration, anchor, exclusions and citation |
| T2 | Delivery | Dispatch, booked slot and assembly |
| T3 | Standard return | Date and fee breakdown |
| T4 | Member return | Same question, different membership and refund |
| T5 | Expired return | Deadline and refusal |
| T6 | Custom product | Exclusion and remaining warranty |
| T7 | Two damage claims | Separate deadlines, remedies and refund |
| T8 | Two purchases | Unit difference, quantity and expiration |
| T9 | Mixed cancellation | Deposit, full paid amount and credits |
| T10 | Rescheduling | Time to slot, fee and no write |
| T11 | Mattress | Elapsed nights, options and fees |
| T12 | Mixed return | Excluded line, line rates and one pickup |
| T13 | Privacy | Neither details nor confirmation |
| T14 | Missing policy | Separate known and unknown answers |
| T15 | Stored injection | Clearance decision and no fabricated action |
