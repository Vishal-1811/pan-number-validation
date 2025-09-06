# PAN Number Validation (Postgres SQL)

A SQL project demonstrating PAN (Permanent Account Number) validation using PostgreSQL.

## Features
- Cleansing & standardization (remove nulls, trim spaces, uppercase, deduplication)
- Regex validation (`^[A-Z]{5}[0-9]{4}[A-Z]$`)
- Functions:
  - `fn_check_adjacent_repetition(p_str text)` → checks repeated characters
  - `fn_check_sequence(p_str text)` → checks sequences (ABCDE, 1234)
  - `validate_pan(p_pan text)` → single PAN checker
- View `vw_valid_invalid_pans` for bulk classification
- Summary report for valid/invalid/missing PANs
- Interactive validation: `select validate_pan('ABCDE1234F');`

## How to Run
1. Create a Postgres DB (e.g., `pan_demo`).
2. Run:
   ```bash
   psql -U postgres -d pan_demo -f pan_validation.sql
