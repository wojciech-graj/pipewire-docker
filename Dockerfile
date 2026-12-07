FROM debian:trixie-slim

ARG S6_OVERLAY_VERSION=3.2.3.2
ARG TARGETARCH

ENV DBUS_SESSION_BUS_ADDRESS="unix:path=/pipewire/bus" \
    ENABLE_PULSE=1 \
    HOME=/home/pw \
    PGID=1000 \
    PORT=8503 \
    PUID=1000 \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0 \
    XDG_RUNTIME_DIR=/pipewire

RUN apt-get update && apt-get install -y --no-install-recommends \
    alsa-utils \
    ca-certificates \
    dbus \
    libspa-0.2-bluetooth \
    pipewire \
    pipewire-pulse \
    util-linux \
    webhook \
    wget \
    wireplumber \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN wget -qO /tmp/s6-overlay-noarch.tar.xz "https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch.tar.xz" && \
    tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz && \
    if [ "$TARGETARCH" = "amd64" ]; then S6_ARCH="x86_64"; \
    elif [ "$TARGETARCH" = "arm64" ]; then S6_ARCH="aarch64"; \
    elif [ "$TARGETARCH" = "arm" ]; then S6_ARCH="armhf"; \
    else S6_ARCH="$TARGETARCH"; fi && \
    wget -qO /tmp/s6-overlay-${S6_ARCH}.tar.xz "https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-${S6_ARCH}.tar.xz" && \
    tar -C / -Jxpf /tmp/s6-overlay-${S6_ARCH}.tar.xz && \
    rm -f /tmp/*.tar.xz

RUN groupadd -g 1000 pw && \
    useradd -u 1000 -g 1000 -G audio -m -s /bin/bash pw

COPY root/ /
COPY LICENSE /

ENTRYPOINT ["/init"]
