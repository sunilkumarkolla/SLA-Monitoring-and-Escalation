# Interview questions and answers

These answers come from the source project materials. Practise explaining them in your own words, using what you observed in your instance.

**SLA, OLA and underpinning contract?**  
Customer promise, internal team promise, supplier agreement.

**Where are running SLAs stored?**  
task_sla.

**Why log escalations?**  
To make the job idempotent.

**Why an event instead of direct email?**  
Decouples logic from notification content and recipients.

**What are schedules used for?**  
To count only business hours.

## Demonstration outline from the source README
1. State the business problem.
2. Show the data model.
3. Run one positive test: Create P1 incident.
4. Run one negative test: Run the job again.
5. Explain one script and one limitation.
