"""Run App Store Reviews Monitor and print the reviews it returns.

pip install apify-client
APIFY_TOKEN=... python python_example.py
"""
import os

from apify_client import ApifyClient

client = ApifyClient(os.environ["APIFY_TOKEN"])

run_input = {
    "appIds": [
        "https://apps.apple.com/us/app/instagram/id389801252",
        "284882215",  # a bare App Store id works too
    ],
    "countries": ["us", "gb"],
    "maxReviewsPerApp": 10,
    "minRating": 1,
    "maxRating": 2,  # only 1-2 star reviews
    # True: return only reviews not returned by earlier runs. Direct API runs share one memory.
    "onlyNew": False,
}

# Starts the run and waits for it to finish.
run = client.actor("duongtuanvu1111/app-store-reviews-monitor").call(run_input=run_input)

for review in client.dataset(run["defaultDatasetId"]).iterate_items():
    if review["status"] != "ok":
        print(f"ERROR {review['appId']} [{review['country']}]: {review['error']}")
        continue
    print(f"{review['appName']} [{review['country']}] {review['rating']}* v{review['version']} {review['date']}")
    print(f"    {review['title']}: {review['text']}")
