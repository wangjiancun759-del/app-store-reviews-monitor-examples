# app-store-reviews-monitor-examples

Examples for calling the [App Store Reviews Monitor](https://apify.com/duongtuanvu1111/app-store-reviews-monitor) Apify actor (iOS, Only New) from your own code and automation tools.

The actor takes a list of iOS apps and countries and returns one row per review:

- it reads Apple's public customer reviews feed (no browser, no login, no API key, no App Store Connect access),
- many apps x many countries in one run, with App Store ids or App Store URLs,
- every review has the same fields: `appId`, `appName`, `country`, `reviewId`, `rating`, `isLowRating`, `title`, `text`, `author`, `version`, `date`, `voteCount`, `voteSum`, `url`, `status`, `error`, `fetchedAt`,
- `minRating` / `maxRating` keep only the stars you want (for example 1-2 stars for alerts),
- with `onlyNew: true` it returns only reviews that earlier runs did not return, so an hourly or daily schedule becomes a feed of new reviews.

This repo contains only examples. The actor itself runs on Apify.

## Quick start

1. Create a free Apify account and copy your API token from **Console > Settings > API & Integrations**.
2. Export it. Never commit it.

   ```bash
   export APIFY_TOKEN=your_token_here
   ```

3. Run one of the examples:

   ```bash
   ./examples/curl.sh                                   # curl (+ jq if installed)

   pip install apify-client
   python examples/python_example.py                    # Python

   npm install apify-client
   node examples/javascript_example.mjs                 # Node.js 18+
   ```

Example input:

```json
{
    "appIds": ["https://apps.apple.com/us/app/instagram/id389801252", "284882215"],
    "countries": ["us", "gb", "de"],
    "onlyNew": true,
    "maxReviewsPerApp": 20,
    "minRating": 1,
    "maxRating": 2
}
```

All fields are optional. `appIds` defaults to `["284882215"]` (Facebook) and `countries` to `["us"]`. `maxReviewsPerApp` is 1-500, default 50, counted per app and country after the star filter.

## What is in here

| Path | What it does |
|---|---|
| [`examples/curl.sh`](examples/curl.sh) | Runs the actor synchronously and prints one line per review |
| [`examples/python_example.py`](examples/python_example.py) | Same with the `apify-client` Python package |
| [`examples/javascript_example.mjs`](examples/javascript_example.mjs) | Same with the `apify-client` npm package |
| [`n8n/workflow.json`](n8n/workflow.json) | n8n workflow: hourly schedule, run the actor for new 1-2 star reviews, drop error rows, post each review to Slack |
| [`INTEGRATION.md`](INTEGRATION.md) | Step-by-step setup for n8n, Make, Zapier/webhooks, Google Sheets and plain cron |

## Good to know

- `onlyNew` memory is kept in a key-value store named `app-store-reviews-monitor-seen` in your account, per saved Apify task, app and country. Runs started directly through the API without a task (including these examples) share one memory.
- The first `onlyNew` run returns the latest reviews. Later runs return only newer ones.
- Reviews skipped by the star filter or by `maxReviewsPerApp` count as handled and do not come back later. Reviews cut off by your max charge per run stay new and come in the next run.
- Apple's feed shows only the newest 500 reviews per app and country and usually lags the App Store by a day or two. Stars-only ratings without text are not in the feed.
- An app or country that fails becomes one row with `status: "error"`; the rest of the run carries on.
- Price: $1.00 per 1,000 reviews returned (less on Bronze, Silver and Gold), plus a tiny start fee per run. Reviews removed by the star filter are not charged.

## Links

- Actor page: https://apify.com/duongtuanvu1111/app-store-reviews-monitor
- Actor ID for the API: `duongtuanvu1111~app-store-reviews-monitor`
- Apify API docs: https://docs.apify.com/api/v2
- apify-client for Python: https://docs.apify.com/api/client/python
- apify-client for JavaScript: https://docs.apify.com/api/client/js
