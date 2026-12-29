# Project 03: SLA Monitoring and Escalation

Managers need warning before resolution targets are missed.

> **Status:** example code, syntax-checked only. It has **not** been run or tested in a ServiceNow instance. Record your own results.

**MVP:** Native SLA definition for P1 and P2, plus a scheduled job that raises one escalation event when 75 percent of time has passed.

**Capability class:** A (SLA Definitions, task_sla, SLA engine) + B (escalation job and event).
(A native, B custom, C licensed, D external. See [the legend](../../docs/common-setup.md).)

## Documents
| File | Content |
|---|---|
| [requirements.md](requirements.md) | Requirements and limitations |
| [architecture.md](architecture.md) | Diagrams |
| [data-model.md](data-model.md) | Tables, fields, relationships |
| [implementation-guide.md](implementation-guide.md) | Build steps and security |
| [test-cases.md](test-cases.md) | Positive and negative tests |
| [interview-questions.md](interview-questions.md) | Practice questions |
| [resume-bullets.md](resume-bullets.md) | Example bullets |
| [screenshots/](screenshots/README.md) | Evidence checklist |

## Demonstration (5 minutes)
1. State the business problem.
2. Show the data model.
3. Run one positive test: Create P1 incident.
4. Run one negative test: Run the job again.
5. Explain one script and one limitation.
