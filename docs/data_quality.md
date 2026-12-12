# Data quality notes

## Item revenue vs payments

`tests/assert_item_revenue_reconciles_with_payments.sql` compares, per order, item revenue
(sum of price + freight) with the sum of payments. Totals over all 99,441 orders:

| | BRL |
|---|---:|
| Item revenue | 15,843,553.24 |
| Payments | 16,008,872.12 |
| Difference | 165,318.88 |

Breakdown of the difference, per order:

| Group | Orders | Difference (BRL) | Treated as |
|---|---:|---:|---|
| Match within 0.01 | 98,362 | -0.67 | match (cent rounding) |
| Paid, but the order has no items | 775 | 162,591.95 | explained: 603 unavailable, 164 canceled, 8 other statuses; payment taken, nothing shipped |
| Paid more, with more than one instalment | 249 | 3,063.69 | explained: card instalment interest is added to the payment |
| Paid less than item revenue | 39 | -199.08 | unexplained in the source |
| Paid more, no instalments | 15 | 6.45 | unexplained in the source (largest 1.80) |
| No payment recorded | 1 | -143.46 | unexplained in the source |

The test returns the 55 unexplained orders as a **warning**, so they stay visible on every
build. It fails only above 100 orders, which would point to a modelling error (for example a
join that duplicates rows) rather than to the source data.

Consequence for reporting: revenue KPIs use item revenue (price + freight), not payments.
Payments include instalment interest and money for orders that were never shipped.

## Other cleaning decisions

Each staging model starts with a comment explaining its cleaning. The main ones:

- 99,441 Olist customer ids are 96,096 real people (`customer_unique_id`).
- 551 orders had more than one review; the latest review is kept.
- 610 products have no category (`unknown`); 2 categories have no English translation and keep
  their Portuguese name.
- 2,965 orders were never delivered; their `is_on_time` is empty, not false.
