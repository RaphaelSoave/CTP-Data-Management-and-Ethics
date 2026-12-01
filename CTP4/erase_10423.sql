BEGIN;

CREATE SCHEMA IF NOT EXISTS governance;
REVOKE ALL ON SCHEMA governance FROM PUBLIC;

CREATE TABLE IF NOT EXISTS governance.erasure_log (
    log_id        serial PRIMARY KEY,
    request_id    text        NOT NULL,
    table_name    text        NOT NULL,
    action        text        NOT NULL CHECK (action IN ('DELETE', 'ANONYMISE', 'KEEP')),
    rows_affected integer     NOT NULL,
    legal_reason  text,
    executed_by   text        NOT NULL DEFAULT current_user,
    executed_at   timestamptz NOT NULL DEFAULT now()
);

CREATE TEMP TABLE erase_ids ON COMMIT DROP AS
SELECT unnest(ARRAY['10423', '11233']) AS customer_id;

CREATE TEMP TABLE erase_orders ON COMMIT DROP AS
SELECT order_id FROM raw.orders WHERE customer_id IN (SELECT customer_id FROM erase_ids);

WITH a AS (
    UPDATE raw.payments SET card_last4 = NULL
    WHERE order_id IN (SELECT order_id FROM erase_orders) AND card_last4 IS NOT NULL
    RETURNING 1)
INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.payments (card_last4)', 'ANONYMISE', count(*), NULL FROM a;

INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.payments', 'KEEP', count(*),
       'Accounting record, French Commercial Code art. L123-22 (10 years), GDPR art. 17.3.b'
FROM raw.payments WHERE order_id IN (SELECT order_id FROM erase_orders);

INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.orders', 'KEEP', count(*),
       'Invoice data, French Commercial Code art. L123-22 (10 years), GDPR art. 17.3.b'
FROM erase_orders;

INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.order_items', 'KEEP', count(*),
       'Invoice lines, French Commercial Code art. L123-22 (10 years), no personal data in the table'
FROM raw.order_items WHERE order_id IN (SELECT order_id FROM erase_orders);

WITH a AS (
    UPDATE raw.support_tickets
    SET customer_id = NULL, message = '[erased, GDPR art. 17]', agent_notes = NULL
    WHERE customer_id IN (SELECT customer_id FROM erase_ids)
    RETURNING 1)
INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.support_tickets', 'ANONYMISE', count(*), NULL FROM a;

WITH d AS (
    DELETE FROM raw.marketing_campaign_export
    WHERE customer_id IN (SELECT customer_id FROM erase_ids)
    RETURNING 1)
INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.marketing_campaign_export', 'DELETE', count(*), NULL FROM d;

WITH d AS (
    DELETE FROM analytics.customers
    WHERE customer_id::text IN (SELECT customer_id FROM erase_ids)
    RETURNING 1)
INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'analytics.customers', 'DELETE', count(*), NULL FROM d;

INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'analytics.orders', 'KEEP', count(*),
       'Copy of invoice data for revenue reporting, customer_id no longer links to a person'
FROM analytics.orders WHERE order_id::text IN (SELECT order_id FROM erase_orders);

WITH d AS (
    DELETE FROM raw.customers
    WHERE customer_id IN (SELECT customer_id FROM erase_ids)
    RETURNING 1)
INSERT INTO governance.erasure_log (request_id, table_name, action, rows_affected, legal_reason)
SELECT 'DSAR-2026-014', 'raw.customers', 'DELETE', count(*), NULL FROM d;

COMMIT;

SELECT table_name, action, rows_affected, legal_reason, executed_by, executed_at
FROM governance.erasure_log WHERE request_id = 'DSAR-2026-014' ORDER BY log_id;
