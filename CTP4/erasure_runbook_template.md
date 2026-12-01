# Erasure runbook: request DSAR-2026-014 (Camille Rousseau)

**Deadline:** one month from receipt (GDPR art. 12.3): received 2026-12-01, answer before 2027-01-01
**Owner of the decision:** Head of Sales (owner of customer data)   **DPO informed on:** 2026-12-01   **Executed by (custodian):** Data engineer (shopfast_admin)

## 1. Identify the person (all accounts!)
| System / table | How we searched | IDs found |
|---|---|---|
| raw.customers | Same email (lower + trim), first name + last name (case insensitive), phone digits only, address "Paul Bert" | 10423 (created 2022-05-17) and 11233 (created 2025-06-20, name written "camille ROUSSEAU"), same email, phone, birth date and address so it is the same person |
| raw.support_tickets | customer_id of both accounts, plus her name, email, phone and address inside message | tickets 30421 and 30422, both on 10423 |
| raw.marketing_campaign_export | customer_id of both accounts and her email | 1 row on 10423 (spring_2026) |

Checked and NOT her: Paulette Rousseau (10388), Margot Rousseau (10538), tickets 30008 and 30268 (other people called Camille). We did not touch them.

## 2. Inventory of her data (use lineage from CTP 3 + your inventory from the CM 2 lab)
| Where | What | Action: DELETE / ANONYMISE / KEEP | Legal reason if kept | Rows |
|---|---|---|---|---|
| raw.customers | Both accounts: name, email, phone, birth date, address, consent, tier | DELETE | | 2 |
| raw.orders | 9 orders (7 on 10423, 2 on 11233) and their 15 lines in raw.order_items. One order (700159) is still "shipped" | KEEP | Invoices, French Commercial Code art. L123-22 (10 years), GDPR art. 17.3.b. Without the customer row the customer_id does not point to her anymore | 9 (+15 items) |
| raw.payments | 9 payments, 5 with card_last4 | KEEP the payment, ANONYMISE card_last4 | Payment is an accounting record (10 years), the card digits are not needed for that | 9 (5 anonymised) |
| raw.support_tickets | 2 tickets with her name, email, phone, address and birth date | ANONYMISE (text erased, customer_id removed, date, channel and subject kept for support stats) | | 2 |
| raw.marketing_campaign_export | Her email, first name and tier in campaign spring_2026 | DELETE | | 1 |
| analytics.* / dbt DuckDB file | analytics.customers (2 rows) and analytics.orders (9 rows) in PostgreSQL. CTP3/shopfast_dbt/shopfast.duckdb: dim_customers (2 rows with email) and fct_orders (9 rows) | analytics.customers DELETE, analytics.orders KEEP. DuckDB: rebuild with dbt build once the source CSV files are cleaned, otherwise her data comes back | Same as raw.orders for the orders | 2 deleted, 9 kept, DuckDB to rebuild |
| CSV files, exports, OpenRefine projects | shopfast-kit/data/customers.csv, orders.csv, support_tickets.csv, marketing_campaign_export.csv (dbt reads them as source), CTP2/customers_clean.csv, CTP4/pii_findings.csv (her email and phone in clear), CTP4/support_tickets_redacted.csv, OpenRefine project of CTP 2 | DELETE her lines (or regenerate the files from the database), to do before the deadline | | to do |
| Backups and logs | Database backups made before 2026-12-01, PostgreSQL and application logs | KEEP until they are overwritten by the normal rotation, never restored for her. If a backup is restored we run erase_10423.sql again | Technically not possible to edit a backup, accepted if it is isolated and deleted by rotation | n/a |

## 3. Execution (SQL file name, date, who)
- File: `erase_10423.sql`, run on 2026-12-01 at 10:51 UTC by the custodian (shopfast_admin)
- Everything is in ONE transaction (BEGIN ... COMMIT), so if one step fails nothing is changed
- Before the real run we did a dry run with ROLLBACK instead of COMMIT to check the row counts
- Every action is written in `governance.erasure_log`: request id, table, action, number of rows, legal reason, who and when. No name, email or customer_id in the log, only the request id DSAR-2026-014
- Log result: 9 lines (raw.customers DELETE 2, analytics.customers DELETE 2, raw.marketing_campaign_export DELETE 1, raw.support_tickets ANONYMISE 2, raw.payments card_last4 ANONYMISE 5, raw.payments KEEP 9, raw.orders KEEP 9, raw.order_items KEEP 15, analytics.orders KEEP 9)

## 4. Verification (queries proving nothing is left, Presidio re-scan)
```sql
SELECT count(*) FROM raw.customers WHERE customer_id IN ('10423', '11233');
SELECT count(*) FROM raw.payments WHERE card_last4 IS NOT NULL
  AND order_id IN (SELECT order_id FROM raw.orders WHERE customer_id IN ('10423', '11233'));
SELECT ticket_id, customer_id, message, agent_notes FROM raw.support_tickets
WHERE ticket_id IN ('30421', '30422');
SELECT count(*) FROM analytics.v_marketing_audience WHERE email = 'camille.rousseau@orange.fr';
SELECT count(*) FROM raw.support_tickets r
WHERE row_to_json(r)::text ~* 'camille\.rousseau|12 48 93 27|paul bert|camille.{0,3}rousseau';
```
- Results: 0 accounts left, 0 card digits left, the 2 tickets have no customer_id and no notes and the message is "[erased, GDPR art. 17]", 0 rows in the marketing audience
- The last search (her email, phone, address or full name anywhere in the row) was run on all 9 tables (raw, analytics and governance.erasure_log): 0 rows everywhere, so the log has no personal data either
- Presidio re-scan of her 2 tickets: 6 PII findings before (PERSON, EMAIL_ADDRESS, PHONE_NUMBER, DATE_TIME), 0 after
- test_access.py still gives ALL TESTS PASS after the erasure

## 5. Answer to the customer (5 lines: what was deleted, what is kept and why, until when)
Dear Ms Rousseau, we found two accounts in your name and we deleted both, with your profile, your messages to customer service and your place in our marketing lists, so you will not receive any promotional email from us anymore.
We must keep the records of your 9 orders and their payments for 10 years because French accounting law requires it (Commercial Code art. L123-22), they are no longer linked to your profile, only our finance team can see them, and we removed your card digits.
They will be deleted at the end of these 10 years.
Copies in our backups are never used and will disappear automatically when the backups are overwritten.
If you have any question you can contact our DPO at privacy@shopfast.example, and you also have the right to complain to the CNIL.
