#!/usr/bin/env bash
# Starts a PGlite dev DB and this API in test mode, runs one pw-*-test.mjs, stops both.
# Usage: bash scripts/pw-test-run.sh scripts/pw-auth-test.mjs
set -u
stop_early() { for port in "$@"; do for p in $(netstat -ano | grep -E "[:.]$port " | grep LISTENING | awk '{print $5}' | sort -u); do taskkill //PID $p //T //F >/dev/null 2>&1; done; done; }
cd "$(dirname "$0")/.."
DBP=${DEV_DB_PORT:-5447}; AP=${PW_TEST_PORT:-3047}
stop_early $DBP $AP
export DATABASE_URL="postgres://postgres@127.0.0.1:$DBP/postgres"
DEV_DB_PORT=$DBP npx tsx scripts/dev-db.ts > /tmp/pw-db.log 2>&1 & DB=$!
for i in $(seq 1 60); do grep -q listening /tmp/pw-db.log 2>/dev/null && break; sleep 0.5; done
export NODE_ENV=test PORT=$AP PW_TEST_JWT_SECRET=test-secret PW_FFMPEG=stub PW_DROP_MS=1500 PW_CLASS_GRACE_MS=1000 \
  PW_TEST_ADMINS=aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa PW_TEST_FIXTURE="$(mktemp).json" \
  MEDIA_STORAGE_DIR="$(mktemp -d)" RTMP_PUBLISH_SECRET=test-rtmp LIVE_HLS_BASE=https://hls.test
echo '{"slots":[]}' > "$PW_TEST_FIXTURE"
npx tsx src/index.ts > /tmp/pw-api.log 2>&1 & APIPID=$!
for i in $(seq 1 60); do curl -s "http://127.0.0.1:$AP/health" >/dev/null && break; sleep 0.5; done
API_URL="http://127.0.0.1:$AP" DATABASE_URL=$DATABASE_URL npx tsx "$1"; RC=$?
stop_port() { for p in $(netstat -ano | grep -E "[:.]$1 " | grep LISTENING | awk '{print $5}' | sort -u); do taskkill //PID $p //T //F >/dev/null 2>&1; done; }
stop_port $AP; stop_port $DBP; kill $APIPID $DB 2>/dev/null
[ $RC -ne 0 ] && tail -30 /tmp/pw-api.log
exit $RC
