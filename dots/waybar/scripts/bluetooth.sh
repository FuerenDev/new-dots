#!/usr/bin/env bash

BT=$(bluetoothctl show 2>/dev/null | grep "Powered:" | awk '{print $2}')

if [ "$BT" != "yes" ]; then
    echo "󰂲"
    exit 0
fi

if bluetoothctl devices Connected | grep -q .; then
    echo "󰂱"
else
    echo "󰂯"
fi
