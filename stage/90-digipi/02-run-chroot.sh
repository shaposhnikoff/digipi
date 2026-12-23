#!/bin/bash
set -eu

systemctl disable direwolf.service
test -s /etc/direwolf.conf
for program in direwolf gen_packets atest rigctl pat-winlink arecord; do
  command -v "$program"
done

# Decode a synthetic packet without opening an audio device or radio.
cd /run
printf '%s\n' 'N0CALL>APRS:>DigiPi Lite offline test' | gen_packets -B 1200 -o digipi-test.wav -
atest -B 1200 -L 1 digipi-test.wav
