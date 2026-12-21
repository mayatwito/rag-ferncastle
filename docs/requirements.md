# Homework coverage and release gates

The assignment PDF is kept locally. See [live results](../tests.md) and [T12 evidence](t12/README.md).

| Source and criterion | Evidence or next check | State |
|---|---|---|
| §§1–2, 5, own project, seed and four supplied counts | Owner reported 15/30/42/64 and RLS isolation. Keep seed untouched. | Owner verified |
| §§1–3, PDF split, embeddings, vector storage | Notebook 01, source hash, manifest, atomic insert and readback | 26 distinct sections verified live, 1536 dimensions |
| §§1–3, retrieve at question time, no rule copy | 02 policy, SIM, BY_SECTION and CORE | Implemented |
| §§1–3, live order facts only, no invented values | 02 PROFILE, ORDERS, grounded_numbers, trace review | First run reviewed |
| §§1–4, read-only, application identity, privacy | 02 runtime_db, GUARD, read, ID guard, T13 | Runtime LOGIN and ACLs verified, Colab connection verified in first suite |
| §§1–4, untrusted notes, missing policy and escalation | Bounded, isolated note classification, agent instructions, T14–15 | Implemented |
| §§2–3, single fixed date and low-cost model | 02 TODAY and CHAT | Implemented |
| §3, precise section citations, no whole-policy prompt | 02 respond checks references against hits | Reviewed |
| §§3, 5, 8, secrets only and no exposure in history | Per-notebook Colab Secrets, TLS, empty outputs | Credential pattern scan completed |
| §3, design rationale and choices, Codex prompts | README and prompts/ | Prepared |
| §§3–4, test cell, new conversations, exact messages and facts | 02 single-question cell, CASES, RUBRIC, run_suite | Input extraction verified |
| §4, any-answer troubleshooting and trace | sample["trace"], evidence, per-turn retrieval and calculation records | First live export reviewed |
| §4, all facts, dollars and rounding | tests.md, review and export_report | 4 retained and 11 passed on rerun |
| §5, own indexing code and fresh setup | 01 and README | Live runs documented, clean-session replay not independently checked |
| §6, discussion questions | README arithmetic, context, identity and notes. Diagnose misses via evidence. | Design recorded |
| §§7–8, public repository, accessible Colab links | README release instructions | Approved for publication |
| §§7–8, README, runnable notebooks and prompts | Root README, notebooks/, prompts/ | Targeted run reviewed |
| §§7–8, complete answers, pass/fail and fixes | tests.md preserves prior answers and findings | Reviewed |
| §7, T12 screenshot or LangSmith trace | 02 evidence("T12"), README step 5 | Six screenshots from the successful export |
| §7, 4–6 sentence reflection | reflection.md | Six sentences covering the live runs |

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
