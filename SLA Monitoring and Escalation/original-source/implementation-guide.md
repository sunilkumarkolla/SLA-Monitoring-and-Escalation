# Implementation guide: SLA Monitoring and Escalation

Do the [common setup](../../docs/common-setup.md) first.

## Steps
1. Service Level Management > SLA > SLA Definitions: create `P1 Resolution` (4 hours) and `P2 Resolution` (8 hours) on Incident
2. Set pause condition State is On Hold
3. Create table `u_sla_escalation_log`
4. Register event `incident.sla.warning` (System Policy > Events > Registry)
5. Create the Scheduled Script Execution and a Notification fired by that event, recipients = Event parm 1

## Components: where to create them
| File | Where and when it runs |
|---|---|
| [sla_escalation_job.js](src/scripts/sla_escalation_job.js) | Scheduled Script Execution (sysauto_script) ; Run: Periodically, every 15 minutes |

## Flow Designer
The native default SLA flow can also send warnings at 50 and 75 percent. Compare it with this job and do not enable both notifications.

## Security
u_sla_escalation_log: read for `itil`; no manual create or write except `admin`.

## Error handling
Read messages shown on the form, then System Logs > System Log > All. Use Script Debugger for server scripts and the browser console for client scripts.
