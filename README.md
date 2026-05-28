# CDSS — Clinical Decision Support System

Monorepo for the CDSS platform. See individual module READMEs for details.

## Module Structure

| Module | Description |
|--------|-------------|
| `database/` | PostgreSQL schema + Flyway migrations |
| `cdss-common/` | Shared DTOs, exceptions, utils |
| `cdss-gateway/` | API gateway — auth, routing, rate limiting |
| `cdss-user/` | User management, JWT sessions |
| `cdss-clinical/` | Patients, encounters, observations |
| `cdss-rule-engine/` | Drools rule evaluation engine |
| `cdss-drug/` | RxNorm drug database + interaction checker |
| `cdss-ai/` | AI rule generation layer |
| `cdss-integration/` | HIS, pharmacy, lab connectors (FHIR R4) |

## Tech Stack

- Java 17, Spring Boot 3.2
- PostgreSQL + Flyway
- Redis (sessions, caching)
- Drools rule engine
- OpenAI-compatible AI API
- React 18 + TypeScript + Vite (frontend — separate repo)

## Getting Started

```bash
# Build all services
mvn clean install

# Run a specific service
cd cdss-gateway && mvn spring-boot:run

# Run database migrations
cd database/cdss-schema && mvn flyway:migrate
```

## Branch Policy

- Feature branches: `feature/<task-id>-<short-description>`
- Merge to: `dev`
- Release from: `main`

## Roles

| Role | Permissions |
|------|------------|
| DOCTOR | View patients, receive alerts, order diagnostics |
| NURSE | Record vitals, acknowledge alerts |
| PHARMACIST | Drug interaction checks, medication review |
| CLINICAL_ADMIN | Manage rules, all patient access |
| SYSTEM_ADMIN | User management, audit logs, system config |
