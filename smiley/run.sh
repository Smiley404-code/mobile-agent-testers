#!/usr/bin/env bash
# Run the agent testers on one of Smiley's APKs.
#
# usage: smiley/run.sh <drive_file_id> <package_id> [persona] [extra workflow flags...]
#   persona: an Android persona id from personas.json (default malik = Pixel 7, Android 14)
#   extra:   any other agent-testers.yml input, e.g. -f brief=briefs/improve.md
#
# The APK must be shared in Google Drive as "anyone with the link": the workflow
# downloads it on a GitHub runner with no Google account.
#
# Then collect the encrypted report:
#   bash scripts/collect.sh <run_id> /workspace/mat-keys/keys/mobile-agent-testers.pem
set -euo pipefail
REPO=Smiley404-code/mobile-agent-testers
ID=${1:?drive file id}
PKG=${2:?android package id, e.g. com.smiley.gallery}
PERSONA=${3:-malik}
shift 3 2>/dev/null || shift $#
MODEL=${MODEL:-gemini:gemini-3.8-flash}

gh workflow run agent-testers.yml -R "$REPO" \
  -f "android_personas=$PERSONA" -f ios_personas=none -f web_personas=none \
  -f app_dir=. -f "app_id=$PKG" \
  -f "android_build=curl -sL -o app.apk \"https://drive.usercontent.google.com/download?id=$ID&export=download&confirm=t\"" \
  -f apk_path=app.apk -f "model=$MODEL" "$@"

sleep 8
RUN=$(gh run list -R "$REPO" -L 1 --json databaseId -q '.[0].databaseId')
echo "run: https://github.com/$REPO/actions/runs/$RUN"
echo "watch: gh run watch $RUN -R $REPO"
echo "collect: bash scripts/collect.sh $RUN /workspace/mat-keys/keys/mobile-agent-testers.pem"
