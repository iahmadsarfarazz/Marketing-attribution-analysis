# Marketing Attribution & Funnel Analysis

**BigQuery · SQL · Power BI · GA4**

Ad platforms, GA4, Shopify and the CRM rarely agree. This case study reconciles them for a fictional DTC wellness brand (Q3 2026, sample data) and recommends a Q4 budget.

**[Video walkthrough](https://www.loom.com/share/ceac8d57aff242d08a73fd338bb9150c)**

![Cross-platform performance](Dashboard/page2.png)

## Key findings

**Total ad spend $159.03K · Shopify-mapped revenue $1.24M · Blended ROAS 7.81x**

| Channel | Ad spend | Shopify-mapped revenue | ROAS | Q4 recommendation |
|---|---|---|---|---|
| Google Ads | $66.1K | $537.7K | 8.13x | Increase 15% |
| Meta Ads | ~$44.4K | $330.6K | 7.44x | Increase 10% |
| TikTok Ads | ~$39.4K | $309.5K | ~7.85x | Hold until tracking is checked |
| Snapchat Ads | ~$9.1K | $64.2K | 7.09x | Test a 15% reduction |

- **TikTok tracking gap:** Shopify shows 3,990 orders from TikTok-mapped landing pages, while GA4 credits TikTok with 676 transactions. The gap held in July, August and September.
- **CRM coverage:** 35.4% of 1,315 leads have no campaign value. Paid leads are complete; Direct and Organic are not.

## GA4 funnel (Nov 2020 to Jan 2021)

Built in BigQuery on the public dataset `bigquery-public-data.ga4_obfuscated_sample_ecommerce`.

Outputs: [Daily channel performance](Result/q1_daily_channel_performance.csv.csv) · [Funnel](Result/q2_funnel.csv.csv) · [Funnel by channel](Result/q3_funnel_by_channel.csv.csv)

![GA4 funnel analysis](Dashboard/page1.png)

- The biggest drop is from product view to add-to-cart: about 61K users view and only 20.47% add to cart.
- Paid Search has the highest drop-off at that step (80.85%), though all channels sit close, between 78.5% and 80.9%.
- Overall view-to-purchase conversion is 4.7%. Referral is strongest at 5.21%.

## Approach

1. **GA4 funnel (public sample dataset):** unnested event data, built sessions, mapped channels and measured drop-off from product view to purchase.
2. **Reconciliation (four sample files):** standardised channel names, then compared ad spend, platform-reported revenue, GA4, Shopify and CRM.
3. **Recommendation:** used Shopify landing pages as the first-party attribution signal.

The GA4 public dataset and the brand's sample files are separate and are not joined.

## Limitations

- ROAS here is revenue divided by ad spend, not profit. Order totals include applicable tax and shipping.
- Landing-page mapping is an attribution rule, not proof that an ad caused the sale.
- Budget changes are directional and should be checked against margin and acquisition cost.

## Next steps

Investigate TikTok tracking, improve campaign tagging, and set up consistent reporting across all four sources.

## Repository structure

```
SQL/         Part 2 reconciliation query
Result/      GA4 funnel outputs
Data/        sample CSV files
Dashboard/   Power BI file and screenshots
NorthPeak_Q3_2026_Executive_Summary.pdf
README.md
```
