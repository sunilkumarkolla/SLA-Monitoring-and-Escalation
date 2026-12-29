# Test cases and expected results

Fill **Actual result** and **Pass/Fail** yourself after you run the test in your PDI. Empty cells mean the test has not been run.

| ID | Type | Steps | Expected result | Actual result | Pass/Fail |
|---|---|---|---|---|---|
| TC01 | Positive | Create P1 incident | P1 task_sla attaches |  |  |
| TC02 | Positive | Use a 10-minute test SLA and run job after 8 minutes | One event and one log row |  |  |
| TC03 | Negative | Run the job again | No duplicate event |  |  |
| TC04 | Negative | Put incident On Hold | SLA pauses; percentage stops rising |  |  |

## How to record a result
1. Note the instance release.
2. Perform the steps exactly.
3. Write what the instance actually did.
4. If the result differs from the expected result, keep the failure and fix the configuration. Do not rewrite the expected result to match a failure.
