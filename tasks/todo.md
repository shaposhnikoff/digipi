# DigiPi Lite build checklist

- [x] Prepare a clean Raspberry Pi OS Lite stage with pinned pi-gen and DigiPi inputs.
- [x] Keep radio transmission, Internet gating and remote access opt-in.
- [x] Verify profiles locally and include a modem test inside the ARM filesystem.
- [x] Configure GitHub Actions to export a compressed image and checksum.

## Hardware acceptance

- [ ] Boot the image and complete first-user setup on a Raspberry Pi.
- [ ] Check ALSA capture and decode a known APRS signal with the intended interface.
- [ ] Check radio-specific PTT and levels separately before enabling transmission.
