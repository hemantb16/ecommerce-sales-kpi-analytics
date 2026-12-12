# Excel KPI pack guide

A monthly KPI sheet built with Power Query and a PivotTable from `data/export/fact_orders.csv`.
Refreshing it after a new export is one click.

## 0. Check that you have Excel with Power Query

Sign in at office.com with your university account. If it offers **Install apps**, your
university licence includes Microsoft 365. In Excel: File → Account should say
"Microsoft 365 Apps", and the Data tab should have **Get Data**. That is Power Query.

Refresh the export first:

```powershell
dbt build
python scripts/export_marts.py
```

## 1. Import with Power Query

1. New workbook → Data → Get Data → From File → **From Text/CSV** →
   `data\export\fact_orders.csv`.
2. In the preview, set File origin to **65001: Unicode (UTF-8)**, then click **Transform Data**
   (not Load).

### Fix the types with the right locale

The CSV uses a dot as decimal separator (`38.71`). A German Excel reads that as text or as
3871. Fix it per column with a locale:

1. Select `items_price`, `items_freight`, `order_revenue`, `payment_value`
   → right-click → Change Type → **Using Locale…** → Decimal Number, English (United States).
2. Same for `order_date`, `delivered_date`, `estimated_delivery_date` → Date, English (United States).
3. `item_count`, `review_score`, `delivery_days` → Whole Number.

### Apply the business rules

1. Filter `order_status`: untick **canceled** and **unavailable**. This is the same rule as in
   the Power BI guide, so both reports show the same revenue.
2. Add Column → Custom Column, one per helper column below. Each turns a condition into
   0/1 so the PivotTable can sum it:

| New column | Formula | Type |
|---|---|---|
| `month` | `Date.StartOfMonth([order_date])` | Date |
| `order_count` | `1` | Whole Number |
| `delivered_flag` | `if [is_on_time] = null then 0 else 1` | Whole Number |
| `on_time_flag` | `if [is_on_time] = true then 1 else 0` | Whole Number |
| `review_flag` | `if [review_score] = null then 0 else 1` | Whole Number |

If `is_on_time` came in as text, change its type to True/False first.

3. Home → Close & Load To… → **Table** on a new sheet called `data`.

## 2. Monthly KPI PivotTable

1. Click inside the `data` table → Insert → PivotTable → New worksheet; name the sheet `KPI_Monthly`.
2. Rows: `month` (right-click → Ungroup if Excel groups it into years and quarters, or keep
   Years + Months if you prefer).
3. Values: Sum of `order_revenue` (rename "Revenue"), Sum of `order_count` (rename "Orders").
4. PivotTable Analyze → Fields, Items & Sets → **Calculated Field**:

| Name | Formula | Meaning |
|---|---|---|
| AOV | `= order_revenue / order_count` | revenue per order |
| On-time rate | `= on_time_flag / delivered_flag` | share of delivered orders that arrived on time |
| Avg review | `= review_score / review_flag` | average score of reviewed orders |

   A calculated field divides the *sums* of the fields for each row of the pivot, which is
   why the 0/1 helper columns are needed: a sum of flags is a count.

5. Add "Revenue" a second time → Value Field Settings → Show Values As →
   **% Difference From** → Base field `month`, Base item **(previous)**. Rename it "MoM growth".
6. Number formats: Revenue and AOV with 2 decimals and thousands separator, rates as %, Avg
   review with 2 decimals.

## 3. Layout

- One header row with the sheet title and the data date range; no colours except one for the
  header and conditional formatting on MoM growth (red below 0).
- Freeze the header (View → Freeze Panes).
- Optional: a line chart of Revenue by month next to the pivot (PivotChart).

## 4. Refresh and Git

- After a new export: Data → **Refresh All** updates the query and the pivot.
- Do not commit the workbook: it contains the data. `*.xlsx` is in `.gitignore`. Put a
  screenshot of the KPI sheet in `docs/screenshots/` instead.
- Check: the Revenue total in the pivot must equal Total Revenue in Power BI with no filters.
