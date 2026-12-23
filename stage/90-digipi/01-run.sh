#!/bin/bash
set -eu

root=${ROOTFS_DIR:?pi-gen must set ROOTFS_DIR}
install -m 0644 files/receive.conf "$root/etc/direwolf.conf"
install -d "$root/usr/share/doc/digipi-lite/examples"
install -m 0644 files/*.conf "$root/usr/share/doc/digipi-lite/examples/"
