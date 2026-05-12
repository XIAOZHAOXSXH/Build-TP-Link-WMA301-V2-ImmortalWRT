#!/bin/bash
#
# DIY script for WMA301-V2 build based on WR30U
# Invert network ports: swap WAN (port@0) <-> LAN1 (port@3)

DTS_COMMON="target/linux/mediatek/dts/mt7981b-xiaomi-mi-router-common.dtsi"

if [ ! -f "$DTS_COMMON" ]; then
    echo "ERROR: $DTS_COMMON not found!"
    exit 1
fi

echo "=== Inverting network ports for WMA301-V2 ==="

# Patch MT7531 switch ports (&switch > ports)
# port@0: "wan" -> "lan1"
sed -i '/&switch {/,/port@6/{/port@0 {/{n;s/label = "wan"/label = "lan1"/}}' "$DTS_COMMON"
# port@3: "lan4" -> "wan"
sed -i '/&switch {/,/port@6/{/port@3 {/{n;s/label = "lan4"/label = "wan"/}}' "$DTS_COMMON"

# Patch AN8855 switch ports (&mfd > ethernet-switch > ports)
# port@0: "wan" -> "lan1"
sed -i '/ethernet-switch {/,/port@5 {/{/port@0 {/{n;s/label = "wan"/label = "lan1"/}}' "$DTS_COMMON"
# port@3: "lan4" -> "wan"
sed -i '/ethernet-switch {/,/port@5 {/{/port@3 {/{n;s/label = "lan4"/label = "wan"/}}' "$DTS_COMMON"

echo "=== Verifying port inversion ==="
echo "MT7531 switch ports:"
sed -n '/&switch {/,/port@6 {/p' "$DTS_COMMON" | grep 'label'
echo ""
echo "AN8855 switch ports:"
sed -n '/ethernet-switch {/,/port@5 {/p' "$DTS_COMMON" | grep 'label'

echo ""
echo "=== Port inversion complete ==="
