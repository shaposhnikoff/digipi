# DigiPi Lite image builder

Build a headless **Raspberry Pi OS Lite (Trixie, 32-bit armhf)** image for packet radio.
The [latest runs](https://github.com/shaposhnikoff/digipi/actions/workflows/image.yml)
produce a compressed microSD image and a SHA-256 checksum.

This is an independent build using two configuration templates from
[KM6LYW's DigiPi](https://github.com/craigerl/digipi). It uses the packaged
Dire Wolf service and Pat's Winlink web client. The original PHP control
panel, automatic hotspot, display, desktop applications and GPIO PTT
integration are outside this version.

## Download and flash

1. Sign in to GitHub, open a successful **DigiPi Lite** run on
   [main](https://github.com/shaposhnikoff/digipi/actions/workflows/image.yml?query=branch%3Amain)
   and download the **digipi-lite** artifact. Artifacts expire after 14 days.
2. Extract the ZIP. In the directory containing both files run
   `shasum -a 256 -c digipi-lite.img.xz.sha256` on macOS or
   `sha256sum -c digipi-lite.img.xz.sha256` on Linux. Expect `OK`.
3. In [Raspberry Pi Imager](https://www.raspberrypi.com/software/) choose
   **Use custom** and select `digipi-lite.img.xz`. Select a spare microSD card
   carefully. Writing the image erases its contents.
4. Configure the user, network and SSH key in Imager when offered. Otherwise
   use a monitor and keyboard to finish setup and enable SSH via
   `sudo raspi-config` if needed. Hostname defaults to `digipi`, timezone
   to `Europe/Kyiv`. The build supplies no password, Wi-Fi credentials or
   SSH keys. SSH and the modem are disabled by default.

## Receive APRS

Start with the transmitter disconnected. Use the capture device shown by
`arecord -l` and edit `ADEVICE default` if needed. For example, a USB
capture device on card 1, device 0 can use `ADEVICE plughw:1,0`.

```sh
arecord -l
sudoedit /etc/direwolf.conf
sudo systemctl start direwolf.service
sudo journalctl -fu direwolf.service
```

The installed profile uses 1200 baud AFSK. It has no beacon, PTT,
digipeating or Internet gating directives. KISS and AGW listeners are off.
After checking reception, use `sudo systemctl enable direwolf.service`
to start at boot. Use `sudo systemctl disable --now direwolf.service`
to stop and disable it.

### Optional modes

Review the examples in `/usr/share/doc/digipi-lite/examples/`. Apply only
the desired changes to `/etc/direwolf.conf`, then restart the service.
Keep a copy of your working receive configuration. The examples leave
transmit and network features commented out.

| Example | Operator setup |
| --- | --- |
| `receive.conf` | Select the sound card. This is the initial profile. |
| `tnc.conf` | Set a station callsign and enable the KISS port for a trusted client. Any client that can access the port can request transmission. |
| `igate.conf` | Set the station callsign and APRS-IS login locally for RF-to-Internet gating. |
| `digipeater.conf` | Configure the station and PTT, then enable the WIDE1-1 rule if appropriate for the local network. |

Check radio wiring, audio levels, authorization and the band plan before
enabling any transmission. This build uses the Raspbian Dire Wolf package
(1.7 at initial development). For GPIO PTT on Trixie see the
[Dire Wolf 1.8 release notes](https://github.com/wb2osz/direwolf/releases/tag/1.8).
Use a compatible interface for the installed version.

### Winlink web client

Run as your login user on the Pi. Configure your own callsign and keep
`http_addr` set to `localhost:8080`. Keep credentials on the Pi.

```sh
pat-winlink configure
pat-winlink http
```

With SSH enabled, run `ssh -N -L 8080:localhost:8080 YOUR_USER@digipi.local`
on your computer and open [Pat](http://localhost:8080). This UI handles
Winlink. Radio transports require their own modem configuration.

## Build from source

Each push to main builds the image. You can also choose **Run workflow**
on main. Pull requests run shell checks and offline tests only.

For a local image build use a dedicated Linux x86_64 host with Docker Engine
(rootful), Bash, GNU Make, Git, curl, shasum, jq, xz and sha256sum. Use a path
without spaces. The upstream pi-gen wrapper runs a privileged container,
registers ARM emulation when needed and uses loop devices. Run only trusted
code on an isolated builder. Do not run concurrent pi-gen builds on that host.

```sh
git clone https://github.com/shaposhnikoff/digipi.git
cd digipi
make image
```

The output directory is printed at the end of the build. Each build uses
a new `build/lite.*` workspace and writes `dist/lite.*/digipi-lite.img.xz`
and its matching `.sha256`. APT packages and the upstream Docker base can
change between runs. Only the Git revisions and template checksums are pinned.

| Command | What it checks |
| --- | --- |
| `make lint` | ShellCheck and actionlint |
| `make test` | Offline rendering, negative cases and installation into a test root |
| `make prepare` | Tests, network fetch, input verification and pi-gen stage assembly on Linux or macOS |
| `make image` | Fresh preparation, ARM package checks, synthetic packet encode/decode, XZ integrity and SHA-256 against pi-gen metadata |

Edit [stage/config](stage/config) for image defaults and
[00-packages-nr](stage/90-digipi/00-packages-nr) for radio packages.
The [builder](scripts/build.sh) pins [pi-gen](https://github.com/RPi-Distro/pi-gen)
and the upstream [TNC](https://github.com/craigerl/digipi/blob/302a7d713b316f04bcc3427042b717b3d0aad3bc/home/pi/direwolf.tnc.conf)
and [digipeater](https://github.com/craigerl/digipi/blob/302a7d713b316f04bcc3427042b717b3d0aad3bc/home/pi/direwolf.digipeater.conf)
templates. Only modem timings and the WIDE1-1 rule are imported.
See the [build flow](docs/diagrams/image-build.md) and
[hardware acceptance checklist](tasks/todo.md).
