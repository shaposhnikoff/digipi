# DigiPi Lite build checklist

- [x] Prepare a clean Raspberry Pi OS Lite stage with pinned pi-gen and DigiPi inputs.
- [x] Keep radio transmission, Internet gating and remote access opt-in.
- [x] Verify profiles locally and include a modem test inside the ARM filesystem.
- [x] Configure GitHub Actions to export a compressed image and checksum.

## Export regression

The [first run](https://github.com/shaposhnikoff/digipi/actions/runs/51375572469)
decoded one packet and produced the XZ file. The checksum step could not
find the metadata. The file listing confirmed a date prefix on the JSON
alone. The offline filename check reproduced the mismatch. Setting both
pi-gen filename variables from one value makes the check pass.

## Hardware acceptance

- [ ] Boot the image and complete first-user setup on a Raspberry Pi.
- [ ] Check ALSA capture and decode a known APRS signal with the intended interface.
- [ ] Check radio-specific PTT and levels separately before enabling transmission.
