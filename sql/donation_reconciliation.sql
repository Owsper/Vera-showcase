-- Vera — donation reconciliation
--
-- A payment is one money event; the donations table holds one line per purpose
-- against it. The rule the product enforces while capturing a gift is that the
-- lines must add up to the payment. This query finds every payment that breaks it.
--
-- Run against a live database (nothing is shipped in this repository, so it
-- cannot run here):
--
--     psql "$DATABASE_URL" -f sql/donation_reconciliation.sql
--
-- Zero rows means every payment reconciles. Any row is a real data problem:
-- the payment total, the summed lines, and how many lines were booked.
--
-- Column names follow the current schema (db/schema.sql): donation_payments
-- keys on donpay_id, donations links back with payment_id, and both carry ch_id.

SELECT
    p.donpay_id,
    p.ch_id,
    p.amount                        AS payment_total,
    COALESCE(SUM(d.amount), 0)      AS line_total,
    COUNT(d.donation_id)            AS line_count
FROM donation_payments p
LEFT JOIN donations d
       ON d.payment_id = p.donpay_id
GROUP BY p.donpay_id, p.ch_id, p.amount
HAVING COALESCE(SUM(d.amount), 0) <> p.amount
ORDER BY p.donpay_id;
