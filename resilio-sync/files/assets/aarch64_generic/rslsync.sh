#!/bin/sh
# Resilio Sync launcher for musl-based OpenWrt/iStoreOS (ARM aarch64).
# The official rslsync binary is glibc-linked; we ship a self-contained
# glibc loader + libraries under /usr/lib/resilio-sync/glibc so it runs
# without installing glibc on the router.
GLIB_DIR=/usr/lib/resilio-sync/glibc
exec "$GLIB_DIR/ld-linux-aarch64.so.1" --library-path "$GLIB_DIR" /usr/lib/resilio-sync/rslsync "$@"
