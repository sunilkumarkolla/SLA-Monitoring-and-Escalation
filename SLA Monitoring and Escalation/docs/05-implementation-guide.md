# Step-by-step configuration

Do this in **your** Personal Developer Instance. These steps expand the original implementation guide. They do not prove the application works until you test it.

## Common setup
1. Request a free PDI at https://developer.servicenow.com and sign in as admin.
2. Note your release name. State values and plugin availability can differ by release.
3. These materials use global scope and `u_` names, as the source does.
4. Create update set `STU_03` and make it current before you build.
5. ACL edits need the elevated `security_admin` role.
6. Export your update set often. PDIs hibernate.

## Original implementation guide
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


## Copy-paste script examples
Paste each script into the record type named in its header. After pasting, save the record and run the test cases. If your release rejects a field name or state value, record the difference. Do not invent a passing result.

### `src/scripts/sla_escalation_job.js`

Copy this source into the ServiceNow record named in the file header. Syntax was checked. It has not been run in a ServiceNow instance.

```javascript
/*
 * Scheduled Script Execution (sysauto_script) | Run: Periodically, every 15 minutes
 */
(function() {
    var sla = new GlideRecord('task_sla');
    sla.addActiveQuery();
    sla.addQuery('stage', 'in_progress');
    sla.addQuery('business_percentage', '>=', 75);
    sla.addQuery('task.sys_class_name', 'incident');
    sla.query();
    while (sla.next()) {
        var log = new GlideRecord('u_sla_escalation_log');
        if (log.get('u_task_sla', sla.getUniqueValue())) {
            continue;
        }
        var inc = new GlideRecord('incident');
        if (!inc.get(sla.getValue('task'))) {
            continue;
        }
        var manager = inc.assignment_group.manager.toString();
        if (!manager) {
            gs.warn('SLA escalation: no group manager for ' + inc.getValue('number'));
            continue;
        }
        gs.eventQueue('incident.sla.warning', inc, manager, sla.getValue('business_percentage'));
        log.initialize();
        log.setValue('u_task_sla', sla.getUniqueValue());
        log.setValue('u_percentage', sla.getValue('business_percentage'));
        log.insert();
    }
})();
```


## Sample data
Load sample files only after the referenced groups, users or CIs exist in your instance. The sample files use fictitious values.

## What you must do yourself
- Create the records in the instance
- Confirm each positive and negative test
- Capture screenshots
- Write what failed and what you changed
