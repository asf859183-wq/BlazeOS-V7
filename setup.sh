#!/usr/bin/env bash
# One-time setup for BlazeOS on Debian/Ubuntu: installs Node, Chromium (real browser),
# Wine + virtual display tools (run .exe inside BlazeOS) and cloudflared (public link).
set -e
SUDO=""; [ "$(id -u)" = 0 ] || SUDO="sudo"
$SUDO apt-get update
$SUDO apt-get install -y nodejs git curl wget xvfb xdotool ffmpeg openbox x11-xserver-utils wine
# Ubuntu's chromium package is only a snap stub, which does not work here -> install real Chrome/Chromium.
chrome_ok() { for b in google-chrome-stable google-chrome chromium; do command -v $b >/dev/null 2>&1 && $b --version 2>/dev/null | grep -qi -E "chrom|google" && return 0; done; return 1; }
if ! chrome_ok; then
  $SUDO apt-get install -y chromium 2>/dev/null || true
fi
if ! chrome_ok; then
  ARCH=$(dpkg --print-architecture)
  if [ "$ARCH" = "amd64" ]; then
    wget -O /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb && $SUDO apt-get install -y /tmp/chrome.deb
  else
    $SUDO apt-get install -y npm && npx -y playwright install --with-deps chromium
  fi
fi
chrome_ok && echo "Browser engine installed." || echo "Could not install a Chromium/Chrome browser engine."
if ! command -v cloudflared >/dev/null 2>&1; then
  ARCH=$(dpkg --print-architecture)
  curl -L --output /tmp/cloudflared.deb "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH}.deb"
  $SUDO dpkg -i /tmp/cloudflared.deb
fi
echo "Setup finished. Start BlazeOS with: ./start-public.sh"
