#!/usr/bin/env bash
# Run App Store Reviews Monitor and print one line per review.
# Usage: APIFY_TOKEN=... ./curl.sh
# Needs: curl. jq is optional (used only to format the output).
set -euo pipefail
: "${APIFY_TOKEN:?Set APIFY_TOKEN (Apify Console > Settings > API & Integrations)}"

ACTOR="duongtuanvu1111~app-store-reviews-monitor"

# Starts a run, waits for it to finish (up to 300 s) and returns the dataset items as JSON.
# onlyNew: true would return only reviews not returned before (direct API runs share one memory).
curl -sS --fail-with-body -X POST \
  "https://api.apify.com/v2/acts/${ACTOR}/run-sync-get-dataset-items" \
  -H "Authorization: Bearer ${APIFY_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
        "appIds": ["https://apps.apple.com/us/app/instagram/id389801252", "284882215"],
        "countries": ["us", "gb"],
        "maxReviewsPerApp": 10,
        "minRating": 1,
        "maxRating": 2,
        "onlyNew": false
      }' \
  | if command -v jq >/dev/null; then
      jq -r '.[] | if .status == "ok"
        then "\(.appName)\t\(.country)\t\(.rating)*\tv\(.version)\t\(.date)\t\(.title)"
        else "ERROR\t\(.appId)\t\(.country)\t\(.error)" end'
    else
      cat
    fi
