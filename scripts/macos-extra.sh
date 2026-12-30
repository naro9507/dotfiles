#!/bin/bash
# miseの設定ファイルでは宣言できないmacOS設定。必要なときだけ mise run macos-extra で動かす。
set -uo pipefail

# タイムゾーン(miseの設定だと、反映後の確認に失敗して全体が止まる)
sudo systemsetup -settimezone Asia/Tokyo
# 起動音を消す
sudo nvram SystemAudioVolume=" "
# ふたを開けたら起きる(ふたの無いMacでは毎回「未設定」と判定されるため、miseでは宣言しない)
sudo pmset -a lidwake 1
# 充電中はスリープしない
sudo pmset -c sleep 0
# フリーズしたら自動で再起動する
sudo systemsetup -setrestartfreeze on
# ~/Library と /Volumes をFinderに表示する
chflags nohidden "$HOME/Library"
sudo chflags nohidden /Volumes

# Control+スクロールで拡大する(ターミナルに「フルディスクアクセス」が必要)
defaults write com.apple.universalaccess closeViewScrollWheelToggle -bool true
defaults write com.apple.universalaccess HIDScrollZoomModifierMask -int 262144
defaults write com.apple.universalaccess closeViewZoomFollowsFocus -bool true

# Bluetoothヘッドホンの音質を上げる
for key in "Apple Bitpool Max (editable)" "Apple Bitpool Min (editable)" \
  "Apple Initial Bitpool (editable)" "Apple Initial Bitpool Min (editable)" \
  "Negotiated Bitpool" "Negotiated Bitpool Max" "Negotiated Bitpool Min"; do
  defaults write com.apple.BluetoothAudioAgent "$key" 80
done
