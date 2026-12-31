#!/usr/bin/env bash
# macOS preference tweaks. Safe to re-run.
# Usage: ./tools/macos/customizations.sh
# Some settings (input, appearance) only take full effect after logging out.
#
# Window-management defaults (Spaces, drag gesture, window animations) live in
# nix/system/aerospace.nix, not here.
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "customizations.sh: macOS only" >&2
  exit 1
fi

# com.apple.universalaccess is protected: the terminal needs Full Disk Access.
write_accessibility() {
  defaults write com.apple.universalaccess "$@" ||
    echo "skipped accessibility setting '$1': give this terminal Full Disk Access and re-run" >&2
}

# --- Keyboard ----------------------------------------------------------------
defaults write -g KeyRepeat -int 3                       # lower is faster
defaults write -g InitialKeyRepeat -int 12               # shorter delay until repeat
defaults write -g ApplePressAndHoldEnabled -bool false   # hold repeats the key, no accent menu

disable_shortcut() { # <id> <character code> <key code> <modifier mask>
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" "
<dict>
  <key>enabled</key><false/>
  <key>value</key><dict>
    <key>type</key><string>standard</string>
    <key>parameters</key><array>
      <integer>$2</integer><integer>$3</integer><integer>$4</integer>
    </array>
  </dict>
</dict>"
}
disable_shortcut 64 32 49 1048576   # Spotlight: Cmd+Space
# Switch to Desktop 1-6: Option+1-6, left to AeroSpace
disable_shortcut 118 49 18 524288
disable_shortcut 119 50 19 524288
disable_shortcut 120 51 20 524288
disable_shortcut 121 52 21 524288
disable_shortcut 122 53 23 524288
disable_shortcut 123 54 22 524288

# Dvorak as the only layout, plus the emoji & symbols viewer
dvorak='<dict>
  <key>InputSourceKind</key><string>Keyboard Layout</string>
  <key>KeyboardLayout ID</key><integer>16300</integer>
  <key>KeyboardLayout Name</key><string>Dvorak</string>
</dict>'
character_viewer='<dict>
  <key>Bundle ID</key><string>com.apple.CharacterPaletteIM</string>
  <key>InputSourceKind</key><string>Non Keyboard Input Method</string>
</dict>'
defaults write com.apple.HIToolbox AppleEnabledInputSources -array "$character_viewer" "$dvorak"
defaults write com.apple.HIToolbox AppleSelectedInputSources -array "$dvorak"
defaults write com.apple.HIToolbox AppleCurrentKeyboardLayoutInputSourceID -string com.apple.keylayout.Dvorak

# --- Mouse & trackpad --------------------------------------------------------
defaults write -g com.apple.mouse.linear -bool true      # no pointer acceleration
defaults write -g com.apple.mouse.scaling -float 0.5
defaults write -g com.apple.trackpad.scaling -float 0.875

# Built-in and Bluetooth trackpads keep separate copies
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write "$domain" Clicking -bool true           # tap to click
  defaults write "$domain" TrackpadThreeFingerVertSwipeGesture -int 0
  defaults write "$domain" TrackpadTwoFingerFromRightEdgeSwipeGesture -int 0 # Notification Center
done
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1
defaults -currentHost write -g com.apple.trackpad.threeFingerVertSwipeGesture -int 0
defaults -currentHost write -g com.apple.trackpad.twoFingerFromRightEdgeSwipeGesture -int 0

# --- Appearance & text size --------------------------------------------------
defaults write -g AppleInterfaceStyleSwitchesAutomatically -bool true # auto light/dark
defaults write -g AppleIconAppearanceTheme -string RegularAutomatic
defaults write -g NSTableViewDefaultSizeMode -int 1      # small sidebar icons
defaults write -g _HIHideMenuBar -bool true              # auto-hide the menu bar

# Accessibility > Display > Text size: smallest
defaults write -g UIPreferredContentSizeCategoryName -string UICTContentSizeCategoryXS
write_accessibility FontSizeCategory -dict-add global XXXS
write_accessibility reduceMotion -bool true

# --- Sound -------------------------------------------------------------------
defaults write -g com.apple.sound.uiaudio.enabled -int 0 # no interface sound effects
defaults write -g com.apple.sound.beep.feedback -int 1   # play feedback on volume change
defaults write -g com.apple.sound.beep.volume -float 0.6065307 # alert volume 50%

# --- Dock & desktop ----------------------------------------------------------
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -float 32
defaults write com.apple.dock mru-spaces -bool false     # don't reorder Spaces by use
defaults write com.apple.dock showDesktopGestureEnabled -bool false

# Click wallpaper to reveal desktop: Only in Stage Manager
# (stops windows sliding aside when the desktop is clicked)
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
# Hide desktop icons and widgets, normally and in Stage Manager (files stay in ~/Desktop)
defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true
defaults write com.apple.WindowManager HideDesktop -bool true
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true

# --- Menu bar clock ----------------------------------------------------------
defaults write com.apple.menuextra.clock IsAnalog -bool true
defaults write com.apple.menuextra.clock ShowDate -int 0
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool false

# --- Finder ------------------------------------------------------------------
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv # list view
defaults write com.apple.finder FXPreferredGroupBy -string Kind
defaults write com.apple.finder NewWindowTarget -string PfHm      # new windows open home
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Icon and label sizes are nested too deep for `defaults write`
finder_plist="$(mktemp)"
trap 'rm -f "$finder_plist"' EXIT
defaults export com.apple.finder "$finder_plist"
set_icon_view() { # <view> <key> <type> <value>
  local key=":$1:IconViewSettings:$2"
  /usr/libexec/PlistBuddy -c "Set $key $4" "$finder_plist" >/dev/null 2>&1 ||
    /usr/libexec/PlistBuddy -c "Add $key $3 $4" "$finder_plist"
}
for view in DesktopViewSettings StandardViewSettings; do
  set_icon_view "$view" textSize real 10
  set_icon_view "$view" gridSpacing real 54
done
set_icon_view DesktopViewSettings iconSize real 48
set_icon_view DesktopViewSettings arrangeBy string dateAdded
set_icon_view StandardViewSettings iconSize real 40
defaults import com.apple.finder "$finder_plist"

# --- Screenshots -------------------------------------------------------------
mkdir -p "$HOME/Pictures/screens"
for key in location location-screenshot location-screenrecording; do
  # shellcheck disable=SC2088 # macOS expands the tilde itself
  defaults write com.apple.screencapture "$key" -string "~/Pictures/screens"
done

# --- Apply -------------------------------------------------------------------
# Reload keyboard shortcuts and input settings without logging out
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u || true

for service in Dock Finder SystemUIServer ControlCenter WindowManager; do
  killall "$service" 2>/dev/null || true
done
