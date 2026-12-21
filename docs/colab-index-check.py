# Colab: replace the indexer connection functions, then check without writing.
import re
from pathlib import Path
import psycopg
from google.colab import userdata

class PreflightError(Exception):
    pass

def stop(message):
    # Only fixed labels, never the exception, URI, password or server response.
    print("Preflight:", message)
    raise PreflightError() from None

def secret(name):
    try:
        value = userdata.get(name)
    except Exception as exc:
        kind = type(exc).__name__
        if kind == "NotebookAccessError":
            stop(name + " | enable Notebook access in Colab Secrets.")
        if kind == "SecretNotFoundError":
            stop(name + " | missing in Colab Secrets.")
        stop(name + " | unavailable. Check Secrets access and the Colab session.")
    if not isinstance(value, str) or not value.strip():
        stop(name + " | empty.")
    return value.strip()

def connection_issue(exc):
    # Inspect locally; return only an allowlisted message.
    code = getattr(exc, "sqlstate", None)
    msg = str(exc).lower()
    if "tenant or user not found" in msg:
        return "URI | check the project reference and Session pooler host."
    if code == "28P01" or "password authentication failed" in msg:
        return "AUTH | fc_indexer password rejected. Recopy the decrypted INDEX secret from this project."
    if "circuit breaker" in msg or "too many authentication" in msg:
        return "POOLER | login temporarily throttled. Stop retries and allow the block to expire."
    if any(t in msg for t in ("certificate","ssl","tls","root.crt")):
        return "TLS | check the CA and Session pooler hostname. Keep verify-full."
    if code == "42501" or "permission denied" in msg:
        return "PERMISSIONS | database, schema, table or function access denied."
    if code == "28000" or "not permitted to log in" in msg:
        return "AUTH | role login or connection policy rejected."
    if any(t in msg for t in ("resolve","translate host","name resolution","getaddrinfo")):
        return "DNS | verify the Session pooler host."
    if "timeout" in msg or "timed out" in msg:
        return "NETWORK | timeout reaching port 5432."
    return "CONNECTION | check the Session pooler endpoint and network."

def connect_indexer():
    uri = secret("FERNCASTLE_POOLER_URI")
    # Copy the dashboard template unchanged. Never use its password or admin user.
    match = re.fullmatch(
        r"postgres(?:ql)?://(?:postgres|fc_indexer)\.([a-z0-9]{20})(?::[^@\s]*)?"
        r"@([a-z0-9-]+\.pooler\.supabase\.com):5432/postgres(?:\?[^\s]*)?", uri)
    if not match:
        stop("URI | use Connect > Session pooler > URI, port 5432, database postgres.")
    ref, host = match.groups()
    pw = secret("FERNCASTLE_INDEX_PASSWORD")
    if re.fullmatch(r"[0-9a-fA-F-]{36}", pw):
        stop("SECRET | looks like a Vault UUID. Copy the decrypted value, not the row ID.")
    if not re.fullmatch(r"[0-9a-f]{64}", pw):
        stop("SECRET | expected this project's decrypted index password, not a URI, key or encrypted field.")
    try:
        ca = ca_bundle()
    except Exception:
        stop("TLS | public CA bundle unavailable or fingerprint mismatch.")
    try:
        return psycopg.connect(host=host, port=5432, dbname="postgres",
            user="fc_indexer." + ref, password=pw, connect_timeout=12,
            sslmode="verify-full", sslrootcert=ca, gssencmode="disable",
            application_name="ferncastle_index")
    except Exception as exc:
        stop(connection_issue(exc))
    finally:
        Path(ca).unlink(missing_ok=True)

def guard(db):
    if not db.pgconn.ssl_in_use:
        stop("TLS | session is not encrypted.")
    try:
        row = db.execute(CHECK).fetchone()
    except Exception as exc:
        stop(connection_issue(exc))
    if not row or row[:2] != ("fc_indexer","fc_indexer"):
        stop("IDENTITY | unexpected current or session role.")
    if row[2] or row[3] or not row[4]:
        stop("RLS | privileged role or inactive row security.")
    if not row[5] or not row[6]:
        stop("PERMISSIONS | SELECT or INSERT missing on policy_chunks.")
    if row[7] or row[8]:
        stop("PERMISSIONS | unexpected destructive or business-schema privileges.")

# In the existing Colab session, paste this whole file into ONE new cell
# after the original function definitions. This performs only a read-only check.
def check_indexer_now():
    if not all(k in globals() for k in ("ca_bundle","CHECK","missing","manifest","DIGEST","DIM")):
        print("Run the existing PDF and connection definition cells first.")
        return
    try:
        with connect_indexer() as db:
            db.execute("SET TRANSACTION READ ONLY")
            guard(db)
            pending = missing(db,manifest)
        print("OK | fc_indexer | TLS verify-full | RLS | SELECT + INSERT permissions")
        print("Verified existing:",len(manifest)-len(pending),"Missing:",len(pending))
        if pending:
            secret("OPENAI_API_KEY")
            print("OpenAI secret available. No API call made.")
    except PreflightError:
        return
    except psycopg.Error as exc:
        print("Preflight:",connection_issue(exc))
    except Exception:
        print("Preflight: check the manifest and stored vector metadata.")

check_indexer_now()
