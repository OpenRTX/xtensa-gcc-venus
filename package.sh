#!/bin/sh
# SPDX-FileCopyrightText: 2026 ea5jqp
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Pack the toolchain built by build.sh and the files its users need next to it
# (cadence/, compat/, cmake/, hwfp/), in the same layout as this repository:
# unpacked, the top directory works as XTENSA_GCC_VENUS.
#
#   package.sh VERSION [OUTDIR]  ->  OUTDIR/xtensa-gcc-venus-VERSION-linux-x86_64.tar.xz
#                                    and its .sha256 (OUTDIR defaults to dist)
#
# The tarball only depends on the files: names are sorted, owners and
# permissions normalized, and every time stamp set to SOURCE_DATE_EPOCH
# (default: the time of the last commit). crosstool-NG's build log, which is
# full of time stamps, is left out.
set -eu
cd "$(dirname "$0")"
version=$1
out=${2:-dist}
name=xtensa-gcc-venus-$version-linux-x86_64
epoch=${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct)}

test -x x-tools/xtensa-venus-elf/bin/xtensa-venus-elf-gcc || {
    echo "no toolchain in x-tools/xtensa-venus-elf: run build.sh first" >&2
    exit 1
}

mkdir -p "$out"
# S: leave symbolic link targets alone, they are relative
tar --sort=name --mtime="@$epoch" \
    --owner=0 --group=0 --numeric-owner --mode='u+rwX,go=rX' \
    --pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
    --exclude=x-tools/xtensa-venus-elf/build.log.bz2 \
    --transform="s,^,$name/,S" \
    -cf - LICENSE LICENSES README.md cadence cmake compat hwfp \
          x-tools/xtensa-venus-elf \
    | xz -T1 -6 > "$out/$name.tar.xz"
(cd "$out" && sha256sum "$name.tar.xz" > "$name.tar.xz.sha256")
cat "$out/$name.tar.xz.sha256"
