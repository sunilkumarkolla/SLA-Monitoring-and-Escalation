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
