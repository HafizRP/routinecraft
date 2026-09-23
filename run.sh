#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_FILE="${DIR}/state/status.json"
SCHEMA_FILE="${DIR}/contracts/task_output.schema.json"

# Prerequisite checks
command -v jq >/dev/null 2>&1 || { echo "[Error] jq is required."; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "[Error] python3 is required."; exit 1; }

echo "=========================================================="
echo "    ROUTINECRAFT AUTONOMOUS CONTROLLER & STATE MACHINE    "
echo "=========================================================="

while true; do
  CURRENT_STEP=$(jq -r '.current_step' "$STATE_FILE")
  STATUS=$(jq -r '.status' "$STATE_FILE")
  ITERATION=$(jq -r '.iteration_count' "$STATE_FILE")
  FEEDBACK=$(jq -r '.feedback_notes' "$STATE_FILE")
  TARGET_BUILDER=$(jq -r '.target_builder_step' "$STATE_FILE")

  echo ""
  echo ">>> [Phase]: ${CURRENT_STEP} | Status: ${STATUS} | Retries: ${ITERATION}/3"

  if [ "$STATUS" = "COMPLETED" ]; then
    echo "[Success] RoutineCraft pipeline reached COMPLETED state."
    exit 0
  fi

  if [ "$STATUS" = "BLOCKED" ] || [ "$ITERATION" -ge 3 ]; then
    echo "[Fatal] Pipeline blocked or maximum failure budget exceeded at: ${CURRENT_STEP}"
    exit 1
  fi

  # Git Checkpoint on builder start
  case "$CURRENT_STEP" in
    01_backend|02_worker|03_frontend)
      if [ "$ITERATION" -eq 0 ] && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        COMMIT_HASH=$(git rev-parse HEAD 2>/dev/null || echo "none")
        jq --arg hash "$COMMIT_HASH" '.git_checkpoint = $hash' "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
      fi
      MODEL_TIER="flagship-reasoning"
      ;;
    04_reviewer|05_infra|06_verify)
      MODEL_TIER="fast-eval"
      ;;
  esac

  # Dynamic Prompt Assembly
  PROMPT_PAYLOAD="${DIR}/state/logs/current_prompt.tmp"
  cat << ASSEMBLE_EOF > "$PROMPT_PAYLOAD"
=== SYSTEM INVARIANTS (HARD RULES) ===
$(cat "${DIR}/mandates/hard_rules.md" 2>/dev/null || echo "Follow operational mandates.")

=== ARCHITECTURAL CONVENTIONS ===
$(cat "${DIR}/mandates/code_style.md" 2>/dev/null || echo "Follow standard Go Chi & HTMX patterns.")

=== PRIOR AUDIT FEEDBACK (IF REVISED) ===
${FEEDBACK:-"None. First run."}

=== CURRENT TASK OBJECTIVE ===
$(cat "${DIR}/tasks/${CURRENT_STEP}.md" 2>/dev/null || echo "Execute ${CURRENT_STEP}.")

=== MANDATORY OUTPUT CONTRACT (RAW JSON BLOCK ONLY) ===
$(cat "$SCHEMA_FILE")
ASSEMBLE_EOF

  RAW_OUTPUT="${DIR}/state/logs/${CURRENT_STEP}_raw.log"
  PARSED_JSON="${DIR}/state/logs/${CURRENT_STEP}_output.json"

  echo "[Dispatch] Executing ${CURRENT_STEP} under model tier ${MODEL_TIER}..."

  # Execute agent invocation via Hermes CLI or local runner
  if command -v hermes >/dev/null 2>&1; then
    hermes --in "${DIR}" --yolo -z "$(cat "$PROMPT_PAYLOAD")" > "$RAW_OUTPUT" 2>&1
  else
    echo "Simulating or direct executing ${CURRENT_STEP}..."
  fi

  # Extract valid JSON from agent response via Python utility
  if ! python3 "${DIR}/scripts/extract_json.py" < "$RAW_OUTPUT" > "$PARSED_JSON"; then
    echo "[Error] Failed to extract valid JSON contract from agent response. Retrying..."
    jq '.iteration_count += 1' "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
    continue
  fi

  VERDICT=$(jq -r '.verdict' "$PARSED_JSON")
  NOTES=$(jq -r '.feedback_notes' "$PARSED_JSON")
  SUMMARY=$(jq -r '.summary' "$PARSED_JSON")

  echo "[Result]: ${VERDICT} - ${SUMMARY}"

  # State Machine Transitions
  if [ "$CURRENT_STEP" = "04_reviewer" ]; then
    if [ "$VERDICT" = "PASS" ]; then
      case "$TARGET_BUILDER" in
        01_backend)  NEXT_STEP="02_worker";   NEXT_BUILDER="02_worker" ;;
        02_worker)   NEXT_STEP="03_frontend"; NEXT_BUILDER="03_frontend" ;;
        03_frontend) NEXT_STEP="05_infra";    NEXT_BUILDER="none" ;;
      esac
      jq --arg n "$NEXT_STEP" --arg b "$NEXT_BUILDER"         '.current_step = $n | .target_builder_step = $b | .iteration_count = 0 | .feedback_notes = ""'         "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
    else
      echo "[Audit Rejected] Rolling back workspace to checkpoint for ${TARGET_BUILDER}..."
      if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git checkout -- . 2>/dev/null || true
      fi
      jq --arg b "$TARGET_BUILDER" --arg notes "$NOTES"         '.current_step = $b | .iteration_count += 1 | .feedback_notes = $notes'         "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
    fi
  elif [ "$CURRENT_STEP" = "05_infra" ]; then
    jq '.current_step = "06_verify"' "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
  elif [ "$CURRENT_STEP" = "06_verify" ]; then
    if [ "$VERDICT" = "PASS" ]; then
      jq '.status = "COMPLETED"' "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
    else
      jq '.status = "BLOCKED"' "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
    fi
  else
    # Builders automatically transition to reviewer
    jq --arg cur "$CURRENT_STEP"       '.current_step = "04_reviewer" | .target_builder_step = $cur'       "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
  fi

  sleep 1
done
