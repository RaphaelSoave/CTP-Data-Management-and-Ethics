# When is the export anonymous enough to leave ShopFast?

1. Hashing is not enough: a plain SHA-256 of the email was reversed for 604 rows with only a leaked list of 600 emails, with an HMAC and a secret key it drops to 0, but it is still pseudonymised data so GDPR still applies.
2. With postal code + birth year + tier, 91% of the rows were unique (k=1). Department + decade was still not enough (675 unique), only country + decade + tier and removing the groups under 5 gave k >= 5 for every row, and we lost 143 rows (12.1%).
3. So for us the export can leave ShopFast only if every group has at least 5 people (10 is better), there is no direct identifier or hash in it, and someone checked that it cannot be joined with another file we share.