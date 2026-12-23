#!/usr/bin/env bash
set -euo pipefail

mkdir -p build
tmp=$(mktemp -d "$PWD/build/test.XXXXXXXX")
cat > "$tmp/tnc" <<'TEMPLATE'
DWAIT 0
TXDELAY 30
TXTAIL 10
IGLOGIN EXAMPLE INVALID
PTT GPIO 12
PBEACON sendto=RF
KISSPORT 8001
TEMPLATE
echo 'DIGIPEAT 0 0 ^WIDE1-1$  ^WIDE1-1$' > "$tmp/digi"
bash scripts/profiles.sh "$tmp/tnc" "$tmp/digi" "$tmp/files"
grep -Fxq 'TXDELAY 30' "$tmp/files/receive.conf"
grep -Fq '# DIGIPEAT 0 0 ^WIDE1-1$' "$tmp/files/digipeater.conf"

for profile in receive tnc igate digipeater; do
  conf="$tmp/files/$profile.conf"
  grep -Fxq 'AGWPORT 0' "$conf"
  grep -Fxq 'KISSPORT 0' "$conf"
  if grep -Eq '^(PTT|IG|DIGIPEAT|PBEACON|KISSPORT [1-9])|EXAMPLE' "$conf"; then
    echo "Unsafe profile: $profile" >&2
    exit 1
  fi
done
if bash scripts/profiles.sh /dev/null "$tmp/digi" "$tmp/incomplete"; then
  echo 'Incomplete TNC template accepted' >&2
  exit 1
fi
if bash scripts/profiles.sh "$tmp/tnc" /dev/null "$tmp/no-rule"; then
  echo 'Missing WIDE1-1 rule accepted' >&2
  exit 1
fi

mkdir -p "$tmp/root/etc"
cp stage/90-digipi/01-run.sh "$tmp/"
(
  cd "$tmp"
  ROOTFS_DIR="$tmp/root" ./01-run.sh
  cmp files/receive.conf root/etc/direwolf.conf
  diff -r files root/usr/share/doc/digipi-lite/examples
)
echo 'Profile and stage tests passed.'
