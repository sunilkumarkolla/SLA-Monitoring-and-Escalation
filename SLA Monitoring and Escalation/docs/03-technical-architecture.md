# Technical architecture

The diagrams below are the architecture diagrams supplied with this project.

# Architecture: SLA Monitoring and Escalation

## System
```mermaid
flowchart LR
  U["User or agent"] --> UI["Form, portal or catalog"]
  UI --> L["Server logic and flows"]
  L --> DB[("ServiceNow tables")]
  L --> N["Notifications and logs"]
  SEC["Roles and ACLs"] -.-> DB
```

## Data Flow
```mermaid
flowchart LR
  I["Input"] --> V["Validate"]
  V -->|valid| P["Process"]
  V -->|invalid| E["Error message"]
  P --> T[("contract_sla")]
  T --> R["Lists, reports, notifications"]
```

## Tables
```mermaid
erDiagram
  contract_sla ||--o{ task_sla : "defines"
  incident ||--o{ task_sla : "tracked by"
  task_sla ||--o| u_sla_escalation_log : "logged in"
```

## Workflow
```mermaid
flowchart TD
  S0["SLA attaches to incident"]
  S1["Job runs every 15 minutes"]
  S2["75 percent reached?"]
  S3["Already logged?"]
  S4["Queue event"]
  S5["Notify manager"]
  S0 --> S1
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
```


## Modules involved
- Service Level Management
- Incident Management

## Technologies used
- SLA Definitions
- task_sla
- Scheduled jobs
- Events
- Notifications
- ServiceNow Personal Developer Instance
- JavaScript
- Mermaid
- Git and GitHub
