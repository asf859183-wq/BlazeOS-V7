#!/usr/bin/env bash
# Starts BlazeOS and a public trycloudflare.com link. Keep this window open.
cd "$(dirname "$0")"
node server.js > blaze.log 2>&1 &
sleep 2
echo "Admin key: $(cat data/admin.key 2>/dev/null)"
echo "Opening tunnel... your link will appear below (https://xxxx.trycloudflare.com)"
cloudflared tunnel --url http://localhost:3000 --http-host-header localhost:3000
