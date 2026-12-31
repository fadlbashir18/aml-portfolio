-- Week 2: Pair-level near-threshold structuring candidates (USD, 72h span)
-- Note: is_laundering is kept out of WHERE/HAVING and used only for post-hoc review.

SELECT
    originator_account,
    beneficiary_account,
    COUNT(*) AS pair_txns,
    ROUND(SUM(amount_paid), 2) AS total_paid_usd,
    MIN(txn_ts) AS first_txn,
    MAX(txn_ts) AS last_txn,
    DATEDIFF('hour', MIN(txn_ts), MAX(txn_ts)) AS span_hours,
    SUM(is_laundering) AS labeled_laundering_hits
FROM v_transactions
WHERE payment_currency = 'US Dollar'
  AND amount_paid BETWEEN 5000 AND 9999.99
GROUP BY originator_account, beneficiary_account
HAVING COUNT(*) >= 3
   AND DATEDIFF('hour', MIN(txn_ts), MAX(txn_ts)) <= 72
ORDER BY pair_txns DESC, total_paid_usd DESC
LIMIT 15;
