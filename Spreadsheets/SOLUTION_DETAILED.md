# Detailed Solution: Spreadsheet Analysis

## Problem Overview

We have two worksheets in the same workbook:
- **ticket**: Contains ticket information with `ticket_id`, `created_at`, `closed_at`, `outlet_id`, and `cms_id`
- **feedbacks**: Contains feedback data with `cms_id`, `feedback_at`, `feedback_rating`, and an empty `ticket_created_at` column

**Tasks:**
1. Populate `ticket_created_at` in feedbacks table using `created_at` from ticket table
2. Count outlet-wise tickets that were created AND closed:
   - a. On the same day
   - b. On the same hour of the same day

---

## Solution 1: Populate `ticket_created_at` Column

### Problem Analysis
- The `feedbacks` table has a `cms_id` column that links to the `ticket` table
- We need to find the matching `cms_id` in the `ticket` table and retrieve its corresponding `created_at` value
- This is a classic **lookup problem** requiring a relationship between two tables

### Approach
We'll use a **lookup function** to match `cms_id` values and retrieve the `created_at` timestamp.

### Solution Methods

#### Method 1: INDEX + MATCH (Recommended - More Flexible)

**Formula:**
```excel
=INDEX(ticket!$B$2:$B$1000, MATCH(A2, ticket!$E$2:$E$1000, 0))
```

**Explanation:**
- `MATCH(A2, ticket!$E$2:$E$1000, 0)`:
  - Searches for the value in cell A2 (`cms_id` from feedbacks sheet)
  - Looks in `ticket` sheet, column E (the `cms_id` column)
  - `0` means exact match
  - Returns the **row position** where the match is found (relative to the range start)

- `INDEX(ticket!$B$2:$B$1000, ...)`:
  - Takes the row position from MATCH
  - Returns the value from column B (`created_at`) at that row position
  - `$B$2:$B$1000` is the range containing `created_at` values

**Why this method?**
- More flexible than VLOOKUP (doesn't require lookup column to be first)
- Handles missing values gracefully (returns `#N/A` if no match)
- Works regardless of column order

**Implementation:**
1. In `feedbacks` sheet, click cell D2 (first row of `ticket_created_at`)
2. Enter the formula above
3. Adjust `$B$1000` and `$E$1000` to match your actual data range
4. Press Enter
5. Copy the formula down to all rows (drag fill handle or double-click)

#### Method 2: VLOOKUP (Alternative)

**Formula:**
```excel
=VLOOKUP(A2, ticket!$E$2:$B$1000, 2, FALSE)
```

**Explanation:**
- `A2`: The `cms_id` value to search for
- `ticket!$E$2:$B$1000`: The lookup range
  - **Important**: `cms_id` (column E) must be the **first column** in this range
  - `created_at` (column B) must be the **second column`
- `2`: Column index number (2nd column in the range = `created_at`)
- `FALSE`: Exact match required

**Note:** This formula assumes the lookup range starts with `cms_id` and includes `created_at` as the second column. Adjust the range accordingly.

### Handling Errors

If a `cms_id` doesn't exist in the ticket table, both formulas will return `#N/A`. To handle this gracefully:

```excel
=IFERROR(INDEX(ticket!$B$2:$B$1000, MATCH(A2, ticket!$E$2:$E$1000, 0)), "Not Found")
```

This will display "Not Found" instead of `#N/A` for missing matches.

---

## Solution 2: Outlet-wise Count Analysis

### Problem Analysis
- We need to count tickets **per outlet** (`outlet_id`)
- Filter criteria: Tickets where `created_at` and `closed_at` match certain conditions
- Two scenarios:
  - **Same day**: Date portion matches (ignore time)
  - **Same hour**: Both date AND hour match

### Approach
1. **Create helper columns** in the `ticket` sheet to identify tickets meeting the criteria
2. **Use COUNTIFS** to count tickets per outlet that meet the criteria
3. Alternatively, use **Pivot Tables** for visual analysis

---

## Solution 2a: Same Day Count

### Step 1: Create Helper Column

**In `ticket` sheet, add column F:**

**F1 (Header):** `same_day`

**F2 (Formula):**
```excel
=INT(B2)=INT(C2)
```

**Explanation:**
- `INT(B2)`: Converts `created_at` timestamp to integer (removes time, keeps only date)
  - Example: `2021-08-19 16:45:43` becomes `44439` (Excel date serial number for 2021-08-19)
- `INT(C2)`: Converts `closed_at` timestamp to integer (date only)
- `=`: Compares the two dates
- Returns `TRUE` if dates match, `FALSE` otherwise

**Why INT()?**
- Excel stores dates as serial numbers (days since Jan 1, 1900)
- Time is stored as decimal portion (0.0 to 0.999...)
- `INT()` removes the decimal (time), leaving only the date portion

### Step 2: Count Per Outlet

**Option A: COUNTIFS Formula (Recommended)**

Create a new sheet called `Summary`:

**A1:** `outlet_id`
**B1:** `Same Day Count`

**A2, A3, A4...:** List unique outlet IDs (e.g., `wrqy-juv-978`, `8woh-k3u-23b`)

**B2 (Formula):**
```excel
=COUNTIFS(ticket!$D$2:$D$1000, A2, ticket!$F$2:$F$1000, TRUE)
```

**Explanation:**
- `COUNTIFS`: Counts rows that meet **multiple criteria**
- `ticket!$D$2:$D$1000`: Range to check for `outlet_id` (column D)
- `A2`: The outlet ID we're counting for
- `ticket!$F$2:$F$1000`: Range to check for `same_day` (column F)
- `TRUE`: Only count where `same_day` is TRUE

**Copy this formula down** for all outlet IDs.

**Option B: Pivot Table**

1. Select all data in `ticket` sheet (including headers)
2. Go to **Data → Pivot table**
3. Configure:
   - **Rows**: Drag `outlet_id`
   - **Values**: Drag `ticket_id` → Set to "Count"
   - **Filters**: Drag `same_day` → Set filter to show only `TRUE`
4. The pivot table will show counts per outlet for same-day tickets

---

## Solution 2b: Same Hour Count

### Step 1: Create Helper Column

**In `ticket` sheet, add column G:**

**G1 (Header):** `same_hour`

**G2 (Formula):**
```excel
=AND(INT(B2)=INT(C2), HOUR(B2)=HOUR(C2))
```

**Explanation:**
- `INT(B2)=INT(C2)`: Checks if dates match (same day check)
- `HOUR(B2)`: Extracts hour from `created_at` timestamp
  - Example: `2021-08-19 16:45:43` → hour = `16`
- `HOUR(C2)`: Extracts hour from `closed_at` timestamp
- `HOUR(B2)=HOUR(C2)`: Checks if hours match
- `AND(...)`: Both conditions must be TRUE
  - Date must match AND hour must match

**Returns:**
- `TRUE`: Ticket created and closed on same day AND same hour
- `FALSE`: Otherwise

### Step 2: Count Per Outlet

**In `Summary` sheet:**

**C1:** `Same Hour Count`

**C2 (Formula):**
```excel
=COUNTIFS(ticket!$D$2:$D$1000, A2, ticket!$G$2:$G$1000, TRUE)
```

**Explanation:**
- Same structure as same-day count
- Checks `same_hour` column (G) instead of `same_day` column (F)

**Copy down** for all outlets.

**Alternative Pivot Table:**
- Same as Option B above, but filter by `same_hour` = TRUE instead

---

## Complete Formula Reference

### Helper Columns (in `ticket` sheet)

| Column | Header | Formula | Purpose |
|--------|--------|---------|---------|
| F | `same_day` | `=INT(B2)=INT(C2)` | Check if created and closed on same date |
| G | `same_hour` | `=AND(INT(B2)=INT(C2), HOUR(B2)=HOUR(C2))` | Check if same day AND same hour |

### Lookup Formula (in `feedbacks` sheet)

| Column | Formula | Purpose |
|--------|---------|---------|
| D | `=INDEX(ticket!$B$2:$B$1000, MATCH(A2, ticket!$E$2:$E$1000, 0))` | Get `created_at` from ticket table |

### Summary Formulas (in `Summary` sheet)

| Column | Formula | Purpose |
|--------|---------|---------|
| B | `=COUNTIFS(ticket!$D$2:$D$1000, A2, ticket!$F$2:$F$1000, TRUE)` | Count same-day tickets per outlet |
| C | `=COUNTIFS(ticket!$D$2:$D$1000, A2, ticket!$G$2:$G$1000, TRUE)` | Count same-hour tickets per outlet |

---

## Important Notes

### Range Adjustments
- Replace `$B$1000`, `$D$1000`, `$E$1000`, `$F$1000`, `$G$1000` with your actual data range
- Example: If you have 500 rows, use `$B$2:$B$501` instead of `$B$2:$B$1000`
- Use absolute references (`$`) to prevent range shifting when copying formulas

### Date/Time Handling
- Excel stores dates as serial numbers
- `INT()` extracts date portion (removes time)
- `HOUR()` extracts hour (0-23) from timestamp
- Ensure your `created_at` and `closed_at` columns are formatted as Date/Time

### Data Validation
- Ensure `cms_id` values match exactly between sheets (no extra spaces)
- Verify `outlet_id` values are consistent
- Check for missing or null values that might affect counts

---

## Example Walkthrough

### Sample Data:
**ticket sheet:**
- Row 2: `created_at` = `2021-08-21 11:09:22`, `closed_at` = `2021-08-21 17:13:45`, `outlet_id` = `8woh-k3u-23b`
- Row 3: `created_at` = `2021-08-20 09:15:30`, `closed_at` = `2021-08-20 09:45:30`, `outlet_id` = `wrqy-juv-978`

### Calculations:
- **Row 2**: `same_day` = TRUE (both Aug 21), `same_hour` = FALSE (11 ≠ 17)
- **Row 3**: `same_day` = TRUE (both Aug 20), `same_hour` = TRUE (both hour 9)

### Results:
- Outlet `8woh-k3u-23b`: Same day = 1, Same hour = 0
- Outlet `wrqy-juv-978`: Same day = 1, Same hour = 1

---

## Summary

1. **Populate `ticket_created_at`**: Use INDEX+MATCH or VLOOKUP to lookup `created_at` by `cms_id`
2. **Same day count**: Use `INT()` to compare dates, then COUNTIFS per outlet
3. **Same hour count**: Use `AND(INT(), HOUR())` to check date and hour, then COUNTIFS per outlet

All formulas are dynamic and will automatically update if data changes, making this solution scalable and maintainable.

