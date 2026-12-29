# Data model: SLA Monitoring and Escalation

| Table | Type | Fields |
|---|---|---|
| `contract_sla` | Native | name, table, duration, start_condition, pause_condition, stop_condition |
| `task_sla` | Native | task, sla, business_percentage, has_breached, stage, planned_end_time |
| `u_sla_escalation_log` | Custom | u_task_sla (Reference task_sla), u_percentage (Decimal) |

## Relationships
```mermaid
erDiagram
  contract_sla ||--o{ task_sla : "defines"
  incident ||--o{ task_sla : "tracked by"
  task_sla ||--o| u_sla_escalation_log : "logged in"
```

