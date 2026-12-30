# Exploratory Data Analysis (EDA) Notes

- **Dataset:** IBM HI-Small synthetic AML transactions (`HI-Small_Trans.csv`), loaded into local `aml.duckdb` (`transactions` table).
- **Row count:** 5,078,345
- **Schema quirk:** The destination account column imported as `Account_1` because DuckDB deduplicated duplicate `Account` CSV headers.
- **Date range (`min_ts` to `max_ts`):**  2022-09-01 00:00:00 to 2022-09-18 16:18:00
- **Labeled laundering count & rate:**     Total: 5177  Rate: 10.19% or 0.1019
- **Top payment rails & currencies:** 

┌────────────────┬────────────────────┬───────────┬─────────────────┐
│ Payment Format │ Receiving Currency │ txn_count │   total_paid    │    │
├────────────────┼────────────────────┼───────────┼─────────────────┤
│ Cheque         │ US Dollar          │    708957 │ 269429963512.78 │
│ Credit Card    │ US Dollar          │    506535 │   1659661152.16 │
│ Cheque         │ Euro               │    441177 │ 140245443208.85 │
│ Credit Card    │ Euro               │    315559 │    871308548.47 │
│ ACH            │ US Dollar          │    224590 │ 159326665958.65 │
│ Cash           │ US Dollar          │    187884 │  99038162603.58 │
│ Reinvestment   │ US Dollar          │    186391 │   47279104270.5 │
│ Bitcoin        │ Bitcoin            │    146013 │      3039526.42 │
│ ACH            │ Euro               │    144735 │  85132138094.65 │
│ Reinvestment   │ Euro               │    116658 │  26030615173.91 │
└────────────────┴────────────────────┴───────────┴─────────────────┘


- **Analyst takeaway:** Extreme class imbalance means raw volume rules will generate heavy false positives—threshold tuning and rail segmentation are mandatory before escalating alerts.
