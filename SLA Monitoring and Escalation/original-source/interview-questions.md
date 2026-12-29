# Interview questions: SLA Monitoring and Escalation

**1. SLA, OLA and underpinning contract?**
Customer promise, internal team promise, supplier agreement.

**2. Where are running SLAs stored?**
task_sla.

**3. Why log escalations?**
To make the job idempotent.

**4. Why an event instead of direct email?**
Decouples logic from notification content and recipients.

**5. What are schedules used for?**
To count only business hours.
