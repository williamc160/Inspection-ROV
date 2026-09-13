FROM arm32v7/debian:bullseye-slim

ENV DEBIAN_FRONTEND=noninteractive

LABEL version="0.1.0"

LABEL authors='[
  {
    "name": "William Cann",
    "email": "williamcann160@hotmail.com"
  }
]'

LABEL company='{
  "about": "PercyROV camera streaming subsystem",
  "name": "William Cann",
  "email": "williamcann160@hotmail.com"
}'

LABEL links='{
  "github": "https://github.com/williamc160/Inspection-ROV"
}'

LABEL type="device-integration"

LABEL tags='[
  "camera",
  "video",
  "rov",
  "h264",
  "streaming"
]'

LABEL permissions='{
  "HostConfig": {
    "Privileged": true,
    "NetworkMode": "host",
    "Binds": [
      "/run/udev:/run/udev:ro"
    ]
  }
}'
RUN printf '%s\n' \
    'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/20260831T235959Z bullseye main' \
    'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian-security/20260831T235959Z bullseye-security main' \
    > /etc/apt/sources.list

RUN apt-get \
        -o Acquire::Retries=20 \
        -o Acquire::http::Timeout=120 \
        update && \
    apt-get \
        -o Acquire::Retries=20 \
        -o Acquire::http::Timeout=120 \
        install -y --no-install-recommends \
        ca-certificates \
        git \
        build-essential \
        meson \
        ninja-build \
        pkg-config \
        python3 \
        python3-yaml \
        python3-ply \
	python3-pip \
        python3-jinja2 \
        libboost-dev \
        libgnutls28-dev \
        openssl \
        libudev-dev \
        libglib2.0-dev \
        libgstreamer1.0-dev \
	libyaml-dev \
        libgstreamer-plugins-base1.0-dev \
        gstreamer1.0-tools \
        gstreamer1.0-plugins-base \
        gstreamer1.0-plugins-good \
        jq \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir meson==0.63.3

RUN meson --version && pkg-config --modversion yaml-0.1

RUN git clone https://github.com/raspberrypi/libcamera.git /opt/libcamera && \
    cd /opt/libcamera && \
    git checkout bde9b04f && \
    meson setup build \
        --buildtype=release \
        -Dpipelines=rpi/vc4 \
        -Dipas=rpi/vc4 \
        -Dv4l2=true \
        -Dgstreamer=enabled \
        -Dtest=false \
        -Dlc-compliance=disabled \
        -Dcam=disabled \
        -Dqcam=disabled \
        -Ddocumentation=disabled \
        -Dpycamera=disabled && \
    ninja -C build && \
    ninja -C build install && \
    ldconfig

ENV LD_LIBRARY_PATH=/usr/local/lib/arm-linux-gnueabihf
ENV GST_PLUGIN_PATH=/usr/local/lib/arm-linux-gnueabihf/gstreamer-1.0

WORKDIR /app

COPY start.sh /app/start.sh
COPY config.json /app/config.json

RUN chmod +x /app/start.sh

ENTRYPOINT ["/app/start.sh"]
