#!/usr/bin/env bash
set -euo pipefail

mode=${1:?Use prepare or image}
case "$mode" in
  prepare) ;;
  image)
    if [[ $(uname -sm) != 'Linux x86_64' || $PWD == *' '* ]]; then
      echo 'Run make image on x86_64 Linux in a path without spaces, or use GitHub Actions.' >&2
      exit 1
    fi
    docker info >/dev/null
    ;;
  *) exit 2 ;;
esac

pigen=ef670ac8d460d683c25cebdfededcdf782d7ae92
digipi=302a7d713b316f04bcc3427042b717b3d0aad3bc
mkdir -p build
work=$(mktemp -d "$PWD/build/lite.XXXXXXXX")
tree="$work/pi-gen"
echo "Preparing $tree"

git init -q "$tree"
git -C "$tree" fetch --quiet --depth=1 https://github.com/RPi-Distro/pi-gen.git "$pigen"
git -C "$tree" checkout --quiet --detach "$pigen"
test "$(git -C "$tree" rev-parse HEAD)" = "$pigen"
test -f "$tree/stage2/EXPORT_IMAGE"
test ! -e "$tree/stage2/90-digipi"
cp stage/config "$tree/config"
cp -R stage/90-digipi "$tree/stage2/"

for profile in tnc digipeater; do
  curl -fsSL --retry 3 --max-time 60 \
    "https://raw.githubusercontent.com/craigerl/digipi/$digipi/home/pi/direwolf.$profile.conf" \
    -o "$work/$profile.conf"
done
(
  cd "$work"
  shasum -a 256 -c <<'SUMS'
95380cdc840faa9b34609edf0221e7c87954eb77f0fe99553d4c89a73e15a415  tnc.conf
3e66b0af4b553ce18ef319c455eb8e3d6baf816a8e64690a36b11e8765df7a7d  digipeater.conf
SUMS
)
bash scripts/profiles.sh "$work/tnc.conf" "$work/digipeater.conf" "$tree/stage2/90-digipi/files"
echo "Prepared $tree"
if [[ $mode == prepare ]]; then exit 0; fi

(
  cd "$tree"
  CONTAINER_NAME="digipi-${work##*/}" ./build-docker.sh
)

image="digipi-lite.img.xz"
xz -t "$tree/deploy/$image"
expected=$(jq -er '.image_download_sha256' "$tree/deploy/digipi-lite.os.json")
[[ $expected =~ ^[0-9a-f]{64}$ ]]
dest="$PWD/dist/${work##*/}"
mkdir -p "$dest"
cp "$tree/deploy/$image" "$dest/"
cd "$dest"
printf '%s  %s\n' "$expected" "$image" > "$image.sha256"
sha256sum -c "$image.sha256"
echo "Image and checksum in $dest"
