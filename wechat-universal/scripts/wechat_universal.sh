#!/usr/bin/env bash
set -euo pipefail

# 获取 skill 目录的绝对路径
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
  cat <<'EOF'
Usage:
  wechat_universal.sh contact <name>
  wechat_universal.sh sessions [limit]
  wechat_universal.sh unread [limit]
  wechat_universal.sh history <chat> [limit]
  wechat_universal.sh search <keyword> [chat] [limit]
  wechat_universal.sh members <group>
  wechat_universal.sh favorites [limit]
  wechat_universal.sh send <contact> <message>
EOF
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing command: $1" >&2
    echo "Install wechat-cli with: pip install wechat-cli" >&2
    echo "Or: npm install -g @canghe_ai/wechat-cli" >&2
    exit 1
  }
}

ensure_wechat_cli() {
  need_cmd wechat-cli
}

ensure_desktop_send_ready() {
  if [[ "$(uname)" != "Darwin" ]]; then
    echo "Desktop send is only supported on macOS" >&2
    exit 2
  fi

  command -v osascript >/dev/null 2>&1 || {
    echo "Missing osascript (should be available on macOS)" >&2
    exit 1
  }

  command -v cliclick >/dev/null 2>&1 || {
    echo "Missing cliclick. Install with: brew install cliclick" >&2
    exit 1
  }

  local ui_enabled
  ui_enabled="$(osascript -e 'tell application "System Events" to return UI elements enabled' 2>/dev/null || echo false)"
  if [[ "$ui_enabled" != "true" ]]; then
    echo "Accessibility / UI scripting is not enabled." >&2
    echo "Enable it in: System Settings -> Privacy & Security -> Accessibility" >&2
    exit 2
  fi

  if [[ ! -d /Applications/WeChat.app && ! -d "$HOME/Applications/WeChat.app" ]]; then
    echo "WeChat.app not found." >&2
    exit 3
  fi
}

send_message() {
  local contact="$1"
  local msg="$2"

  ensure_wechat_cli
  ensure_desktop_send_ready

  echo "=== Verifying contact ==="
  local found
  found="$(wechat-cli contacts --query "$contact" --format text || true)"
  if [[ -z "$found" || "$found" == *"找到 0 个联系人"* ]]; then
    echo "Contact not found: $contact" >&2
    exit 4
  fi

  echo "$found"
  echo ""
  echo "=== Attempting desktop send ==="

  osascript <<APPLESCRIPT
tell application "WeChat" to activate
delay 1.2
tell application "System Events"
  tell process "WeChat"
    set frontmost to true
    keystroke "f" using command down
    delay 1
    set the clipboard to "$contact"
    keystroke "v" using command down
    delay 1
    key code 36
    delay 1.5
    set the clipboard to "$msg"
    keystroke "v" using command down
    delay 0.8
    key code 36
  end tell
end tell
APPLESCRIPT

  echo "Attempted send to: $contact"
  echo "Message: $msg"
  echo ""
  echo "Note: Please check WeChat window to confirm the message was sent successfully."
}

main() {
  if [[ $# -lt 1 ]]; then
    usage
    exit 1
  fi

  local cmd="$1"
  shift || true

  case "$cmd" in
    contact)
      [[ $# -ge 1 ]] || { usage; exit 1; }
      ensure_wechat_cli
      wechat-cli contacts --query "$1" --format text
      ;;
    sessions)
      ensure_wechat_cli
      wechat-cli sessions --limit "${1:-10}" --format text
      ;;
    unread)
      ensure_wechat_cli
      wechat-cli unread --limit "${1:-10}" --format text
      ;;
    history)
      [[ $# -ge 1 ]] || { usage; exit 1; }
      ensure_wechat_cli
      wechat-cli history "$1" --limit "${2:-50}" --format text
      ;;
    search)
      [[ $# -ge 1 ]] || { usage; exit 1; }
      ensure_wechat_cli
      local keyword="$1"
      local chat="${2:-}"
      local limit="${3:-20}"
      if [[ -n "$chat" ]]; then
        wechat-cli search "$keyword" --chat "$chat" --limit "$limit" --format text
      else
        wechat-cli search "$keyword" --limit "$limit" --format text
      fi
      ;;
    members)
      [[ $# -ge 1 ]] || { usage; exit 1; }
      ensure_wechat_cli
      wechat-cli members "$1" --format text
      ;;
    favorites)
      ensure_wechat_cli
      wechat-cli favorites --limit "${1:-10}" --format text
      ;;
    send)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      send_message "$1" "$2"
      ;;
    *)
      usage
      exit 1
      ;;
  esac
}

main "$@"