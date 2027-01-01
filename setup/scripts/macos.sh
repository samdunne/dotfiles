#!/usr/bin/env bash
# macOS preferences. Safe to run again. Nothing here needs sudo, and nothing
# turns off a macOS security feature.
set -euo pipefail

# Close System Settings so it doesn't overwrite what we're about to change
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1 || true

###############################################################################
# General                                                                     #
###############################################################################

# Green highlight colour
defaults write -g AppleHighlightColor -string "0.764700 0.976500 0.568600"

# Medium sidebar icons, and scrollbars that are always visible
defaults write -g NSTableViewDefaultSizeMode -int 2
defaults write -g AppleShowScrollBars -string "Always"

# Less animation
defaults write -g NSUseAnimatedFocusRing -bool false
defaults write -g NSWindowResizeTime -float 0.001

# Expand save and print panels by default
defaults write -g NSNavPanelExpandedStateForSaveMode -bool true
defaults write -g NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write -g PMPrintingExpandedStateForPrint -bool true
defaults write -g PMPrintingExpandedStateForPrint2 -bool true

# Save to disk rather than iCloud by default
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false

# Quit the printer app once the jobs are done
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Don't quit idle apps in the background
defaults write -g NSDisableAutomaticTermination -bool true

# Language, region and units
defaults write -g AppleLanguages -array "en-IE" "en-US"
defaults write -g AppleLocale -string "en_IE"
defaults write -g AppleMeasurementUnits -string "Centimeters"
defaults write -g AppleMetricUnits -bool true

###############################################################################
# Keyboard, trackpad and text                                                 #
###############################################################################

# Tab through every control in dialogs
defaults write -g AppleKeyboardUIMode -int 3

# Repeat keys when held, rather than offering accents
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 68

# No tap to click, and natural scrolling
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool false
defaults write -g com.apple.mouse.tapBehavior -int 0
defaults write -g com.apple.swipescrolldirection -bool true

# No smart quotes, smart dashes or autocorrect
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false

###############################################################################
# Screenshots                                                                 #
###############################################################################

defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

###############################################################################
# Finder                                                                      #
###############################################################################

# Allow quitting with ⌘Q, and skip the animations
defaults write com.apple.finder QuitMenuItem -bool true
defaults write com.apple.finder DisableAllAnimations -bool true

# New windows open the Desktop
defaults write com.apple.finder NewWindowTarget -string "PfDe"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/Desktop/"

# Show drives and servers on the Desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Show file extensions, the status bar, the path bar and the full path
defaults write -g AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# List view, and search the current folder
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Don't warn about changing extensions or emptying the Bin
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder WarnOnEmptyTrash -bool false

# Open folders immediately when dragging over them
defaults write -g com.apple.springing.enabled -bool true
defaults write -g com.apple.springing.delay -float 0

# Don't leave .DS_Store files on network or USB drives
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Open a window when a drive or disk image is mounted
defaults write com.apple.frameworks.diskimages auto-open-ro-root -bool true
defaults write com.apple.frameworks.diskimages auto-open-rw-root -bool true
defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool true

# Show ~/Library
chflags nohidden "$HOME/Library"

###############################################################################
# Dock and Mission Control                                                    #
###############################################################################

defaults write com.apple.dock tilesize -int 40
defaults write com.apple.dock autohide -bool false
defaults write com.apple.dock mineffect -string "scale"
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock show-process-indicators -bool true

# Make hidden apps translucent, and highlight the item under the pointer in stacks
defaults write com.apple.dock showhidden -bool true
defaults write com.apple.dock mouse-over-hilite-stack -bool true
defaults write com.apple.dock enable-spring-load-actions-on-all-items -bool true

# Don't group windows by app, or reorder Spaces by recent use
defaults write com.apple.dock expose-group-by-app -bool false
defaults write com.apple.dock mru-spaces -bool false

###############################################################################
# Apps                                                                        #
###############################################################################

# TextEdit: plain text in UTF-8
defaults write com.apple.TextEdit RichText -int 0
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

# Activity Monitor: show the main window and sort by CPU
defaults write com.apple.ActivityMonitor OpenMainWindow -bool true
defaults write com.apple.ActivityMonitor IconType -int 5
defaults write com.apple.ActivityMonitor SortColumn -string "CPUUsage"
defaults write com.apple.ActivityMonitor SortDirection -int 0

# Don't offer new drives to Time Machine
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

# macOS only lets a terminal with Full Disk Access change these. Without it, skip
# them rather than failing halfway.
skipped=0
protected() {
  defaults write "$@" 2>/dev/null || skipped=$((skipped + 1))
}

# Reduce transparency, and zoom with Ctrl + scroll
protected com.apple.universalaccess reduceTransparency -bool true
protected com.apple.universalaccess closeViewScrollWheelToggle -bool true
protected com.apple.universalaccess HIDScrollZoomModifierMask -int 262144
protected com.apple.universalaccess closeViewZoomFollowsFocus -bool true

# Safari: full addresses, developer tools, and don't open downloads automatically
protected com.apple.Safari ShowFullURLInSmartSearchField -bool true
protected com.apple.Safari IncludeDevelopMenu -bool true
protected com.apple.Safari AutoOpenSafeDownloads -bool false

###############################################################################

for app in Dock Finder SystemUIServer; do
  killall "$app" >/dev/null 2>&1 || true
done

if [ "$skipped" -gt 0 ]; then
  echo "Skipped $skipped protected settings. To apply them, give your terminal Full Disk Access and run this again."
fi
echo "Done. Some changes only take effect after you log out."
