#!/bin/bash
set -e

ROOT=/app/umami # filled by install.sh, replaced on an update
DATA=/app/data

# The image is Alpine's (musl): its programs need their loader and its library path,
# which are not on the volume.
ln -sfn "$ROOT/lib/ld-musl-x86_64.so.1" /lib/ld-musl-x86_64.so.1
echo "$ROOT/lib:$ROOT/usr/lib" > /etc/ld-musl-x86_64.path
export PATH="$ROOT/app/node_modules/.bin:$ROOT/usr/local/bin:$PATH"

# Prisma looks at the system, sees Debian and would download that engine.
PRISMA_SCHEMA_ENGINE_BINARY=$(echo "$ROOT"/app/node_modules/.pnpm/@prisma+engines@*/node_modules/@prisma/engines/schema-engine-linux-musl*)
export PRISMA_SCHEMA_ENGINE_BINARY

export NODE_ENV=production NEXT_TELEMETRY_DISABLED=1
export DATABASE_URL="$DATABASE"

# The tracking code points to /script instead of /script.js. While the app restarts
# the platform answers with an error page, and Cloudflare would keep that page as the
# script for hours, because of the extension: the sites would stop being counted.
export TRACKER_SCRIPT_NAME="${TRACKER_SCRIPT_NAME:-script}"

# Sign the sessions and encrypt the two-factor keys: they have to stay the same.
mkdir -p "$DATA"
for name in APP_SECRET TWO_FACTOR_ENCRYPTION_KEY; do
  if [ -z "${!name}" ]; then
    [ -s "$DATA/$name" ] || (umask 077; openssl rand -hex 32 > "$DATA/$name")
    export "$name=$(cat "$DATA/$name")"
  fi
done

until psql "$DATABASE" -c 'select 1' > /dev/null 2> /tmp/db-error; do
  echo "Waiting for the database: $(head -n 1 /tmp/db-error)"
  sleep 3
done

cd "$ROOT/app"

# What the image's scripts/start-docker.sh does, with one step in the middle.
node scripts/check-db.js # creates and migrates the tables
node scripts/update-tracker.js

# Umami is born with the public login admin / umami. Replace that password before
# the server opens. Only the original one: a password changed in the UI stays.
psql "$DATABASE" -q -v ON_ERROR_STOP=1 <<'SQL'
\getenv password ADMIN_PASSWORD
UPDATE "user" SET password = crypt(:'password', gen_salt('bf', 10))
WHERE user_id = '41e2b680-648e-4b09-bcd7-3e2b10c06264'
  AND password = '$2b$10$BUli0c.muyCW1ErNJc3jL.vFRFtFJWrT8/GcR4A.sUdCznaXiqFXa';
SQL
unset ADMIN_PASSWORD

# Only 0.0.0.0:80 is routed to the app.
export HOSTNAME=0.0.0.0 PORT=80
exec node server.js
