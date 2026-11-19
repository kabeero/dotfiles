#!/usr/bin/env bash

KITTY_PID=$(pgrep -x kitty)
TAB_COUNT=$(kitty @ ls | jq '.tabs | length')
if [ "$TAB_COUNT" -gt 1 ]; then
    kitty @ set-tab-bar-style fade
else
    kitty @ set-tab-bar-style hidden
fi
