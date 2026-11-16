#!/usr/bin/env bash
# Update conference deadlines; commit and push if anything changed.
# Run weekly by the systemd user timer in scripts/systemd/.
set -euo pipefail

# timers/cron have a minimal PATH
export PATH="$HOME/.local/bin:/home/linuxbrew/.linuxbrew/bin:/usr/local/bin:/usr/bin:/bin"

cd "$(dirname "$0")/.."
FILE=conference_deadlines.html

echo "=== $(date -Is)"

if ! ssh-add -l >/dev/null 2>&1; then
    echo "No SSH key in the agent (SSH_AUTH_SOCK=${SSH_AUTH_SOCK:-unset}), can't push."
    exit 1
fi

# Don't mix in uncommitted manual edits.
if ! git diff --quiet HEAD -- "$FILE"; then
    echo "$FILE has uncommitted changes, skipping."
    exit 0
fi

git pull --ff-only --quiet
uv run --quiet scripts/update_deadlines.py

if git diff --quiet -- "$FILE"; then
    echo "No changes."
    exit 0
fi

git add "$FILE"
git commit --quiet -m "Update conference deadlines (automatic)"
git push --quiet
echo "Committed and pushed: $(git log --oneline -1)"
