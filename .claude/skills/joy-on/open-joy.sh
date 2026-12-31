#!/bin/bash
# Open 조이 (discord/start.sh) in a new tab of the Herdr space this runs in.
# One at a time: two would both answer the same message.
# DRY=1 prints the command instead of opening the tab.
set -euo pipefail
: "${HC_TERMINAL_ID:?run this from a Herdr terminal}"
cd "$(dirname "$0")/../../.."
if pgrep -qf -- '--channels plugin:discord@'; then echo "조이는 이미 켜져 있어요."; exit 0; fi
test -s discord/.env || { echo "discord/.env 에 봇 토큰이 없어요." >&2; exit 1; }

args=$(herdr-app ls | python3 -c '
import json, sys
terminal, repo = sys.argv[1:]
space = next(s["id"] for s in json.load(sys.stdin)["spaces"] for tab in s["tabs"]
             for t in tab["terminals"] if t["terminal"] == terminal)
print(json.dumps({"name": "조이", "space": space, "folder": repo,
                  "argv": ["/bin/zsh", "-lc", "exec ./discord/start.sh"]}, ensure_ascii=False))
' "$HC_TERMINAL_ID" "$PWD")
if [[ -n ${DRY:-} ]]; then echo "$args"; exit; fi
herdr-app do tab.new "$args" >/dev/null
echo "조이를 새 탭에서 켰어요."
