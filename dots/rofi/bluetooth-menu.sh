#!/usr/bin/env bash

# ── Yardımcı fonksiyonlar ────────────────────────────────────────────
ROFI_THEME="$HOME/.config/rofi/themes/gtk-dark.rasi"

rofi_cmd() {
    rofi -dmenu \
        -theme "$ROFI_THEME" \
        -p "$1" \
        "$@"
}

notify() {
    notify-send -i bluetooth "$1" "$2"
}

# ── Bluetooth açık mı? ───────────────────────────────────────────────
bt_power() {
    bluetoothctl show | grep -q "Powered: yes" && echo "on" || echo "off"
}

# ── Ana menü ────────────────────────────────────────────────────────
main_menu() {
    local power
    power=$(bt_power)

    local toggle_label
    if [[ "$power" == "on" ]]; then
        toggle_label="󰂯  Bluetooth Kapat"
    else
        toggle_label="󰂲  Bluetooth Aç"
    fi

    local options="$toggle_label\n󰂴  Cihazlara Bağlan\n󰂲  Bağlantıyı Kes\n󰑓  Yeni Cihaz Tara"

    local choice
    choice=$(echo -e "$options" | rofi_cmd "Bluetooth" -no-show-icons -format i -selected-row 0)

    case "$choice" in
        0) toggle_power ;;
        1) connect_menu ;;
        2) disconnect_menu ;;
        3) scan_menu ;;
        *) exit 0 ;;
    esac
}

# ── Bluetooth aç/kapat ──────────────────────────────────────────────
toggle_power() {
    if [[ "$(bt_power)" == "on" ]]; then
        bluetoothctl power off
        notify "Bluetooth" "Kapatıldı"
    else
        bluetoothctl power on
        notify "Bluetooth" "Açıldı"
    fi
}

# ── Eşleşmiş cihazları listele ──────────────────────────────────────
paired_devices() {
    bluetoothctl devices 2>/dev/null | grep "^Device" | awk '{$1=""; $2=""; print $0}' | sed 's/^ *//'
}

paired_macs() {
    bluetoothctl devices 2>/dev/null | grep "^Device" | awk '{print $2}'
}

# ── Bağlan menüsü ───────────────────────────────────────────────────
connect_menu() {
    local devices
    devices=$(paired_devices)

    if [[ -z "$devices" ]]; then
        notify "Bluetooth" "Eşleşmiş cihaz yok"
        exit 0
    fi

    local choice
    choice=$(echo -e "$devices" | rofi_cmd "Bağlan" -no-show-icons -format i)
    [[ -z "$choice" ]] && exit 0

    local mac
    mac=$(bluetoothctl devices 2>/dev/null | grep "^Device" | awk "NR==$((choice+1)) {print \$2}")
    local name
    name=$(echo -e "$devices" | sed -n "$((choice+1))p")

    bluetoothctl -- connect "$mac" && \
        notify "Bluetooth" "Bağlandı: $name" || \
        notify "Bluetooth" "Bağlanılamadı: $name"
}

# ── Bağlantıyı kes menüsü ───────────────────────────────────────────
disconnect_menu() {
    local connected_list
    connected_list=$(bluetoothctl -- devices Connected 2>/dev/null | grep "^Device" | awk '{$1=""; $2=""; print $0}' | sed 's/^ *//')

    [[ -z "$connected_list" ]] && { notify "Bluetooth" "Bağlı cihaz yok"; exit 0; }

    local choice
    choice=$(echo -e "$connected_list" | rofi_cmd "Bağlantıyı Kes" -no-show-icons -format i)
    [[ -z "$choice" ]] && exit 0

    local mac
    mac=$(bluetoothctl -- devices Connected 2>/dev/null | grep "^Device" | awk "NR==$((choice+1)) {print \$2}")
    local name
    name=$(echo -e "$connected_list" | sed -n "$((choice+1))p")

    bluetoothctl -- disconnect "$mac" && \
        notify "Bluetooth" "Kesildi: $name" || \
        notify "Bluetooth" "Kesilemedi: $name"
}

# ── Yeni cihaz tara ─────────────────────────────────────────────────
scan_menu() {
    notify "Bluetooth" "Taranıyor... (10sn)"
    bluetoothctl -- scan on &>/dev/null &
    sleep 10
    kill %1 2>/dev/null

    local devices
    devices=$(bluetoothctl -- devices 2>/dev/null | grep "^Device" | awk '{$1=""; $2=""; print $0}' | sed 's/^ *//' | sort -u)

    [[ -z "$devices" ]] && { notify "Bluetooth" "Cihaz bulunamadı"; exit 0; }

    local choice
    choice=$(echo -e "$devices" | rofi_cmd "Eşleştir" -no-show-icons -format i)
    [[ -z "$choice" ]] && exit 0

    local mac
    mac=$(bluetoothctl -- devices 2>/dev/null | grep "^Device" | awk "NR==$((choice+1)) {print \$2}")
    local name
    name=$(echo -e "$devices" | sed -n "$((choice+1))p")

    notify "Bluetooth" "Eşleştiriliyor: $name"
    bluetoothctl -- pair "$mac" && \
        bluetoothctl -- connect "$mac" && \
        notify "Bluetooth" "Bağlandı: $name" || \
        notify "Bluetooth" "Eşleştirme başarısız: $name"
}

# ── Giriş noktası ───────────────────────────────────────────────────
main_menu