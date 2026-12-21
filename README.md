# Ferncastle Support Bot

A Colab homework project combining a seven-page customer policy with
customer-scoped PostgreSQL facts. **Indexing verified in Supabase. T1 and T2 failed during generation. The rerun starts with a T1 wording and retrieval check before T2 through T15.** Keep the repository private until the final security review and approval.
The two notebooks are self-contained. No GitHub credential or Data API exposure
is required.

## How an answer is built

1. [Index](notebooks/01-index-policy.ipynb) verifies the original PDF fingerprint.
   pypdf keeps each of 23 numbered subsections and three standalone sections
   intact. No overlap is needed for these short units. Tables keep headers and
   row order. Section titles, page spans, source SHA-256 and part numbers support
   citations. OpenAI text-embedding-3-small produces 1,536 dimensions. Exact
   source matches skip re-embedding. Conflicting records stop the run.
2. [Support](notebooks/02-support-agent.ipynb) uses one low-cost
   [GPT-5.4 mini](https://developers.openai.com/api/docs/models/gpt-5.4-mini)
   tool-calling agent. The configuration cell sets CHAT, EMBED, DIM, TOP_K,
   CORE, MAX_ROUNDS and the sole simulated date. Every turn searches the approved
   digest in ferncastle_rag.policy_chunks by exact pgvector cosine similarity.
   Six initial hits balance context size and multi-rule coverage. Exact search
   avoids approximate-index overhead for 26 chunks. The agent also reads §§1.2
   and 1.3 and a title directory from the database and can look up additional
   sections or search a second topic. No full policy in the system prompt.
3. The operator fixes customer identity before each conversation. Only the
   closure holds it. Each database read uses a fresh verified-TLS connection,
   checks the role, active RLS and absence of writes, then sets a transaction-local
   customer scope in a read-only transaction. Fixed parameterized SQL reads the
   membership profile and joins owned orders, items and purchased products.
   Explicit order references are checked before answering. An inaccessible and
   a nonexistent ID receive the same response. The ordinary order query selects only note presence.
   When a question refers to a note, a scoped query reads the owned note.
   The same model classifies it in an isolated call with no tools. Only an
   allowlisted topic reaches the answering agent and trace. A label cannot
   authorize any action. This sends the fictional note to OpenAI during live use.
4. The agent interprets retrieved conditions and selects lines, offsets and
   applicable fees. Python uses datetime and Decimal with half-up cent rounding.
   Credits are calculated per included line, with pickup entered once per refund
   and delivery handled separately. Percentage and pickup inputs are checked
   against retrieved text. The tool also computes price differences, anniversary
   dates and elapsed days. The final guard checks cited section IDs, order IDs,
   dollar amounts and explicit full dates against the evidence. It cannot prove
   that the model selected the right exception, included each required line or
   interpreted a cited passage correctly. Human review remains necessary.

## Google Colab

[01 · Index policy](https://colab.research.google.com/github/mayatwito/rag-ferncastle/blob/main/notebooks/01-index-policy.ipynb) ·
[02 · Support agent](https://colab.research.google.com/github/mayatwito/rag-ferncastle/blob/main/notebooks/02-support-agent.ipynb)

These GitHub-backed links require repository access until publication. Alternatively
download the notebooks and choose File → Upload notebook in Colab. Run in separate
fresh Python CPU sessions. Dependencies are installed in each first code cell.

1. The owner has already seeded the database and applied migrations 01 and 02.
   Do not rerun them. In Supabase → Connect → Session pooler (port 5432),
   copy the unchanged URI **template**, leaving the password placeholder intact.
   Only the project reference and host are used. Both notebooks enforce their
   own role and TLS verify-full with system roots and the supplied public CA.
2. Use the key icon in Colab to configure the following Secrets. The role passwords
   are separate. The project owner can transfer them privately from the Supabase
   Vault entries with the same names. No notebook queries Vault. Never paste a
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
   Leave LIVE off to skip the separate interactive question. The suite checks
   the role, TLS, RLS, index and model access before paid requests. Each
   conversation starts fresh. The estimated spend guard uses uncached rates.
   The suite stops after two consecutive execution errors or a budget stop.
5. The last cell displays T12 and downloads ferncastle-review-retry.json. If the
   browser blocks the download, use the Files panel or download_evidence().
   Capture the T12 output with screenshots of the retrieved sections and
   joined database rows. Keep the full JSON private and out of Git.
6. Review each answer against all criteria. In the last cell enable review()
   and export_report() to export tests.md. Keep earlier failures, fixes and
   rounding explanations. Use run_suite({"T3"}) for targeted reruns without
   clearing history. Clear outputs and disable live flags before sharing.
   Before submission check lecturer access and include the T12 screenshots,
   [reviewed results](tests.md) and [reflection](docs/reflection.md).
   See the [requirements map](docs/requirements.md).

## Boundaries

This is an operator-controlled demo. Anyone holding the runtime credential
can set the custom PostgreSQL identity variable. Never give notebook or database
access to customers. A deployed service needs authenticated server-side identity.
The question goes to OpenAI and relevant order facts go to the chat model.
Use only fictional course data. No CSV fallback or arbitrary SQL tool exists.
The dataset does not track prior price matches or split delivery dates. Missing
facts require clarification or customer care. Model availability, TLS, actual
database behavior, answer quality and costs require live validation.
