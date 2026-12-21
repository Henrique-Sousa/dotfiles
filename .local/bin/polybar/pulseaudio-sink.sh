#!/bin/sh

sink=$(pactl get-default-sink)

case "$sink" in
    "alsa_output.pci-0000_00_1f.3.analog-stereo")   echo "speakers" ;;
    "alsa_output.pci-0000_00_1f.3.hdmi-stereo")     echo "hdmi" ;;
    "bluez_sink.4C_3C_8F_55_06_17.a2dp_sink")       echo "bluetooth" ;;
    *)                                              echo "$sink" ;;
esac
