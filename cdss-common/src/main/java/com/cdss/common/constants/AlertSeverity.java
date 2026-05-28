package com.cdss.common.constants;

/** Alert severity levels — must match PostgreSQL alert_severity enum */
public final class AlertSeverity {
    public static final String CRITICAL = "CRITICAL";
    public static final String WARNING  = "WARNING";
    public static final String INFO     = "INFO";

    private AlertSeverity() {}
}
