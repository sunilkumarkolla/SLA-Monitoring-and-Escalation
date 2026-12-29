<p align="center"><img src="https://pawan9-sudo.github.io/servicenow-student-project-hub/readmes/project-03/images/banner.png" alt="SLA Monitoring and Escalation" width="900"></p>

# SLA Monitoring and Escalation

![ServiceNow](https://img.shields.io/badge/Platform-ServiceNow-0b1f3a) ![ITSM](https://img.shields.io/badge/Category-ITSM-e87722) ![Intermediate](https://img.shields.io/badge/Level-Intermediate-1c3d66)

> **Status:** Starter project. The scripts are syntax-checked examples and have not yet been verified in a ServiceNow instance. Update this line after testing.

## Contents

- [Overview](#overview)
- [Business problem](#business-problem)
- [Features](#features)
- [Technologies](#technologies)
- [Architecture](#architecture)
- [Data model](#data-model)
- [Setup and installation](#setup-and-installation)
- [Implementation](#implementation)
- [Security](#security)
- [Sample data](#sample-data)
- [Testing and results](#testing-and-results)
- [Screenshots](#screenshots)
- [Issues and troubleshooting](#issues-and-troubleshooting)
- [Project tasks](#project-tasks)
- [Deployment](#deployment)
- [Demonstration](#demonstration)
- [Limitations and future work](#limitations-and-future-work)
- [Disclaimer](#disclaimer)

## Overview

An SLA monitoring and escalation solution that warns managers before resolution targets are missed. It defines resolution SLAs for P1 and P2 incidents and pauses them while an incident is On Hold. A scheduled job raises a single escalation event when 75 percent of the SLA time has passed, so the assignment group manager can be notified.

| Item | Details |
|---|---|
| Project | 03: SLA Monitoring and Escalation |
| Category | ITSM |
| Level | Intermediate |
| Platform | ServiceNow Personal Developer Instance (PDI) |
| Author | YOUR NAME |
| ServiceNow release | YOUR RELEASE |
| Repository | `servicenow-project-03-sla-monitoring` |

## Business problem

Managers need warning before resolution targets are missed.

### Objective

Native SLA definition for P1 and P2, plus a scheduled job that raises one escalation event when 75 percent of time has passed.

## Features

1. Define resolution SLAs for P1 and P2
2. Pause the SLA while the incident is On Hold
3. Escalate once per task SLA at 75 percent
4. Mail the assignment group manager

## Technologies

**ServiceNow areas:** Service Level Management, Incident Management

**Skills and tools:** SLA Definitions, task_sla, Scheduled jobs, Events, Notifications, ServiceNow Personal Developer Instance, JavaScript, Mermaid, Git and GitHub

**Capability notes:** A (SLA Definitions, task_sla, SLA engine) + B (escalation job and event).

_A = native platform, B = custom development, C = licensed product, D = external system._

## Architecture

### System architecture

<p align="center"><img src="https://pawan9-sudo.github.io/servicenow-student-project-hub/readmes/project-03/images/system.png" alt="System architecture" width="849"></p>

### Workflow

<p align="center"><img src="https://pawan9-sudo.github.io/servicenow-student-project-hub/readmes/project-03/images/workflow.png" alt="Workflow" width="275"></p>

### Data flow

<p align="center"><img src="https://pawan9-sudo.github.io/servicenow-student-project-hub/readmes/project-03/images/data-flow.png" alt="Data flow" width="861"></p>

## Data model

| Table | Type | Fields |
|---|---|---|
| `contract_sla` | Native | name, table, duration, start_condition, pause_condition, stop_condition |
| `task_sla` | Native | task, sla, business_percentage, has_breached, stage, planned_end_time |
| `u_sla_escalation_log` | Custom | u_task_sla (Reference task_sla), u_percentage (Decimal) |

### Relationships

<p align="center"><img src="https://pawan9-sudo.github.io/servicenow-student-project-hub/readmes/project-03/images/tables.png" alt="Table relationships" width="402"></p>

## Setup and installation

### Prerequisites

- A ServiceNow PDI from https://developer.servicenow.com with admin access
- The elevated `security_admin` role for any ACL changes
- A GitHub account

### Prepare the instance

1. Sign in to the PDI and note the release name. State values and plugin availability can differ by release.
2. Go to **System Update Sets > Local Update Sets** and create update set `STU_03`.
3. Make `STU_03` the current update set before building. The project uses global scope and `u_` names.

### Build steps

1. Service Level Management > SLA > SLA Definitions: create `P1 Resolution` (4 hours) and `P2 Resolution` (8 hours) on Incident
2. Set pause condition State is On Hold
3. Create table `u_sla_escalation_log`
4. Register event `incident.sla.warning` (System Policy > Events > Registry)
5. Create the Scheduled Script Execution and a Notification fired by that event, recipients = Event parm 1

## Implementation

### Components

| File | Where and when it runs |
|---|---|
| `src/scripts/sla_escalation_job.js` | Scheduled Script Execution (sysauto_script) · Run: Periodically, every 15 minutes |

### Flow Designer

The native default SLA flow can also send warnings at 50 and 75 percent. Compare it with this job and do not enable both notifications.

### Source code

<details>
<summary><b>src/scripts/sla_escalation_job.js</b></summary>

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

</details>

## Security

u_sla_escalation_log: read for `itil`; no manual create or write except `admin`.

## Sample data

Fictitious data. Create any referenced users, groups or CIs before loading it.

`sample-data/sla_tests.csv`

| short_description | impact | urgency | expected_sla |
|---|---|---|---|
| Core switch failure | 1 | 1 | P1 Resolution |
| Shared drive slow | 1 | 2 | P2 Resolution |

## Testing and results

The expected results describe the intended behaviour. Fill in the actual result and status after running each test in the PDI.

| ID | Type | Test steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| TC01 | Positive | Create P1 incident | P1 task_sla attaches | _To be filled after testing_ | Not run |
| TC02 | Positive | Use a 10-minute test SLA and run job after 8 minutes | One event and one log row | _To be filled after testing_ | Not run |
| TC03 | Negative | Run the job again | No duplicate event | _To be filled after testing_ | Not run |
| TC04 | Negative | Put incident On Hold | SLA pauses; percentage stops rising | _To be filled after testing_ | Not run |

### Results summary

| Total tests | Passed | Failed | Not run |
|---|---|---|---|
| 4 | 0 | 0 | 4 |

### Expected outcome

When all tests pass, the solution should meet these goals:

- Define resolution SLAs for P1 and P2
- Pause the SLA while the incident is On Hold
- Escalate once per task SLA at 75 percent
- Mail the assignment group manager

**My observed outcome:** _Write two or three lines about what you saw in your instance._

## Screenshots

Save your own screenshots in the `screenshots` folder with these file names, then remove the `<!--` and `-->` around each image line.

### Update set

_Add `screenshots/01-update-set.png`_

<!-- ![Update set](screenshots/01-update-set.png) -->

### Table or form configuration

_Add `screenshots/02-configuration.png`_

<!-- ![Table or form configuration](screenshots/02-configuration.png) -->

### Script record

_Add `screenshots/03-script.png`_

<!-- ![Script record](screenshots/03-script.png) -->

### Security configuration

_Add `screenshots/04-security.png`_

<!-- ![Security configuration](screenshots/04-security.png) -->

### Positive test result

_Add `screenshots/05-positive-test.png`_

<!-- ![Positive test result](screenshots/05-positive-test.png) -->

### Negative test result

_Add `screenshots/06-negative-test.png`_

<!-- ![Negative test result](screenshots/06-negative-test.png) -->

## Issues and troubleshooting

### Common issues and fixes

| Issue | Likely cause | Fix |
|---|---|---|
| A script does not run | Wrong table, condition or trigger, or the record is inactive | Compare the record with the Components table and check that Active is ticked |
| A field or table is not found | A custom name differs from the data model | Match names exactly, including the `u_` prefix |
| A Script Include is undefined | The name or scope does not match | Use the exact name in the file header and the same scope |
| A reference field is empty | The user, group or CI does not exist | Create the referenced record first |
| A user cannot see or edit a record | Missing role or an ACL blocks access | Impersonate the user and check roles and ACLs |
| Changes are missing from the update set | `STU_03` was not current | Make it current and move or redo the changes |

### Where to look

Read messages shown on the form, then System Logs > System Log > All. Use Script Debugger for server scripts and the browser console for client scripts.

### Issues I faced

| # | Problem | Cause | Solution |
|---|---|---|---|
| 1 | _Add your issue_ | _Add the cause_ | _Add your fix_ |

## Project tasks

These tasks can also be created as GitHub Issues.

- [ ] Set up the PDI and update set
- [ ] Service Level Management > SLA > SLA Definitions: create `P1 Resolution` (4 hours) and `P2 Resolution` (8 hours) on Incident
- [ ] Set pause condition State is On Hold
- [ ] Create table `u_sla_escalation_log`
- [ ] Register event `incident.sla.warning` (System Policy > Events > Registry)
- [ ] Create the Scheduled Script Execution and a Notification fired by that event, recipients = Event parm 1
- [ ] Run all test cases and record results
- [ ] Add screenshots and finalise the README

## Deployment

1. System Update Sets > Local Update Sets: create `STU_03` and make it current **before** building.
2. Build. Scripts and tables are captured; test data, users and groups generally are not.
3. Mark Complete, then Export to XML.
4. Review the XML for secrets or personal data before committing it here.

## Demonstration

1. State the business problem.
2. Show the data model.
3. Run one positive test: Create P1 incident.
4. Run one negative test: Run the job again.
5. Explain one script and one limitation.

## Limitations and future work

- business_percentage is recalculated periodically, so values can lag
- Shorten durations only for testing

### Future work

Start only after all MVP tests pass. Add one improvement that addresses a limitation below.

## Disclaimer

This is an academic learning project built from course starter material in a ServiceNow PDI. It is not a production or client deployment. ServiceNow is a trademark of ServiceNow, Inc.
