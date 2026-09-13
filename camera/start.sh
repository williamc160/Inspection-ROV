#!/bin/sh

set -eu

WIDTH=$(jq -r '.video.width' /app/config.json)
HEIGHT=$(jq -r '.video.height' /app/config.json)
FPS=$(jq -r '.video.fps' /app/config.json)
BITRATE_KBPS=$(jq -r '.video.bitrate_kbps' /app/config.json)

HOST=$(jq -r '.network.host' /app/config.json)
PORT=$(jq -r '.network.port' /app/config.json)

BITRATE_BPS=$((BITRATE_KBPS * 1000))

echo "Starting percyROV camera stream"
echo "Resolution: ${WIDTH}x${HEIGHT}"
echo "Frame rate: ${FPS} FPS"
echo "H.264 bitrate: ${BITRATE_KBPS} kbps"
echo "Destination: ${HOST}:${PORT}"

exec gst-launch-1.0 -v \
    libcamerasrc \
    ! video/x-raw,width=${WIDTH},height=${HEIGHT},framerate=${FPS}/1,format=NV12,colorimetry=bt709,interlace-mode=progressive \
    ! v4l2h264enc extra-controls="controls,video_bitrate=${BITRATE_BPS},repeat_sequence_header=1" \
    ! "video/x-h264,stream-format=byte-stream,alignment=au,level=(string)4" \
    ! rtph264pay config-interval=1 pt=96 \
    ! tee name=rtp \
    rtp. ! queue ! udpsink host=${HOST} port=${PORT} sync=false async=false \
    rtp. ! queue ! udpsink host=127.0.0.1 port=5602 sync=false async=false
