# SPDX-FileCopyrightText: 2026 ea5jqp
# SPDX-License-Identifier: GPL-3.0-or-later
# Build environment for crosstool-NG (used by build.sh).
# Everything is pinned, so that the same sources give the same toolchain: the
# base image by digest, the host packages by an Ubuntu snapshot date, and
# crosstool-NG by commit.
FROM docker.io/library/ubuntu:22.04@sha256:b682e31336cc8e0a73ed91ab32b7a95e32591c5ff09994490a20accf9b3600f9

ENV DEBIAN_FRONTEND=noninteractive
# The snapshot archive needs HTTPS, so ca-certificates comes first, from the
# current archive; it doesn't take part in the build.
ARG APT_SNAPSHOT=20261201T000000Z
RUN apt-get update -y && apt-get install -y --no-install-recommends ca-certificates \
    && s=https://snapshot.ubuntu.com/ubuntu/${APT_SNAPSHOT} \
    && printf 'deb %s jammy%s main universe\n' "$s" "" "$s" -updates "$s" -security \
       > /etc/apt/sources.list \
    && apt-get update -y && apt-get install -y --no-install-recommends \
      autoconf automake bison bzip2 cmake file flex g++ gawk gcc \
      git gperf help2man libncurses-dev libtool-bin make meson ninja-build patch \
      python3 python3-dev rsync texinfo unzip wget xz-utils \
    && rm -rf /var/lib/apt/lists/*

ARG CTNG_VERSION=crosstool-ng-1.27.0
ARG CTNG_COMMIT=70c2b00ad79a0a21a48e5a0eedc9f91c374af21d
RUN git clone --depth 1 --branch ${CTNG_VERSION} https://github.com/crosstool-ng/crosstool-ng /opt/ctng-src \
    && cd /opt/ctng-src && test "$(git rev-parse HEAD)" = "${CTNG_COMMIT}" \
    && ./bootstrap && ./configure --prefix=/opt/ctng && make -j"$(nproc)" && make install \
    && rm -rf /opt/ctng-src
ENV PATH=/opt/ctng/bin:$PATH
