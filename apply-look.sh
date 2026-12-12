#!/bin/sh
# Re-apply Rex app settings that don't live in init.lua.
# Needs Rex > Settings > General > Remote Control turned on.
set -e
cd "$(dirname "$0")"
rex="${REX_BIN_DIR:+$REX_BIN_DIR/}rex"

"$rex" do client.theme.import path="$PWD/catppuccin-macchiato.conf"
"$rex" do client.setting.terminal.advanced_fonts.ligatures value=false
