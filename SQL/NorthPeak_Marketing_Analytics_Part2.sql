-- NorthPeak Wellness Marketing Analytics Assessment
-- Part 2: Cross-platform reconciliation and recommendations
-- Analysis period: 2026-07-01 through 2026-09-30
-- Project: cool-adviser-516016-m7
-- Dataset: northpeak_wellness
--
-- CHANNEL MAPPING
-- Google Ads   -> GA4 google / cpc       -> Shopify /landing/search
-- Meta Ads     -> GA4 facebook / cpc     -> Shopify /landing/social
-- TikTok Ads   -> GA4 tiktok / cpc       -> Shopify /landing/tiktok
-- Snapchat Ads -> GA4 snapchat / cpc     -> Shopify /landing/snap
-- Organic      -> GA4 google / organic   -> Shopify /landing/organic
-- Direct       -> GA4 (direct) / (none)  -> no corresponding Shopify landing-page bucket
--
-- IMPORTANT INTERPRETATION NOTES
-- 1. Shopify total_price is used as the first-party order-revenue reference.
-- 2. Shopify landing_page is used as a channel proxy, not proof of causal acquisition attribution.
-- 3. GA4 source/medium is used as the website-attribution view.
-- 4. Ad-platform conversion value is each platform's self-reported value.
-- 5. ROAS comparisons are directional because the three systems use different attribution
--    and measurement methods. TikTok has a material GA4-vs-Shopify order discrepancy.
--
-- ============================================================
-- Q1: Cross-platform revenue reconciliation by channel
-- ============================================================

WITH ad_data AS (
  SELECT
    platform AS channel,
    SUM(spend) AS ad_spend,
    SUM(platform_reported_conversion_value) AS platform_revenue
  FROM `cool-adviser-516016-m7.northpeak_wellness.ad_platform_performance`
  GROUP BY channel
),

ga4_data AS (
  SELECT
    CASE
      WHEN session_source = 'google' AND session_medium = 'cpc' THEN 'Google Ads'
      WHEN session_source = 'facebook' AND session_medium = 'cpc' THEN 'Meta Ads'
      WHEN session_source = 'tiktok' AND session_medium = 'cpc' THEN 'TikTok Ads'
      WHEN session_source = 'snapchat' AND session_medium = 'cpc' THEN 'Snapchat Ads'
      WHEN session_source = 'google' AND session_medium = 'organic' THEN 'Organic Search'
      WHEN session_source = '(direct)' AND session_medium = '(none)' THEN 'Direct'
    END AS channel,
    SUM(revenue) AS ga4_revenue,
    SUM(transactions) AS ga4_transactions
  FROM `cool-adviser-516016-m7.northpeak_wellness.website_sessions`
  GROUP BY channel
),

shopify_data AS (
  SELECT
    CASE
      WHEN landing_page = '/landing/search' THEN 'Google Ads'
      WHEN landing_page = '/landing/social' THEN 'Meta Ads'
      WHEN landing_page = '/landing/tiktok' THEN 'TikTok Ads'
      WHEN landing_page = '/landing/snap' THEN 'Snapchat Ads'
      WHEN landing_page = '/landing/organic' THEN 'Organic Search'
    END AS channel,
    SUM(total_price) AS shopify_revenue,
    COUNT(DISTINCT order_id) AS shopify_orders
  FROM `cool-adviser-516016-m7.northpeak_wellness.shopify_orders`
  GROUP BY channel
),

all_channels AS (
  SELECT channel FROM ad_data
  UNION DISTINCT
  SELECT channel FROM ga4_data
  UNION DISTINCT
  SELECT channel FROM shopify_data
)

SELECT
  c.channel,
  ROUND(a.ad_spend, 2) AS ad_spend,
  ROUND(a.platform_revenue, 2) AS platform_reported_revenue,
  ROUND(g.ga4_revenue, 2) AS ga4_revenue,
  ROUND(s.shopify_revenue, 2) AS shopify_revenue,
  g.ga4_transactions,
  s.shopify_orders,
  ROUND(SAFE_DIVIDE(a.platform_revenue, a.ad_spend), 2) AS platform_roas,
  ROUND(SAFE_DIVIDE(g.ga4_revenue, a.ad_spend), 2) AS ga4_roas,
  ROUND(SAFE_DIVIDE(s.shopify_revenue, a.ad_spend), 2) AS shopify_roas
FROM all_channels c
LEFT JOIN ad_data a USING (channel)
LEFT JOIN ga4_data g USING (channel)
LEFT JOIN shopify_data s USING (channel)
ORDER BY ad_spend DESC;


-- ============================================================
-- Q2: TikTok monthly revenue discrepancy analysis
-- ============================================================

WITH ads AS (
  SELECT
    DATE_TRUNC(date, MONTH) AS month,
    SUM(spend) AS spend,
    SUM(platform_reported_conversion_value) AS platform_revenue
  FROM `cool-adviser-516016-m7.northpeak_wellness.ad_platform_performance`
  WHERE platform = 'TikTok Ads'
  GROUP BY month
),

ga4 AS (
  SELECT
    DATE_TRUNC(date, MONTH) AS month,
    SUM(revenue) AS ga4_revenue,
    SUM(transactions) AS ga4_transactions
  FROM `cool-adviser-516016-m7.northpeak_wellness.website_sessions`
  WHERE session_source = 'tiktok'
    AND session_medium = 'cpc'
  GROUP BY month
),

shopify AS (
  SELECT
    DATE_TRUNC(order_date, MONTH) AS month,
    SUM(total_price) AS shopify_revenue,
    COUNT(DISTINCT order_id) AS shopify_orders
  FROM `cool-adviser-516016-m7.northpeak_wellness.shopify_orders`
  WHERE landing_page = '/landing/tiktok'
  GROUP BY month
)

SELECT
  a.month,
  ROUND(a.spend, 2) AS ad_spend,
  ROUND(a.platform_revenue, 2) AS platform_revenue,
  ROUND(g.ga4_revenue, 2) AS ga4_revenue,
  ROUND(s.shopify_revenue, 2) AS shopify_revenue,
  g.ga4_transactions,
  s.shopify_orders,
  ROUND(SAFE_DIVIDE(s.shopify_orders, g.ga4_transactions), 2)
    AS shopify_to_ga4_order_ratio
FROM ads a
LEFT JOIN ga4 g USING (month)
LEFT JOIN shopify s USING (month)
ORDER BY a.month;


-- ============================================================
-- Q3: CRM source/medium quality by lead status
-- ============================================================

SELECT
  source,
  medium,
  lead_status,
  COUNT(*) AS total_leads,
  ROUND(SUM(deal_value), 2) AS total_deal_value
FROM `cool-adviser-516016-m7.northpeak_wellness.crm_leads`
GROUP BY
  source,
  medium,
  lead_status
ORDER BY
  source,
  medium,
  total_leads DESC;


-- ============================================================
-- Q4: Paid platform performance and budget analysis
-- ============================================================

WITH ads AS (
  SELECT
    platform,
    SUM(spend) AS ad_spend,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(platform_reported_conversions) AS platform_conversions,
    SUM(platform_reported_conversion_value) AS platform_revenue
  FROM `cool-adviser-516016-m7.northpeak_wellness.ad_platform_performance`
  GROUP BY platform
),

shopify AS (
  SELECT
    CASE
      WHEN landing_page = '/landing/search' THEN 'Google Ads'
      WHEN landing_page = '/landing/social' THEN 'Meta Ads'
      WHEN landing_page = '/landing/tiktok' THEN 'TikTok Ads'
      WHEN landing_page = '/landing/snap' THEN 'Snapchat Ads'
    END AS platform,
    SUM(total_price) AS shopify_revenue,
    COUNT(DISTINCT order_id) AS shopify_orders
  FROM `cool-adviser-516016-m7.northpeak_wellness.shopify_orders`
  GROUP BY platform
)

SELECT
  a.platform,
  ROUND(a.ad_spend, 2) AS ad_spend,
  a.impressions,
  a.clicks,
  a.platform_conversions,
  ROUND(a.platform_revenue, 2) AS platform_revenue,
  ROUND(s.shopify_revenue, 2) AS shopify_revenue,
  s.shopify_orders,
  ROUND(SAFE_DIVIDE(a.clicks, a.impressions) * 100, 2) AS ctr_pct,
  ROUND(SAFE_DIVIDE(a.ad_spend, a.clicks), 2) AS cpc,
  ROUND(SAFE_DIVIDE(a.ad_spend, a.platform_conversions), 2) AS platform_cpa,
  ROUND(SAFE_DIVIDE(a.platform_revenue, a.ad_spend), 2) AS platform_roas,
  ROUND(SAFE_DIVIDE(s.shopify_revenue, a.ad_spend), 2) AS shopify_roas
FROM ads a
LEFT JOIN shopify s USING (platform)
ORDER BY ad_spend DESC;


-- ============================================================
-- Q5: GA4 channel attribution analysis
-- ============================================================

SELECT
  session_source,
  session_medium,
  SUM(sessions) AS total_sessions,
  SUM(transactions) AS total_transactions,
  ROUND(SUM(revenue), 2) AS total_revenue,
  ROUND(
    SAFE_DIVIDE(SUM(transactions), SUM(sessions)) * 100, 2
  ) AS conversion_rate_pct
FROM `cool-adviser-516016-m7.northpeak_wellness.website_sessions`
GROUP BY session_source, session_medium
ORDER BY total_revenue DESC;
