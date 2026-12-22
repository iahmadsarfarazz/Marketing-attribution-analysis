# Marketing Attribution & Funnel Analysis

**BigQuery · SQL · Looker Studio · Power BI · GA4**

Ad platforms, GA4, Shopify and the CRM rarely agree. This case study reconciles them for a fictional DTC wellness brand (Q3 2026, sample data) and recommends a Q4 budget.

**[Live dashboard](ADD_LOOKER_LINK)** · **[Video walkthrough](ADD_LOOM_LINK)**

## Key findings

| Channel | Ad spend | Shopify-mapped revenue | ROAS | Q4 recommendation |
|---|---|---|---|---|
| Google Ads | $66.1K | $537.7K | 8.13x | Increase 15% |
| Meta Ads | — | $330.6K | 7.44x | Increase 10% |
| TikTok Ads | — | — | — | Hold until tracking is checked |
| Snapchat Ads | — | $64.2K | 7.09x | Test a 15% reduction |

- **TikTok tracking gap:** Shopify shows 3,990 orders from TikTok-mapped landing pages, while GA4 credits TikTok with 676 transactions. The gap held in July, August and September.
- **CRM coverage:** 35.4% of 1,315 leads have no campaign value. Paid leads are complete; Direct and Organic are not.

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
SQL/         queries
Data/        sample CSV files
Dashboard/   Power BI file
NorthPeak_Q3_2026_Executive_Summary.pdf
README.md
```
