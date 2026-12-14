# Live query checks

The expected values below came from executing the five reference SELECTs in [the SQL prompt](../prompts/sql.txt) directly on PostgreSQL 16.2 after rebuilding the normalized tables locally from the full 2017 NJ CSV. The local test used single-user PostgreSQL with server-side COPY instead of the psql client’s local file import. These are comparison values, not evidence of live LLM or SSH success.

| Ask in live mode | Expected result |
| --- | --- |
| How many applications are there? | 349,563 |
| How many mortgages have a loan value greater than the applicant income? | 260,878 |
| What is the average applicant income for owner-occupied applications? | 159.57878 thousand dollars, about $159,579 |
| What is the most common loan denial reason? | Debt-to-income ratio, 11,821 recorded mentions |
| How many applications are there per loan type? | Conventional 250,133, FHA-insured 81,517, VA-guaranteed 15,845, FSA/RHS-guaranteed 2,068 |

## Recording plan

1. Sign in before recording. Keep credentials and private account details off screen.
2. In Live database, ask the application count. Turn on Debug view and show the question, generated SQL, raw results and answer.
3. Ask for the counts per loan type and click the count column to sort. The four counts add up to 349,563.
4. Ask the denial question. Confirm the label comes from the lookup table and that the count covers all denial positions.
5. Confirm all three answers and tables are visible in the recording. If one fails, debug and record a clean run. Put the accessible link in demo_link.txt and check playback from another account.
