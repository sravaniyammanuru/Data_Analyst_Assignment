# Data Analyst Assignment

This is my submission for the Data Analyst assignment. It covers three main areas: SQL database queries, spreadsheet analysis, and Python scripting. I've tried to keep everything organized and well-documented so it's easy to follow along.

## What's Inside

The assignment is split into three main parts:

### 📊 SQL Queries (Hotel & Clinic Management)

I've created database schemas and written analytical queries for two different systems:

**Hotel Management System** (`SQL/01_Hotel_Schema_Setup.sql` & `SQL/02_Hotel_Queries.sql`)
- Built the database structure for users, bookings, items, and billing
- Solved 5 analytical queries including finding last booked rooms, calculating billing amounts, and identifying top/least ordered items

**Clinic Management System** (`SQL/03_Clinic_Schema_Setup.sql` & `SQL/04_Clinic_Queries.sql`)
- Set up schemas for clinics, customers, sales, and expenses
- Wrote queries to analyze revenue by channel, find top customers, calculate monthly profit/loss, and identify most/least profitable clinics

I wrote these queries using standard SQL syntax, so they should work with MySQL, PostgreSQL, or SQL Server without much modification. I've also included sample data inserts in the setup files, so you can run the queries immediately and see the results.

### 📈 Spreadsheet Analysis

The `Ticket_Analysis.xlsx` file contains a complete analysis of ticket and feedback data.

**What it does:**
- Links ticket creation dates to feedback records using lookup formulas
- Identifies tickets that were created and closed on the same day (or same hour)
- Provides outlet-wise counts for quick analysis

**Sheets included:**
1. **ticket** - Raw ticket data with helper columns (`same_day`, `same_hour`) that automatically calculate based on created/closed timestamps
2. **feedbacks** - Feedback records with `ticket_created_at` automatically populated from the ticket sheet
3. **Summary** - Outlet-wise breakdown showing how many tickets were resolved same-day vs same-hour

Everything is already set up and working - just open the file and you'll see the calculated results. The formulas use absolute references where needed, so if you add more rows of data, you can easily copy the formulas down and they'll work correctly.

### 🐍 Python Scripts

Two utility scripts for common data processing tasks:

**Time Converter** (`Python/01_Time_Converter.py`)
Converts minutes into a readable format. For example:
- 130 minutes → "2 hrs 10 minutes"
- 60 minutes → "1 hr"
- 45 minutes → "45 minutes"

**Duplicate Remover** (`Python/02_Remove_Duplicates.py`)
Removes duplicate characters from a string while keeping the first occurrence. For example:
- "mississippi" → "misp"
- "hello" → "helo"

Both scripts are straightforward command-line tools. Run them, enter your input when prompted, and you'll get the result right away.

## Getting Started

### SQL Setup

1. Open your preferred SQL client (MySQL Workbench, pgAdmin, etc.)
2. Run the schema setup files first (`01_Hotel_Schema_Setup.sql` and `03_Clinic_Schema_Setup.sql`)
3. Then run the query files (`02_Hotel_Queries.sql` and `04_Clinic_Queries.sql`)

The sample data is included, so you can test the queries immediately.

### Spreadsheet

Just open `Spreadsheets/Ticket_Analysis.xlsx` in Excel or Google Sheets. All formulas are already in place. You can:
- See the lookup formulas in the `feedbacks` sheet
- Check the helper column formulas in the `ticket` sheet
- Review the summary counts in the `Summary` sheet

If you want to understand the logic behind the formulas, check out `Spreadsheets/SOLUTION_DETAILED.md`.

### Python Scripts

Make sure you have Python 3.x installed, then:

```bash
# Time converter
python Python/01_Time_Converter.py

# Remove duplicates
python Python/02_Remove_Duplicates.py
```

Both scripts will prompt you for input and display the result.

## Project Structure

```
Data_Analyst_Assignment/
├── SQL/
│   ├── 01_Hotel_Schema_Setup.sql      # Hotel database structure
│   ├── 02_Hotel_Queries.sql           # 5 hotel analysis queries
│   ├── 03_Clinic_Schema_Setup.sql     # Clinic database structure
│   └── 04_Clinic_Queries.sql          # 5 clinic analysis queries
│
├── Spreadsheets/
│   ├── Ticket_Analysis.xlsx           # Complete analysis workbook
│   └── SOLUTION_DETAILED.md           # Formula explanations
│
└── Python/
    ├── 01_Time_Converter.py           # Minutes to readable format
    └── 02_Remove_Duplicates.py        # Remove duplicate characters
```

## Approach & Design Decisions

**SQL Queries:**
I used window functions (ROW_NUMBER, RANK) for the ranking problems because they're more efficient than subqueries. For the clinic profit/loss analysis, I separated revenue and expenses into CTEs first, then joined them - this makes the logic clearer and easier to debug. I also used COALESCE to handle cases where there might be revenue without expenses (or vice versa) in certain months.

**Spreadsheet Formulas:**
I went with INDEX+MATCH instead of VLOOKUP because it's more flexible - you don't need the lookup column to be the first column in your range. For the date comparisons, I used INT() to strip the time component and compare just the dates. The HOUR() function extracts the hour for the same-hour check. All formulas use absolute references ($) so they copy correctly when you drag them down.

**Python Scripts:**
I kept the code simple and readable. The time converter handles edge cases like zero minutes or exactly one hour. The duplicate remover uses a simple loop with a "seen" tracker - it's not the most efficient approach, but it's clear and works well for the assignment requirements.

## Testing & Verification

I've tested everything to make sure it works:

- ✅ SQL queries execute without syntax errors (tested the logic with sample data)
- ✅ Spreadsheet formulas calculate correctly (verified with the sample data in the file)
- ✅ Python scripts handle various inputs properly (see `OUTPUT_EXAMPLES.md` for actual test results)

If you want to see what the outputs look like, check out `OUTPUT_EXAMPLES.md` - I've included actual test results from running the Python scripts.

## A Few Notes

- The SQL queries use standard SQL. If you're using SQL Server, you might need to change `LIMIT` to `TOP`, but otherwise they should work as-is.
- The Excel file works in both Microsoft Excel and Google Sheets. I tested it in Excel, but the formulas are standard enough that Google Sheets should handle them fine.
- Python scripts need Python 3.x. I tested with Python 3.8+, but they should work with any 3.x version.

## Want More Details?

If you want to understand the logic behind any solution in more detail:
- SQL queries have comments explaining the approach
- Spreadsheet formulas are explained in `Spreadsheets/SOLUTION_DETAILED.md`
- Python code has docstrings and comments where helpful

---

Thanks for reviewing! I hope everything is clear and easy to follow.
