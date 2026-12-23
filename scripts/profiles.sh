#!/usr/bin/env bash
set -euo pipefail

tnc=${1:?Specify the TNC template}
digi=${2:?Specify the digipeater template}
out=${3:?Specify a new output directory}

# Import only the radio parameters we use. Never copy an operator identity,
# credentials, coordinates, GPIO assignments or automatic beacons.
timing=$(awk '
  /^(DWAIT|TXDELAY|TXTAIL) / && NF == 2 && $2 ~ /^[0-9]+$/ { print $1, $2; count[$1]++ }
  END { if (count["DWAIT"] != 1 || count["TXDELAY"] != 1 || count["TXTAIL"] != 1) exit 1 }
' "$tnc")
rule=$(grep -Ex 'DIGIPEAT 0 0 \^WIDE1-1\$ +\^WIDE1-1\$' "$digi")
mkdir "$out"

cat > "$out/receive.conf" <<PROFILE
# Choose a capture device with arecord -l before starting Dire Wolf.
ADEVICE default
ACHANNELS 1
CHANNEL 0
MYCALL NOCALL
MODEM 1200
$timing
AGWPORT 0
KISSPORT 0
PROFILE

# Examples stay inert until the operator configures and enables them.
cp "$out/receive.conf" "$out/tnc.conf"
cat >> "$out/tnc.conf" <<'PROFILE'
# For a KISS client, change KISSPORT above to 8001 on a trusted network.
# Configure the station callsign and hardware PTT before transmitting.
PROFILE
cp "$out/receive.conf" "$out/igate.conf"
cat >> "$out/igate.conf" <<'PROFILE'
# Set MYCALL, then uncomment both lines with your APRS-IS station details.
# IGSERVER rotate.aprs2.net
# IGLOGIN YOURCALL-SSID YOUR_PASSCODE
PROFILE
cp "$out/receive.conf" "$out/digipeater.conf"
cat >> "$out/digipeater.conf" <<PROFILE
# Set MYCALL and configure PTT before enabling WIDE1-1.
# $rule
PROFILE
