#!/bin/sh
# Re-apply Rex app settings that don't live in init.lua.
# Needs Rex > Settings > General > Remote Control turned on.
set -e
cd "$(dirname "$0")"
rex="${REX_BIN_DIR:+$REX_BIN_DIR/}rex"

"$rex" do client.theme.import path="$PWD/catppuccin-macchiato.conf"
"$rex" do client.setting.terminal.advanced_fonts.ligatures value=false
"$rex" do client.setting.terminal.typography.size value=14
"$rex" do client.setting.terminal.selection.copy_on_select value=true # pairs with ctrl+s o in init.lua


# "Zen": flat classic chrome, no outlines; focus shown by dimming the rest. Roomy, calm cursor.
"$rex" do client.setting.interface.appearance.style value=classic
"$rex" do client.setting.interface.appearance.tint value=true
"$rex" do client.setting.interface.active_panes.active_border value=false
"$rex" do client.setting.interface.inactive_panes.content_opacity reset=true
"$rex" do client.setting.interface.inactive_panes.content_opacity decrease=4
"$rex" do client.setting.interface.panes.headers value=hidden
"$rex" do client.setting.interface.toolbar.auto_hide_toolbar value=on_hover
"$rex" do client.setting.interface.panes.density value=comfortable
"$rex" do client.setting.interface.pane_padding.horizontal reset=true
"$rex" do client.setting.interface.pane_padding.horizontal increase=4
"$rex" do client.setting.interface.pane_padding.vertical reset=true
"$rex" do client.setting.interface.pane_padding.vertical increase=3
"$rex" do client.setting.terminal.cursor.style value=block
"$rex" do client.setting.terminal.cursor.shaders value=false
"$rex" do client.setting.interface.animation.style value=natural
