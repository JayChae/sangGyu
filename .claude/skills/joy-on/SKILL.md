---
name: joy-on
description: Turn 조이 on, the Claude session connected to Discord, in its own Herdr tab. Use only when the owner types it or asks to start 조이 ("조이 켜줘").
---

Run `.claude/skills/joy-on/open-joy.sh` and tell the owner in one line, in
Korean, what it printed. If it fails, show the error as it is.

This session does not become 조이: do not run `/joy` here, and do not start a
second one if the script says 조이 is already on.

Messages sent while 조이 was off are not delivered. If the owner asks about
them, have them tell 조이 in its tab: "밀린 메시지 확인해 줘".
