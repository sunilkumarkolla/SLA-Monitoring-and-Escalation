# Requirements: SLA Monitoring and Escalation

## Business use case
Managers need warning before resolution targets are missed.

## Functional requirements
1. Define resolution SLAs for P1 and P2
2. Pause the SLA while the incident is On Hold
3. Escalate once per task SLA at 75 percent
4. Mail the assignment group manager

## Advanced extension
Start only after all MVP tests pass. Add one improvement that addresses a limitation below.

## Limitations
- business_percentage is recalculated periodically, so values can lag
- Shorten durations only for testing
