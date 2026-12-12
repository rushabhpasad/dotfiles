#!/bin/bash
set -euo pipefail

PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export PATH

LOG="$HOME/$(basename "$0" .sh).log"
LOG_MAX_BYTES=5242880  # 5 MiB
LOCK="$HOME/.cache/brew-maintenance.lock"

timestamp() {
  date '+%Y-%m-%d %H:%M:%S'
}

log() {
  local msg
  msg="[$(timestamp)] $*"

  if [[ -f "$LOG" && $(stat -f%z "$LOG" 2>/dev/null || echo 0) -gt $LOG_MAX_BYTES ]]; then
    mv "$LOG" "$LOG.1"
  fi

  echo "$msg" >> "$LOG"

  if [[ -t 1 ]]; then
    echo "$msg"
  fi
}

run_cmd() {
  if [[ -t 1 ]]; then
    if ! "$@" 2>&1 | tee -a "$LOG"; then
      log "WARN: command failed → $*"
      return 1
    fi
  else
    if ! "$@" >> "$LOG" 2>&1; then
      log "WARN: command failed → $*"
      return 1
    fi
  fi
}

log "Starting brew maintenance..."

# --------------------------------------------------
# Mutual exclusion via shlock (stale-PID safe)
# --------------------------------------------------
mkdir -p "$(dirname "$LOCK")"
if ! /usr/bin/shlock -f "$LOCK" -p $$ >/dev/null 2>&1; then
  log "Another brew job is running (lock: $LOCK). Skipping."
  exit 0
fi
trap 'rm -f "$LOCK"' EXIT

# --------------------------------------------------
# Update brew metadata
# --------------------------------------------------
run_cmd brew update || true

# --------------------------------------------------
# Upgrade only leaf formulae
# --------------------------------------------------
# Only pass leaves that are actually outdated; brew warns "already installed"
# for every up-to-date name. Match on the last path component because tapped
# formulae may be listed with or without their tap prefix.
OUTDATED_LEAVES="$(awk -F/ 'NR==FNR { outdated[$NF] = 1; next } ($NF in outdated)' \
  <(brew outdated --formula --quiet || true) <(brew leaves || true))"

if [[ -n "$OUTDATED_LEAVES" ]]; then
  # shellcheck disable=SC2086
  run_cmd brew upgrade --formula $OUTDATED_LEAVES || true
else
  log "No outdated leaf formulae."
fi

# --------------------------------------------------
# Reinstall outdated casks safely
# --------------------------------------------------
OUTDATED_CASKS="$(brew outdated --cask --greedy --quiet || true)"

if [[ -n "$OUTDATED_CASKS" ]]; then
  log "Reinstalling outdated casks..."

  # Single brew process: brew resets sudo's credential cache once per process,
  # so batching means one password prompt instead of one per cask.
  # shellcheck disable=SC2086
  if ! run_cmd brew reinstall --cask $OUTDATED_CASKS; then
    log "Batch reinstall failed; retrying still-outdated casks one at a time..."
    REMAINING_CASKS="$(brew outdated --cask --greedy --quiet || true)"

    # Read the list on fd 3: cask installers (gcloud-cli, codex, ...) drain stdin,
    # which would swallow the remaining casks and silently end the loop.
    while IFS= read -r cask <&3; do
      [[ -z "$cask" ]] && continue

      if ! run_cmd brew reinstall --cask "$cask"; then
        log "WARN: failed to reinstall cask → $cask"
      fi
    done 3<<< "$REMAINING_CASKS"
  fi
else
  log "No outdated casks."
fi

# --------------------------------------------------
# Cleanup
# --------------------------------------------------
run_cmd brew autoremove || true
run_cmd brew cleanup || true

log "Brew maintenance complete."
