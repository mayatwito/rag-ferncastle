-- Review only. One-time migration for a Supabase administrator.
-- Run the entire transaction together. Existing application schemas are out of scope.
BEGIN;
SET LOCAL search_path = pg_catalog;
SET LOCAL lock_timeout = '5s';

-- Fail closed on a name collision. Never adopt an unknown existing table.
CREATE SCHEMA ferncastle_rag;
REVOKE ALL ON SCHEMA ferncastle_rag FROM PUBLIC, anon, authenticated, service_role;

-- Requires the standard, trusted Supabase extensions schema.
CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA extensions;
DO $check$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_extension
    WHERE extname = 'vector' AND extnamespace = 'extensions'::regnamespace
  ) THEN
    RAISE EXCEPTION 'Unexpected vector schema. Review installation before proceeding.';
  END IF;
END;
$check$;

CREATE TABLE ferncastle_rag.policy_chunks (
  source_file text NOT NULL CHECK (btrim(source_file) <> ''),
  source_sha256 text NOT NULL CHECK (source_sha256 ~ '^[0-9a-f]{64}$'),
  section_no text NOT NULL CHECK (section_no ~ '^[0-9]+([.][0-9]+)*$'),
  section_title text NOT NULL CHECK (btrim(section_title) <> ''),
  part_no integer NOT NULL CHECK (part_no >= 1),
  page_start integer NOT NULL CHECK (page_start >= 1),
  page_end integer NOT NULL CHECK (page_end >= page_start),
  content text NOT NULL CHECK (btrim(content) <> ''),
  embedding_model text NOT NULL CHECK (embedding_model = 'text-embedding-3-small'),
  embedding extensions.vector(1536) NOT NULL CHECK (extensions.vector_norm(embedding) > 0),
  PRIMARY KEY (source_sha256, section_no, part_no)
);
REVOKE ALL ON TABLE ferncastle_rag.policy_chunks FROM PUBLIC, anon, authenticated, service_role;
ALTER TABLE ferncastle_rag.policy_chunks ENABLE ROW LEVEL SECURITY;
-- No runtime grants or policies until reader and loader identities are reviewed.
COMMIT;

-- Read-only validation as migration owner. Expect vector(1536), true, 0 policies,
-- and 0 rows immediately after creation. Display ACLs for default grant review.
SELECT e.extversion, n.nspname AS vector_schema,
       format_type(a.atttypid, a.atttypmod) AS embedding_type,
       c.relrowsecurity AS rls_enabled, s.nspacl, c.relacl,
       (SELECT count(*) FROM pg_policy WHERE polrelid = c.oid) AS policy_count,
       (SELECT count(*) FROM ferncastle_rag.policy_chunks) AS chunk_count
FROM pg_class c
JOIN pg_namespace s ON s.oid = c.relnamespace
JOIN pg_attribute a ON a.attrelid = c.oid AND a.attname = 'embedding'
JOIN pg_extension e ON e.extname = 'vector'
JOIN pg_namespace n ON n.oid = e.extnamespace
WHERE c.oid = 'ferncastle_rag.policy_chunks'::regclass;

-- Future parameterized psycopg query only. Bind the query vector, then PDF digest.
-- SELECT section_no, section_title, part_no, page_start, page_end, content,
--        source_file, source_sha256,
--        1 - (embedding OPERATOR(extensions.<=>) %s::extensions.vector(1536)) AS similarity
-- FROM ferncastle_rag.policy_chunks
-- WHERE source_sha256 = %s
-- ORDER BY similarity DESC, section_no, part_no
-- LIMIT 6;
