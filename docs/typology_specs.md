# Typology Specifications

> Synthetic/public-only evaluation notes (`HI-Small_Trans.csv` in `aml.duckdb`). Ground-truth `Is Laundering` labels are strictly reserved for post-hoc precision/recall review—never used in alert predicates.

## Schema Notes
- **Entity columns:** `Account` (originator), `Account_1` (beneficiary—DuckDB deduplicated duplicate `Account` headers)
- **Value columns:** `Amount Paid`, `Amount Received`, `Payment Format`, `Receiving Currency`
- **Time column:** `Timestamp` (parse with `strptime(TRIM(CAST(Timestamp AS VARCHAR)), '%Y/%m/%d %H:%M')` before windowing)

---

## 1. Structuring / Smurfing (Placement)
- **Behavior:** Breaking funds into smaller tranches to stay below reporting/review thresholds or avoid single-hit spikes.
- **Draft detection logic:**
  - Rolling 72-hour outbound sum per `Account` exceeding a tuned threshold, **or**
  - At least 3 transfers from the same `Account` to the same `Account_1` (or across multiple beneficiaries) within a short window with low variance / near-threshold sizing.
- **Key SQL dimensions:** `Account`, `Account_1`, `Payment Format`, `Timestamp` (windowed sum, txn count, distinct counterparties).
- **Primary false positives:** Recurring payroll/rent splits, cash-intensive retail deposits, batch vendor settlements.
- **Disposition / escalation cues:** Split across multiple rails/currencies, round-dollar clustering, no prior counterparty history.

## 2. Funnel / Mule Pass-Through (Layering)
- **Behavior:** Rapidly aggregating inbound funds from multiple sources and forwarding most of the balance outbound to obscure origin.
- **Draft detection logic:**
  - `Account_1` receives inbound transfers from at least 3 distinct `Account` senders within 48 hours, **and**
  - Outbound `Amount Paid` from that same account (as `Account`) drains at least 80–85% of inbound `Amount Received` within 24 hours.
- **Key SQL dimensions:** `Account_1` (inbound) joined to `Account` (outbound), velocity lag (`outbound_ts - inbound_ts`), pass-through ratio.
- **Primary false positives:** Payment processors, marketplace payout hubs, escrow/property-management accounts, shared household bill pools.
- **Disposition / escalation cues:** Dormant account suddenly active, mismatched currencies/rails on ingress vs. egress, minimal retained float.
