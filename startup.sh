#!/bin/sh
# ============================================================
# Openinary Railway entrypoint wrapper
#
# Prepares the environment for Railway, then hands off (exec) to the
# base image's original command (passed in as "$@" via Dockerfile CMD).
#
# Why this exists:
#  - supervisord.conf uses %(ENV_BETTER_AUTH_SECRET)s and
#    %(ENV_BETTER_AUTH_URL)s. If either variable is *undefined*,
#    supervisord refuses to start and the deploy crashes.
#  - The upstream image writes its generated secret to /app/apps/api/.env,
#    which is NOT on the volume, so every redeploy would rotate the secret
#    and log everybody out. We persist it in /app/data instead.
# ============================================================
set -e

DATA_DIR="/app/data"
SECRET_FILE="$DATA_DIR/.better_auth_secret"

echo "=== Openinary Railway startup ==="
mkdir -p "$DATA_DIR"

# ------------------------------------------------------------
# 1. BETTER_AUTH_SECRET: env var > persisted file > generate + persist
# ------------------------------------------------------------
if [ -n "${BETTER_AUTH_SECRET:-}" ]; then
    echo "BETTER_AUTH_SECRET: provided via environment"
elif [ -s "$SECRET_FILE" ]; then
    BETTER_AUTH_SECRET="$(cat "$SECRET_FILE")"
    echo "BETTER_AUTH_SECRET: loaded from $SECRET_FILE"
else
    BETTER_AUTH_SECRET="$(node -e 'process.stdout.write(require("crypto").randomBytes(32).toString("hex"))')"
    (umask 077; printf '%s' "$BETTER_AUTH_SECRET" > "$SECRET_FILE")
    echo "BETTER_AUTH_SECRET: generated and persisted to $SECRET_FILE"
fi
export BETTER_AUTH_SECRET

# ------------------------------------------------------------
# 2. BETTER_AUTH_URL: env var > Railway public/static domain > localhost
# ------------------------------------------------------------
if [ -z "${BETTER_AUTH_URL:-}" ]; then
    if [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
        BETTER_AUTH_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
    elif [ -n "${RAILWAY_STATIC_URL:-}" ]; then
        BETTER_AUTH_URL="https://${RAILWAY_STATIC_URL}"
    else
        BETTER_AUTH_URL="http://localhost:3000"
        echo "WARNING: no public domain found. Generate a domain in Railway"
        echo "         (Settings -> Networking) or set BETTER_AUTH_URL, then redeploy."
    fi
fi
export BETTER_AUTH_URL
echo "BETTER_AUTH_URL: $BETTER_AUTH_URL"

# ------------------------------------------------------------
# 3. API_SECRET (signed delivery URLs): env var > persisted file > generate
# ------------------------------------------------------------
API_SECRET_FILE="$DATA_DIR/.api_secret"
if [ -z "${API_SECRET:-}" ]; then
    if [ -s "$API_SECRET_FILE" ]; then
        API_SECRET="$(cat "$API_SECRET_FILE")"
        echo "API_SECRET: loaded from $API_SECRET_FILE"
    else
        API_SECRET="$(node -e 'process.stdout.write(require("crypto").randomBytes(32).toString("hex"))')"
        (umask 077; printf '%s' "$API_SECRET" > "$API_SECRET_FILE")
        echo "API_SECRET: generated and persisted to $API_SECRET_FILE"
    fi
else
    echo "API_SECRET: provided via environment"
fi
export API_SECRET

# supervisord expands %(ENV_MODE)s too; make sure it is always defined.
export MODE="${MODE:-fullstack}"

echo "=== Handing off to Openinary ==="
exec "$@"
