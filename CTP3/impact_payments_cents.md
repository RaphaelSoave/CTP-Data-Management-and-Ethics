# Impact note: payments.amount switches from euros to cents

1. **What breaks:** stg_payments.amount becomes 100x too large → fct_orders.refunded_eur and net_revenue_eur (refunds subtracted 100x, net revenue negative) → dim_customers.lifetime_net_revenue_eur. gross_revenue_eur is NOT affected (it comes from orders).
2. **Who is impacted:** the 3 exposures downstream of source:shopfast_raw.payments — Sales dashboard (CEO, daily), Finance monthly revenue report (monthly closing), churn prediction model (retention campaigns scored on wrong revenue).
3. **Owners to warn:** Paul Girard, Head of Finance (owner of stg_payments + Finance report), Sara Martin, Head of Sales (owner of fct_orders, dim_customers + Sales dashboard), Head of Marketing (churn model), Analytics Engineer (steward, must adapt stg_payments).
4. **Test to add:** no current test checks the amount (only unique/not_null on order_id) → add a range test on stg_payments.amount (e.g. between 0 and 10,000 EUR; today's max is 1,400.79) so that a x100 change fails the build.
5. **Who approves:** Paul Girard (Head of Finance, owner of stg_payments) approves the change and its release date; the staging model divides by 100 in the same release so that amount stays in EUROS, as documented in the catalog.
