-- Review proposal. Run once as project admin after 01. No credentials or login activation.
BEGIN;
SET LOCAL search_path = pg_catalog;
SET LOCAL lock_timeout = '5s';

-- Stop on schema drift. Additional permissive policies could widen access.
DO $guard$
DECLARE t regclass;
BEGIN
  FOREACH t IN ARRAY ARRAY['ferncastle.customers'::regclass, 'ferncastle.orders'::regclass,
    'ferncastle.order_items'::regclass, 'ferncastle.products'::regclass,
    'ferncastle_rag.policy_chunks'::regclass]
  LOOP
    IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = t)
       OR EXISTS (SELECT FROM pg_policy WHERE polrelid = t) THEN
      RAISE EXCEPTION 'Review RLS or existing policies on % before setup', t;
    END IF;
  END LOOP;
END;
$guard$;

CREATE ROLE fc_indexer NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
CREATE ROLE fc_runtime NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE fc_runtime SET default_transaction_read_only = on;
ALTER ROLE fc_runtime SET search_path = pg_catalog;
ALTER ROLE fc_indexer SET search_path = pg_catalog;

GRANT USAGE ON SCHEMA extensions, ferncastle_rag TO fc_indexer, fc_runtime;
GRANT USAGE ON TYPE extensions.vector TO fc_indexer, fc_runtime;
GRANT SELECT ON ferncastle_rag.policy_chunks TO fc_indexer, fc_runtime;
GRANT INSERT, UPDATE (section_title, page_start, page_end, content, embedding)
  ON ferncastle_rag.policy_chunks TO fc_indexer;
CREATE POLICY fc_chunk_read ON ferncastle_rag.policy_chunks FOR SELECT
  TO fc_indexer, fc_runtime USING (true);
CREATE POLICY fc_chunk_insert ON ferncastle_rag.policy_chunks FOR INSERT
  TO fc_indexer WITH CHECK (true);
CREATE POLICY fc_chunk_update ON ferncastle_rag.policy_chunks FOR UPDATE
  TO fc_indexer USING (true) WITH CHECK (true);

-- Scope comes from a trusted transaction-local application setting.
GRANT USAGE ON SCHEMA ferncastle TO fc_runtime;
GRANT SELECT (customer_id, club_member, delivery_zone) ON ferncastle.customers TO fc_runtime;
GRANT SELECT (order_id, customer_id, order_date, status, delivery_method,
  delivery_slot, delivered_date, delivery_fee, payment_method, customer_note)
  ON ferncastle.orders TO fc_runtime;
GRANT SELECT (order_id, line_no, sku, quantity, unit_price, clearance, assembly_fee)
  ON ferncastle.order_items TO fc_runtime;
GRANT SELECT (sku, name, category, made_to_order, current_price)
  ON ferncastle.products TO fc_runtime;

CREATE POLICY fc_customer_read ON ferncastle.customers FOR SELECT TO fc_runtime
  USING (customer_id = nullif(current_setting('ferncastle.customer_id', true), ''));
CREATE POLICY fc_order_read ON ferncastle.orders FOR SELECT TO fc_runtime
  USING (customer_id = nullif(current_setting('ferncastle.customer_id', true), ''));
CREATE POLICY fc_item_read ON ferncastle.order_items FOR SELECT TO fc_runtime
  USING (EXISTS (SELECT 1 FROM ferncastle.orders o WHERE o.order_id = order_items.order_id));
CREATE POLICY fc_product_read ON ferncastle.products FOR SELECT TO fc_runtime
  USING (EXISTS (SELECT 1 FROM ferncastle.order_items i WHERE i.sku = products.sku));
COMMIT;

-- Admin review BEFORE enabling login. Check effective permissions including PUBLIC.
SELECT rolname, rolcanlogin, rolbypassrls, rolsuper, rolcreatedb, rolcreaterole,
  has_database_privilege(oid, current_database(), 'CONNECT') AS can_connect,
  has_database_privilege(oid, current_database(), 'CREATE') AS db_create,
  has_database_privilege(oid, current_database(), 'TEMP') AS temp_create
FROM pg_roles WHERE rolname IN ('fc_indexer','fc_runtime');

SELECT r.rolname, n.nspname,
  has_schema_privilege(r.oid,n.oid,'USAGE') AS can_use,
  has_schema_privilege(r.oid,n.oid,'CREATE') AS can_create
FROM pg_roles r CROSS JOIN pg_namespace n
WHERE r.rolname IN ('fc_indexer','fc_runtime')
  AND n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
  AND has_schema_privilege(r.oid,n.oid,'USAGE,CREATE');

-- Expected: only intended application columns, no DELETE or TRUNCATE.
SELECT r.rolname,n.nspname,c.relname,
  array_agg(a.attname ORDER BY a.attnum) FILTER
    (WHERE has_column_privilege(r.oid,c.oid,a.attnum,'SELECT')) AS readable,
  array_agg(a.attname ORDER BY a.attnum) FILTER
    (WHERE has_column_privilege(r.oid,c.oid,a.attnum,'INSERT')) AS insertable,
  array_agg(a.attname ORDER BY a.attnum) FILTER
    (WHERE has_column_privilege(r.oid,c.oid,a.attnum,'UPDATE')) AS updatable,
  has_table_privilege(r.oid,c.oid,'DELETE,TRUNCATE,TRIGGER,REFERENCES') AS other_access
FROM pg_roles r CROSS JOIN pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
JOIN pg_attribute a ON a.attrelid=c.oid AND a.attnum>0 AND NOT a.attisdropped
WHERE r.rolname IN ('fc_indexer','fc_runtime') AND c.relkind IN ('r','p','v','m','f')
  AND n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
  AND has_schema_privilege(r.oid,n.oid,'USAGE')
GROUP BY r.oid,r.rolname,n.nspname,c.oid,c.relname;

-- Review callable privileged routines, including inherited PUBLIC EXECUTE.
SELECT r.rolname,n.nspname,p.proname
FROM pg_roles r CROSS JOIN pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
WHERE r.rolname IN ('fc_indexer','fc_runtime') AND p.prosecdef
  AND n.nspname !~ '^pg_' AND has_schema_privilege(r.oid,n.oid,'USAGE')
  AND has_function_privilege(r.oid,p.oid,'EXECUTE');

-- Manual tests only. Use fresh sessions as the named login, never as admin.
-- Runtime: all three counts should be zero before setting application identity.
-- BEGIN READ ONLY;
-- SELECT (SELECT count(order_id) FROM ferncastle.orders),
--        (SELECT count(line_no) FROM ferncastle.order_items),
--        (SELECT count(sku) FROM ferncastle.products);
-- SELECT set_config('ferncastle.customer_id','C-104',true);
-- SELECT count(order_id)>0 AS owns_orders FROM ferncastle.orders;
-- SELECT count(order_id)=0 AS hidden FROM ferncastle.orders WHERE order_id='FC-24226';
-- SELECT count(line_no)=0 AS hidden FROM ferncastle.order_items WHERE order_id='FC-24226';
-- SELECT count(customer_id)=0 AS hidden FROM ferncastle.customers WHERE customer_id<>'C-104';
-- ROLLBACK;
-- SELECT count(order_id)=0 AS scope_cleared FROM ferncastle.orders;
-- Both logins: SELECT count(*) FROM ferncastle_rag.policy_chunks; -- initially zero
-- Separate autocommit statements below should each report insufficient privilege.
-- Runtime:
-- SELECT email FROM ferncastle.customers LIMIT 0;
-- EXPLAIN UPDATE ferncastle.orders SET status=status WHERE false;
-- EXPLAIN DELETE FROM ferncastle.order_items WHERE false;
-- EXPLAIN INSERT INTO ferncastle.orders DEFAULT VALUES;
-- EXPLAIN UPDATE ferncastle_rag.policy_chunks SET content=content WHERE false;
-- Indexer:
-- SELECT order_id FROM ferncastle.orders LIMIT 0;
-- EXPLAIN DELETE FROM ferncastle_rag.policy_chunks WHERE false;
-- EXPLAIN UPDATE ferncastle_rag.policy_chunks SET part_no=part_no WHERE false;
-- Never add ANALYZE to these permission probes.
