# PesaPap Growth Analytics

## Project Summary
This project analyzes PesaPap user registrations, transactions, customer behaviour, and an onboarding experiment to identify opportunities for business growth.

## Database Tables

| Table | Primary Key | Foreign Key | Description |
|---|---|---|---|
| users | user_id | None | User registration details |
| transactions | txn_id | user_id references users.user_id | Transaction records |
| experiment | user_id | user_id references users.user_id | Signup experiment groups and conversion outcomes |

## How to Run
1. Install the libraries in requirements.txt.
2. Run generate_data.py to generate the CSV datasets.
3. Open pesapap_analysis.ipynb in Google Colab.
4. Run all notebook cells from top to bottom.
5. Review the SQL queries and growth memo.

## Headline Recommendation
The simplified signup screen (Group B) achieved a 13.81% conversion rate compared with 10.46% for Group A. PesaPap should consider rolling out the simplified signup screen while monitoring its performance.
