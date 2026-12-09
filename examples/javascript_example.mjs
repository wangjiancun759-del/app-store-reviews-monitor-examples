// Run App Store Reviews Monitor and print the reviews it returns.
//
// npm install apify-client
// APIFY_TOKEN=... node javascript_example.mjs
import { ApifyClient } from 'apify-client';

const client = new ApifyClient({ token: process.env.APIFY_TOKEN });

const input = {
    appIds: [
        'https://apps.apple.com/us/app/instagram/id389801252',
        '284882215', // a bare App Store id works too
    ],
    countries: ['us', 'gb'],
    maxReviewsPerApp: 10,
    minRating: 1,
    maxRating: 2, // only 1-2 star reviews
    onlyNew: false, // true: return only reviews not returned by earlier runs (direct API runs share one memory)
};

// Starts the run and waits for it to finish.
const run = await client.actor('duongtuanvu1111/app-store-reviews-monitor').call(input);
const { items } = await client.dataset(run.defaultDatasetId).listItems();

for (const review of items) {
    if (review.status !== 'ok') {
        console.log(`ERROR ${review.appId} [${review.country}]: ${review.error}`);
        continue;
    }
    console.log(`${review.appName} [${review.country}] ${review.rating}* v${review.version} ${review.date}`);
    console.log(`    ${review.title}: ${review.text}`);
}
