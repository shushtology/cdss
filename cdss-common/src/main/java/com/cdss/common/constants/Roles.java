package com.cdss.common.constants;

/** CDSS role constants — must match database enum seeded in V1__core_schema.sql */
public final class Roles {
    public static final String DOCTOR        = "DOCTOR";
    public static final String NURSE         = "NURSE";
    public static final String PHARMACIST   = "PHARMACIST";
    public static final String CLINICAL_ADMIN = "CLINICAL_ADMIN";
    public static final String SYSTEM_ADMIN  = "SYSTEM_ADMIN";

    private Roles() {}
}
