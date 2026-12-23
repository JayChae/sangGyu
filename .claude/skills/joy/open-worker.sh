#!/bin/bash
# Open a worker agent for one request: its own worktree and branch, in a pane
# beside the front desk.   echo "the task" | open-worker.sh <number> <branch>
# DRY=1 makes the worktree but prints the command instead of opening the pane.
set -euo pipefail
number=${1:-} branch=${2:-}
[[ $number =~ ^[0-9]+$ && $branch =~ ^[a-z0-9][a-z0-9-]{0,27}$ ]] || {
  echo "usage: open-worker.sh <number> <branch: a-z 0-9 -, at most 28>" >&2; exit 2; }
: "${HC_TERMINAL_ID:?run this from a Herdr terminal}"
task=$(cat); [[ -n $task ]] || { echo "no task on stdin" >&2; exit 2; }

cd "$(dirname "$0")/../../.."
repo=$PWD dir=$PWD/discord/worktrees/$number
pane=$(herdr-app ls | python3 -c '
import json, sys
print(next(t["pane"] for s in json.load(sys.stdin)["spaces"] for tab in s["tabs"]
           for t in tab["terminals"] if t["terminal"] == sys.argv[1]))
' "$HC_TERMINAL_ID")
git fetch -q origin main
git worktree add -q -b "$branch" "$dir" origin/main
ln -s "$repo/arts" "$dir/arts"   # git-ignored, so a worktree comes without it

args=$(python3 -c '
import json, sys
pane, folder, name, prompt = sys.argv[1:]
print(json.dumps({"direction": "right", "pane": pane, "argv": ["/bin/zsh", "-lc",
    "cd \"$1\" && exec claude --name \"$2\" \"$3\"", "zsh", folder, name, prompt]}))
' "$pane" "$dir" "joy-$number" "/joy-worker Request $number. Front desk: $HC_TERMINAL_ID. Task: $task")
if [[ -n ${DRY:-} ]]; then echo "$args"; else herdr-app do pane.split "$args"; fi
