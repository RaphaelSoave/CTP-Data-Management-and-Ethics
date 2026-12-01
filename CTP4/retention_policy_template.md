# ShopFast: Data Retention Policy (draft)

**Version:** 0.1 · **Owner:** Head of Data Governance · **Approved by DPO on:** not yet (draft to review) · **Review:** every 12 months

## 1. Purpose and scope
GDPR art. 5.1.e (storage limitation) says we can keep personal data only as long as we need it for the purpose we collected it for. Today ShopFast keeps everything forever, which means more risk in case of a leak and more work for each erasure request (customer 10423 was in 8 different places).
This policy says how long each category of data is kept, when the countdown starts and what happens at the end. It covers the PostgreSQL database (raw, analytics and governance schemas), the dbt DuckDB file, the CSV exports and files on shared drives or laptops, the emailing tool, logs and backups.

## 2. Retention schedule
| Data category | Example tables | Retention period | Starts from | Legal or business reason | Action at the end (delete / anonymise / archive) |
|---|---|---|---|---|---|
| Customer account | raw.customers | 3 years | Last activity of the customer (last order or last login), or right away if the customer asks to close the account | No contract anymore after that, CNIL recommends 3 years after the last contact for commercial use | Delete the customer row (orders stay, but the customer_id no longer points to a person) |
| Orders & invoices | raw.orders, raw.payments | 10 years (card_last4: 13 months) | End of the financial year of the order (card_last4: date of the payment) | French Commercial Code art. L123-22 for accounting documents. Card digits are only needed for chargebacks (13 months) | Delete after 10 years. card_last4 set to NULL after 13 months |
| Support tickets | raw.support_tickets | 3 years | Date the ticket is closed | Handle follow-up claims and the 2 year legal guarantee, then no more need | Anonymise: message, agent_notes and customer_id erased, date, channel and subject kept for support stats |
| Marketing lists | raw.marketing_campaign_export | Until consent is withdrawn, at most 3 years. Export files: 30 days | Last contact with the customer (export files: end of the campaign) | Consent (art. 6.1.a) and CNIL 3 year rule for prospecting. An export file is only a copy for one campaign | Delete. A customer who withdraws consent is removed before the next campaign |
| Analytics aggregates | marts | Customer level marts (dim_customers, fct_orders): same as their source. Aggregates (groups of 10+): 10 years | Source rows (marts are rebuilt every night). Aggregates: date of the report | Customer level marts are copies so they cannot live longer than the source. Aggregates with groups of 10+ are anonymous | Customer level: rebuilt from the purged source. Aggregates: archive, reviewed every year |
| Logs & backups | Database and application logs, database backups, governance.erasure_log | Logs: 12 months. Backups: 30 days. erasure_log and purge_log: 5 years | Date of the log line or of the backup | Logs help investigate incidents (CNIL: 6 to 12 months). Backups are overwritten by rotation. Erasure and purge logs prove we applied GDPR, 5 years is the limitation period for a claim | Delete by rotation. If a backup is restored, the erasure scripts and the purge job are run again before anyone uses it |

## 3. Legal hold
A legal hold stops the normal deletion of some data when we might need it as evidence, for example:
- a dispute with a customer (chargeback, complaint, court case)
- a tax or accounting audit
- a request from the police, a court or the CNIL

Who decides: the Legal team asks for the hold and the DPO approves it. The data owner is informed. Nobody else can stop a deletion.

How it is recorded: every hold is a row in governance.legal_hold with a hold id, the tables concerned, a description of the rows (for example "orders of dispute D-2026-031"), the reason, who asked, who approved, the start date and a review date. The purge job reads this table first and skips the rows under hold. The DPO reviews every hold every 6 months, and when a hold is lifted the end date is filled and the normal purge applies again at the next run. Data under hold is only visible to Legal and the DPO.

## 4. Roles (RACI)
R = Responsible (does it), A = Accountable (approves, only one), C = Consulted, I = Informed

| Activity | Data owner (Sales, Finance, Customer Service, Marketing) | DPO | Data steward | Data custodian (data platform engineer) | Legal |
|---|---|---|---|---|---|
| Define the retention periods | R | A | C | C | C |
| Approve the policy | C | A/R | I | I | C |
| Run the purge job | I | I | I | R | |
| Check the purge (verification queries, report) | I | A | R | C | |
| Put or lift a legal hold | I | A | I | I | R |

The data owner of each domain is accountable for its own data, so a purge on payments is approved by the CFO and a purge on support tickets by the Head of Customer Service before the job is put in production.

## 5. Evidence
- governance.purge_log: one line per run and per table with the date, the rule applied, the action (delete or anonymise), the number of rows and who ran it. Like the erasure log there is no personal data in it, only counts.
- governance.legal_hold: the list of holds with who asked and who approved.
- A monthly check by the data steward: queries that count rows older than their retention period, the result must be 0 (except rows under legal hold).
- The erasure runbooks and governance.erasure_log for each customer request (like DSAR-2026-014).
- This policy is versioned in Git, every change is reviewed and approved by the DPO.
