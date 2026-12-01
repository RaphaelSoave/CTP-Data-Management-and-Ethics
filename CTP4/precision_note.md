# Precision note (20 DATE_TIME + 20 PERSON findings checked)

1. DATE_TIME: only 4 out of 20 were real PII (birth dates in agent_notes), the other 16 were order numbers (9) or pieces of phones, IBANs and cards (7), so precision is 20% and in message all 539 hits were noise.
2. PERSON: 18 out of 20 were real names, the 2 errors were a street name (avenue Margaret Roy) and a city (Robertnec), so precision is 90%.
3. After tuning per column (no DATE_TIME in message) the noise is gone, but recall is the real problem: the redacted file still has 48 names, 39 postal addresses and 14 phones (+32 6...) in clear, so it is not safe to share yet.
