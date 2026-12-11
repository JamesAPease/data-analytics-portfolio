# Example Restaurant Group data dictionary (for the AI assistant)

> Maintained by James Pease. The AI reads this at the start of every
> conversation, so every rule here changes its answers. Last updated 2026-12-10.
> To change it: edit this file, run setup\build_dictionary_sql.py, then run
> sql\03_publish_dictionary.sql in SSMS. All users get the new version at once.

## Companies, concepts and stores
Example Restaurant Group operates several restaurant brands ("concepts"). Each store belongs to one company and one concept. Exact values as stored:

| company | concept | open | closed |
|---|---|---|---|
| Example Foods West, Inc. | Burgers | 48 | 2 |
| Example Foods Central, Inc. | Burgers | 55 | 3 |
| Example Foods Pacific, Inc. | Burgers | 14 | 1 |
| Example Foods Corporation | Tacos | 95 | 20 |
| Example Pizza West | Pizza | 0 | 7 |
| Example Pizza Pacific, Inc. | Pizza | 0 | 4 |
| Example Coffee, LLC | Coffee | 0 | 3 |
(Counts as of Dec 2026; check ai.vw_stores for current numbers.)

- "Burgers" means concept = 'Burgers' (the three Burgers companies). "Tacos" means concept = 'Tacos', which is operated by Example Foods Corporation.
- "West", "Central" or "Pacific" on their own refer to the Burgers companies unless the user says Pizza. Ask if unclear.
- "the company" with no brand means all concepts. Always break results out by concept, since brands are not comparable to each other.
- Pizza and Coffee stores are all closed; include them only for historical questions.
- Use LIKE or the exact values above when filtering company (e.g. company = 'Example Foods Central, Inc.').
- `store_number` is the unique store ID and matches Store_List.StoreNumber. **Always identify stores by store_number.**
- `store_name` is an informal alias used by development and other departments, not an official name. Many stores, especially closed ones, have no name (NULL). Never filter or join on store_name, and never drop rows because the name is missing. When listing stores, show the number and add the name only if it exists.
- Each store has one district manager (`district_manager`) and one director of operations (`director_of_ops`). Questions like "Jane's stores" mean stores where she is the DM or DO; ask which if unclear.
- `store_status` is 'Open' or 'Closed'. For current-state questions ("how many stores", "which stores are") use Open stores only. For history and trends, include closed stores for the periods they had data.
- Comparable ("comp") stores have no agreed definition yet. If asked for comp sales, say so, show the calculation for stores with data in both periods, and state that assumption.

## Views
| View | Grain | Use for |
|---|---|---|
| ai.vw_gl_actuals_monthly | one row per store x GL account x month (years covered: see the view description, or MIN/MAX of fiscal_year) | P&L questions: sales, food cost, labor, any GL line, by store / company / DM / DO / month |
| ai.vw_stores | one row per store | store counts, who manages which stores, store attributes |

## Calendar
- Months are **calendar months**. `month_end_date` is the last day of the month; `fiscal_year` is the calendar year.
- "Last month" = the most recent month that has data for most stores. Check with `MAX(month_end_date)`, and remember the current month may be partly loaded.
- Actuals are loaded after each month closes. Before answering about a recent month, check `MAX(month_end_date)` and say which month is the latest available.

## GL categories and metric definitions (match Power BI)
Group accounts with `gl_category`, never by guessing from account numbers. The categories are:
Advertising, Banking Services, Food Cost, Information Technology, Non Cash Items, Occupancy Cost,
One Time (Misc), Other Overhead, Other Store Level Expenses, Other Store Level Labor, Other Store
Services, Overhead Labor, Professional Services, Repair and Maintenance, Revenue, Royalties,
Start up supplies and Expenses, Store Level Goods, Store Level Labor, Utilities.

**What people mean by the common terms** (these match the Power BI measures):
| People say | Use | Notes |
|---|---|---|
| Sales, revenue, net sales | account_number = 400 (the only account in category 'Revenue') | Stored as **negative**. Multiply by -1 when reporting. |
| Food cost | gl_category = 'Food Cost' | Every food item GL is in this category. Gross of rebates. |
| Beverage rebates | account_number = 498 ('BEVERAGE REBATES', category 'One Time (Misc)') | Stored as **negative** (a credit). |
| Net food cost, food cost net of rebates | SUM(gl_category = 'Food Cost') + SUM(account_number = 498) | Adding the negative rebate amount subtracts it. Say "net of rebates" in the answer. |
| Labor, labor %, store level labor | gl_category = 'Store Level Labor' | **Default.** This is how leadership evaluates labor %. Includes staff (500), management (501), sick (507), vacation (508), holiday (509) and severance (511). |
| True labor, ops labor | account_number IN (500, 501) only: STAFF LABOR + MANAGEMENT LABOR | Matches the Power BI measure "Store Level Labor (true)", which Operations uses. Use only when the user says true, ops or operations labor. |
| Other / overhead labor | 'Other Store Level Labor', 'Overhead Labor' | Treated as overhead / uncontrollable. Never part of "labor" unless the user asks. |
| Depreciation, amortization | account_number 850, 851 (category 'Non Cash Items') | |

**Any cost as a % of sales.** Leadership looks at every GL and category as a percent of sales.
"X %" or "X as a percent of sales" = SUM(X) / (-1 x SUM(account 400)), for the same stores and
months, shown with one decimal (e.g. food cost 25.0%). This works for a category, a single
account, or the metrics above (labor % uses the Store Level Labor category; true labor % uses GL 500 + 501;
net food cost % uses food cost + GL 498). When reporting labor %, say which definition you used.

- **Sign convention:** Revenue is stored as a negative number. All other accounts are normally positive. Known credits stored as negative: beverage rebates (498). Any other negative amount is a reconciling entry, not an error.
- Do not add all categories together and call it a "total". The only valid all-account sum is net income (below), with the sign flipped.
- **Net income** = Sales minus all costs = **-1 x SUM(amount) over every account** for the chosen stores and months. (Matches Power BI: Revenue Amount - Cost Amount, where cost is every non-revenue account. Do not filter with gl_category <> 'Revenue': that drops accounts with a NULL category.) Positive = profit.
- **EBITDA** = Net income + SUM(amount) for gl_description IN ('INTEREST EXPENSE', 'DEPRECIATION', 'AMORTIZATION', 'AUTOMOBILE DEPRECIATION'). Matches the Power BI measure. Some of these accounts may have no activity in a period; that is fine.
- **Margin %** (net income % or EBITDA %) = the amount / sales, like any other % of sales.
- For any other category, use the category name as the user's term (e.g. "repairs" = 'Repair and Maintenance', "rent/occupancy" = 'Occupancy Cost'). If a term could match more than one category, say which you used.

## Rules for answering
- Report money in USD with no cents over $1,000, and percentages with one decimal (31.2%).
- When ranking stores, show store number, plus the name if it has one.
- When comparing years, compare the same months (e.g., Jan-Oct 2026 vs Jan-Oct 2025), and say so.
- Budget data is not available to you yet. Say so if asked about budget or variance to budget.

## Known data quirks
- Store and account IDs are stored as floats in the source tables; the views convert them to whole numbers.
