// CDSS Role types — mirrors backend enums and role seed data

export type UserStatus = 'ACTIVE' | 'INACTIVE' | 'SUSPENDED' | 'PENDING';

export type AlertSeverity = 'CRITICAL' | 'WARNING' | 'INFO';
export type AlertStatus = 'TRIGGERED' | 'ACKNOWLEDGED' | 'SNOOZED' | 'DISMISSED' | 'RESOLVED';

export type RuleStatus = 'DRAFT' | 'REVIEW' | 'ACTIVE' | 'ARCHIVED';
export type RuleSeverity = 'CRITICAL' | 'WARNING' | 'INFO';

export type EncounterType = 'INPATIENT' | 'OUTPATIENT' | 'EMERGENCY' | 'TELEMEDICINE';
export type EncounterStatus = 'IN_PROGRESS' | 'COMPLETED' | 'CANCELLED';

export interface User {
  id: string;
  username: string;
  email: string;
  firstName?: string;
  lastName?: string;
  status: UserStatus;
  lastLoginAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface Patient {
  id: string;
  mrn: string;
  firstName: string;
  lastName: string;
  dateOfBirth: string;
  gender?: string;
  bloodType?: string;
  phone?: string;
  email?: string;
  allergies: AllergyRecord[];
  comorbidities: ComorbidityRecord[];
  consentGiven: boolean;
  consentDate?: string;
  createdAt: string;
  updatedAt: string;
}

export interface AllergyRecord {
  allergen: string;
  reaction: string;
  severity: AlertSeverity;
}

export interface ComorbidityRecord {
  condition: string;
  diagnosedAt: string;
  status: string;
}

export interface Encounter {
  id: string;
  patientId: string;
  encounterType: EncounterType;
  status: EncounterStatus;
  chiefComplaint?: string;
  diagnosis: DiagnosisRecord[];
  startedAt: string;
  endedAt?: string;
  createdBy?: string;
}

export interface DiagnosisRecord {
  code: string;
  description: string;
  primary: boolean;
}

export interface Observation {
  id: string;
  encounterId: string;
  patientId: string;
  type: 'VITAL' | 'LAB' | 'CLINICAL_NOTE' | 'PRESCRIPTION';
  code: string;
  label: string;
  valueText?: string;
  valueNumeric?: number;
  valueUnit?: string;
  refRangeLow?: number;
  refRangeHigh?: number;
  isAbnormal: boolean;
  recordedAt: string;
  recordedBy?: string;
}

export interface Medication {
  id: string;
  patientId: string;
  encounterId?: string;
  rxcui?: string;
  name: string;
  genericName?: string;
  dosage?: string;
  frequency?: string;
  route?: string;
  startDate: string;
  endDate?: string;
  isActive: boolean;
  prescribedBy?: string;
}

export interface Alert {
  id: string;
  patientId: string;
  encounterId?: string;
  ruleId?: string;
  severity: AlertSeverity;
  status: AlertStatus;
  domain: string;
  title: string;
  message: string;
  triggeredAt: string;
  acknowledgedAt?: string;
  acknowledgedBy?: string;
  snoozedUntil?: string;
  resolvedAt?: string;
}

export interface Rule {
  id: string;
  name: string;
  code: string;
  description?: string;
  domain: string;
  severity: RuleSeverity;
  status: RuleStatus;
  version: number;
  conditionSummary?: string;
  actionSummary?: string;
  applicableRoles: string[];
  publishedAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface PageResponse<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  page: number;
  size: number;
}

export interface LoginRequest {
  username: string;
  password: string;
}

export interface LoginResponse {
  accessToken: string;
  refreshToken: string;
  expiresAt: string;
  user: User;
}