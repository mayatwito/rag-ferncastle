# Ferncastle Support Bot

[Open the support bot in Colab](https://colab.research.google.com/github/mayatwito/rag-ferncastle/blob/main/notebooks/02-support-agent.ipynb) | [Indexing notebook](https://colab.research.google.com/github/mayatwito/rag-ferncastle/blob/main/notebooks/01-index-policy.ipynb)

This read-only support bot combines the Ferncastle policy with the current customer's orders. It treats Monday, February 15, 2027 as today. The store, customers and purchases are fictional.

**15 of 15 criteria sets met across two live Colab runs.** Four answers were retained from the second full run and eleven from a targeted rerun. The report includes earlier failures and corrections.

- [Questions, actual answers and grading](tests.md)
- [T12 retrieval and database screenshots](docs/t12/README.md)
- [Reflection](docs/reflection.md)
- [Codex prompts](prompts/)

## How an answer is built

1. [Index](notebooks/01-index-policy.ipynb) verifies the original PDF fingerprint.
   pypdf keeps each of 23 numbered subsections and three standalone sections
   intact. No overlap is needed for these short units. Tables keep headers and
   row order. Section titles, page spans, source SHA-256 and part numbers support
   citations. OpenAI text-embedding-3-small produces 1,536 dimensions. Exact
   source matches skip re-embedding. Conflicting records stop the run.
2. [Support](notebooks/02-support-agent.ipynb) uses one low-cost
   [GPT-5.4 mini](https://developers.openai.com/api/docs/models/gpt-5.4-mini)
   agent with a separate draft review. The configuration cell sets CHAT, EMBED, DIM,
   TOP_K, CORE and the sole simulated date. Every turn searches the approved
   digest in ferncastle_rag.policy_chunks by exact pgvector cosine similarity.
   Six initial hits balance context size and multi-rule coverage. Exact search
   avoids approximate-index overhead for 26 chunks. The agent also reads §§1.2
   and 1.3, membership and contact sections, then expands the two highest
   ranked topics and question topics to related subsections using the catalog.
   This costs more input tokens but brings exclusions alongside the main terms.
3. The operator fixes customer identity before each conversation. Only the
   closure holds it. Each database read uses a fresh verified-TLS connection,
   checks the role, active RLS and absence of writes, then sets a transaction-local
   customer scope in a read-only transaction. Fixed parameterized SQL reads the
   membership profile and joins owned orders, items and purchased products.
   The application fetches owned orders by default before drafting, except
   for clearly general questions. Explicit references are checked first.
   Item-name matches and order dates narrow the model context. The operator
   trace retains the rows actually read. An inaccessible and
   a nonexistent ID receive the same response. The ordinary order query selects only note presence.
   When a question refers to a note, a scoped query reads the owned note.
   The same model classifies it in an isolated call with no tools. Only an
   allowlisted topic reaches the answering agent and trace. A label cannot
   authorize any action. This sends the fictional note to OpenAI during live use.
4. Python extracts time limits, category rates, final-sale flags and charges
   from retrieved text for this exact PDF layout. The model cannot supply a fee,
   percentage, date offset or shipping toggle. Python applies the matched terms
   to paid unit prices, quantities, order status, dates and membership. Decimal
   rounds half up per line. Pickup is calculated once per quoted order.
   Unknown table formats require review before indexing a revised policy.
5. For supported calculations, Python renders the verified order breakdown
   directly with relevant retrieved policy text. This avoids a second model
   changing the refund, eligibility or order scope. Notes are still classified
   in isolation. For other questions the model reviews a draft against order facts,
   calculations and retrieved sections. A final check rejects unknown citations,
   order IDs, unsupported amounts and dates, weekday mismatches and missing
   requested totals. One correction is allowed. These checks cannot establish
   semantic correctness. Ambiguous item descriptions, partial quantities and
   multi-order pickups require human review.

## Google Colab

[01 · Index policy](https://colab.research.google.com/github/mayatwito/rag-ferncastle/blob/main/notebooks/01-index-policy.ipynb) ·
[02 · Support agent](https://colab.research.google.com/github/mayatwito/rag-ferncastle/blob/main/notebooks/02-support-agent.ipynb)

The notebooks are public. Live execution requires authorized credentials. Alternatively
download the notebooks and choose File → Upload notebook in Colab. Run in separate
fresh Python CPU sessions. Dependencies are installed in each first code cell.

1. The owner has already seeded the database and applied migrations 01 and 02.
   Do not rerun them. In Supabase → Connect → Session pooler (port 5432),
   copy the unchanged URI **template**, leaving the password placeholder intact.
   Only the project reference and host are used. Both notebooks enforce their
   own role and TLS verify-full with system roots and the supplied public CA.
2. Use the key icon in Colab to configure the following Secrets. The role passwords
   are separate. Use your own authorized credentials. No notebook queries Vault. Never paste a
   credential into a cell or enable the other role's password for a notebook.

   | Secret | 01 | 02 |
   |---|---|---|
   | OPENAI_API_KEY | yes | yes |
   | FERNCASTLE_POOLER_URI (unchanged template) | yes | yes |
   | FERNCASTLE_INDEX_PASSWORD | yes | no |
   | FERNCASTLE_RUNTIME_PASSWORD | no | yes |

3. Run 01 in preview mode. Upload Ferncastle_Home_Policy.pdf when prompted.
   Review the 26 units. In the last cell set MODE to "index" and run that cell.
   It checks the connection before embedding missing units. Rerun with "check"
   and expect 26 verified, 0 missing. Repeated runs skip existing records.
4. The project owner has completed indexing and runtime login is enabled.
   In a fresh Colab session open notebook 02. Enable its three Secrets, set
   RUN_ALL to True in the **last** cell, and choose Runtime → Run all.
   TARGETED=True selects the 11 incomplete cases from the second live run.
   Set TARGETED=False to execute all 15 official questions.
   Leave LIVE off to skip the separate interactive question. The suite checks
   the role, TLS, RLS, index and model access before paid requests. Each
   conversation starts fresh. The estimated spend guard uses uncached rates.
   A failed case is recorded without pausing the suite. The spending limit remains active.
5. The last cell displays T12 and downloads ferncastle-review-targeted.json (or ferncastle-review-full.json for all cases). If the
   browser blocks the download, use the Files panel or download_evidence().
   Capture the T12 output with screenshots of the retrieved sections and
   joined database rows. Keep the full JSON private and out of Git.
6. Review each answer against all criteria. In the optional grading cell enable review()
   and export_report() to export tests.md. Keep earlier failures, fixes and
   rounding explanations. Use run_suite({"T3"}) for targeted reruns without
   clearing history. Clear outputs and disable live flags before sharing.
   The [requirements map](docs/requirements.md) links the implementation and evidence.

## Boundaries

This is an operator-controlled demo. Anyone holding the runtime credential
can set the custom PostgreSQL identity variable. Never give notebook or database
access to customers. A deployed service needs authenticated server-side identity.
The question goes to OpenAI and relevant order facts go to the chat model.
Use only fictional course data. No CSV fallback or arbitrary SQL tool exists.
The dataset does not track prior price matches or split delivery dates. Missing
facts require clarification or customer care. Future runs can vary with model output and service availability.
