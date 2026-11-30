{% docs gross_revenue %}
**Gross revenue (EUR)** — total amount paid by the customer for an order, VAT included, shipping included, before refunds.
Owner: Head of Sales · Steward: Karim Benali · Status: approved (2026-11-10)
{% enddocs %}

{# TODO (Exercise 3): add the terms net_revenue, active_customer, churned_customer, order, customer #}

{% docs net_revenue %}
**Net revenue (EUR)** — what ShopFast actually keeps from an order: amount paid minus refunds, excluding VAT, shipping fees included.
Formula: `(gross_revenue_eur - refunded_eur) / 1.20`, rounded to 2 decimals.
Example: order 700002, 217.38 EUR paid, no refund → 181.15 EUR.
Owner: Head of Finance · Steward: Finance data steward · Status: approved (2026-11-25)
{% enddocs %}

{% docs active_customer %}
**Active customer** — a customer account with at least one non-cancelled order in the last 12 months.
Rule: `status <> 'cancelled' and order_date >= current_date - interval 12 months`.
Example: last order delivered on 2026-03-15 → active on 2026-11-25. Sales' 6-month view = separate term "recently active customer".
Owner: Head of Finance · Steward: Analytics Engineer · Status: approved (2026-11-25)
{% enddocs %}

{% docs churned_customer %}
**Churned customer** — a customer account that has already placed a non-cancelled order but none in the last 12 months.
Rule: at least one non-cancelled order AND no non-cancelled order in the last 12 months. An account that never ordered is a prospect, not churned.
Example: last non-cancelled order on 2025-06-10 → churned on 2026-11-25.
Owner: Head of Sales · Steward: Analytics Engineer · Status: approved (2026-11-25)
{% enddocs %}

{% docs customer %}
**Customer** — a registered ShopFast account (web shop or app), identified by `customer_id`.
Rule: 1 customer = 1 distinct `customer_id`. A person with 2 accounts counts as 2 customers (known duplicates).
Example: 1,233 customer accounts in dim_customers.
Owner: Head of Sales · Steward: Analytics Engineer · Status: approved (2026-11-25)
{% enddocs %}

{% docs order %}
**Order** — a purchase placed by a customer on the web shop, the mobile app or a marketplace, identified by `order_id`.
Rule: 1 order = 1 distinct `order_id`, whatever its status; one order can have several order lines.
Example: order 700002, customer 10845, mobile app, 2026-10-08, delivered, 217.38 EUR.
Owner: Head of Sales · Steward: Analytics Engineer · Status: approved (2026-11-25)
{% enddocs %}
