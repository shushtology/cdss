package com.cdss.common.constants;

/** Rule lifecycle status — must match PostgreSQL rule_status enum */
public final class RuleStatus {
    public static final String DRAFT    = "DRAFT";
    public static final String REVIEW   = "REVIEW";
    public static final String ACTIVE   = "ACTIVE";
    public static final String ARCHIVED = "ARCHIVED";

    private RuleStatus() {}
}
