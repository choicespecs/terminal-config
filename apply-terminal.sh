#!/usr/bin/env bash
set -euo pipefail

if [[ $(uname -s) != Darwin ]]; then
  printf 'This script applies profiles in Apple Terminal on macOS.\n' >&2
  exit 1
fi

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
profile_name=Catppuccin-Mocha
terminal_tty=
if [[ ${TERM_PROGRAM:-} == Apple_Terminal && -t 0 ]]; then
  terminal_tty=$(tty)
fi

profile_exists() {
  osascript - "$profile_name" <<'APPLESCRIPT'
on run argv
  set profileName to item 1 of argv
  tell application "Terminal" to return exists (settings set profileName)
end run
APPLESCRIPT
}

if [[ $(profile_exists) != true ]]; then
  open -g -a Terminal "$repo_dir/Catppuccin-Mocha.terminal"
fi

osascript - "$profile_name" "$terminal_tty" <<'APPLESCRIPT'
on run argv
  set profileName to item 1 of argv
  set invokingTTY to item 2 of argv
  tell application "Terminal"
    repeat 40 times
      if exists (settings set profileName) then exit repeat
      delay 0.25
    end repeat
    if not (exists (settings set profileName)) then error "Terminal could not import the profile."

    set theme to settings set profileName
    set default settings to theme

    if invokingTTY is not "" then
      repeat with terminalWindow in windows
        repeat with terminalTab in tabs of terminalWindow
          if tty of terminalTab is invokingTTY then
            set current settings of terminalTab to theme
            return "Applied " & profileName & " to this tab and set it as the default."
          end if
        end repeat
      end repeat
      return "Set " & profileName & " as the default. The invoking tab was unavailable."
    end if

    if (count of windows) > 0 then
      set current settings of selected tab of front window to theme
      return "Applied " & profileName & " to the front Terminal tab and set it as the default."
    end if
    return "Set " & profileName & " as the default for new Terminal tabs."
  end tell
end run
APPLESCRIPT
