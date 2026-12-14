#!/usr/bin/env bash
set -euo pipefail

CMD="${1:-status}"
shift || true
STATE_DIR=".sisyphus"
LOOP_FILE="$STATE_DIR/ralph-loop.local.md"
BOULDER_FILE="$STATE_DIR/boulder.json"
WISDOM_FILE="$STATE_DIR/notepads/wisdom.md"

case "$CMD" in
  init)
    GOAL="${1:-Complete task}"
    shift || true
    MAX_ITER=25
    ULTRAWORK="false"
    PROMISE="DONE"
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --max-iterations) MAX_ITER="$2"; shift 2 ;;
        --ultrawork) ULTRAWORK="$2"; shift 2 ;;
        --promise) PROMISE="$2"; shift 2 ;;
        *) shift ;;
      esac
    done
    mkdir -p "$STATE_DIR"
    cat << EOSTATE > "$LOOP_FILE"
---
active: true
iteration: 1
max_iterations: $MAX_ITER
completion_promise: $PROMISE
ultrawork: $ULTRAWORK
started_at: $(date -u +%Y-%m-%dT%H:%M:%SZ)
---

$GOAL
EOSTATE
    echo "Initialized $LOOP_FILE (max_iterations=$MAX_ITER, ultrawork=$ULTRAWORK)"
    ;;
  status)
    [[ -f "$LOOP_FILE" ]] && cat "$LOOP_FILE" || echo "No active loop ($LOOP_FILE not found)"
    ;;
  step)
    [[ -f "$LOOP_FILE" ]] || { echo "No active loop"; exit 1; }
    python3 -c 'import re,sys; p=sys.argv[1]; s=open(p).read(); m=re.search(r"iteration:\s*(\d+)",s); n=int(m.group(1))+1 if m else 1; s=re.sub(r"iteration:\s*\d+",f"iteration: {n}",s,count=1); open(p,"w").write(s); print(f"Iteration -> {n}")' "$LOOP_FILE"
    ;;
  done)
    [[ -f "$LOOP_FILE" ]] && python3 -c 'import re,sys; p=sys.argv[1]; s=open(p).read(); s=re.sub(r"active:\s*true","active: false",s,count=1); open(p,"w").write(s); print("Loop marked done")' "$LOOP_FILE"
    ;;
  boulder-init)
    PLAN_PATH="${1:?Usage: loop-state.sh boulder-init <plan_path>}"
    mkdir -p "$STATE_DIR/notepads"
    [[ -f "$WISDOM_FILE" ]] || printf "# Wisdom Notepad\n\n" > "$WISDOM_FILE"
    python3 -c 'import json,sys,datetime; json.dump({"active_plan": sys.argv[1], "started_at": datetime.datetime.utcnow().isoformat()+"Z", "status": "in_progress", "completed_tasks": []}, open(sys.argv[2],"w"), indent=2)' "$PLAN_PATH" "$BOULDER_FILE"
    echo "Initialized $BOULDER_FILE for $PLAN_PATH"
    ;;
  *)
    echo "Usage: $0 {init|status|step|done|boulder-init}"
    exit 1
    ;;
esac
