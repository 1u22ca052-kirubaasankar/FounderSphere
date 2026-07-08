# PROJECT_STRUCTURE.md — FounderSphere

**Phase:** 0 — Planning (Final Document)
**Consistency Note:** This document expands the top-level structure fixed in `MASTER_CONTEXT.md` Section 3 into full physical detail. Module names match `SOFTWARE_ARCHITECTURE.md` Section 9 exactly: `auth`, `user`, `profile`, `skills`, `startup`, `application`, `dashboard`, `search`. No folder introduced here implies a capability not already defined in prior documents.

---

## 1. Repository Root

```
foundersphere/
├── frontend/
├── backend/
├── database/
├── docs/
├── .gitignore
└── README.md
```

| Folder/File | Explanation |
|---|---|
| `frontend/` | React + Tailwind SPA — see Section 2 |
| `backend/` | Spring Boot application — see Section 3 |
| `database/` | Schema documentation, ER diagrams — no raw SQL in Phase 0, see Section 4 |
| `docs/` | All planning and process documents — see Section 5 |
| `.gitignore` | Excludes build artifacts, dependency folders, and credential files, per `GIT_WORKFLOW.md` Section 3 |
| `README.md` | Root README per `GIT_WORKFLOW.md` Section 5.1 |

---

## 2. Frontend Structure (`frontend/`)

```
frontend/
├── public/
├── src/
│   ├── assets/
│   │   ├── images/
│   │   └── icons/
│   ├── components/
│   │   └── common/
│   ├── context/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   ├── user/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   ├── profile/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   ├── skills/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   ├── startup/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   ├── application/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   ├── dashboard/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── api/
│   │   └── search/
│   │       ├── components/
│   │       ├── hooks/
│   │       └── api/
│   ├── routes/
│   ├── utils/
│   ├── App.jsx
│   └── main.jsx
├── .env.example
├── package.json
├── tailwind.config.js
└── README.md
```

| Folder | Explanation |
|---|---|
| `public/` | Static assets served as-is (favicon, index.html base) |
| `src/assets/` | Images and icons used across the app, not tied to a single feature |
| `src/components/common/` | Truly shared, feature-agnostic UI pieces (e.g., button, input, badge, pagination) reused across multiple feature folders — kept deliberately small to avoid becoming a dumping ground; anything specific to one feature lives inside that feature's own `components/`, not here |
| `src/context/` | Global React Context providers — primarily `AuthContext` (JWT/session state), consistent with `SOFTWARE_ARCHITECTURE.md` Section 11 |
| `src/features/<module>/` | One folder per module, matching the backend module list exactly. Each contains its own `components/` (screens and sub-components), `hooks/` (feature-specific hooks), and `api/` (Axios/fetch calls to that module's endpoints, per `API_PLANNING.md`) |
| `src/routes/` | Route definitions and route-guard logic (authenticated/role-specific access) |
| `src/utils/` | Cross-feature pure utility functions (date formatting, validation helpers) |
| `App.jsx` | Root component, mounts routing and global providers |
| `main.jsx` | Application entry point |
| `.env.example` | Template for environment variables (e.g., API base URL) — no real values committed, per `GIT_WORKFLOW.md` Section 3 |
| `tailwind.config.js` | Tailwind theme configuration — single source of design tokens |
| `README.md` | Frontend-specific README per `GIT_WORKFLOW.md` Section 5.2 |

**Screen-to-folder mapping:** Each screen in `UI_UX_PLANNING.md` lives inside its owning feature folder — e.g., Startup Listing, Startup Details, Create Startup all live in `features/startup/components/`; Applications and Team Members split across `features/application/components/` (Applications) and `features/startup/components/` (Team Members, since it's fetched via the Startup module's API 5.7).

---

## 3. Backend Structure (`backend/`)

```
backend/
├── src/
│   ├── main/
│   │   ├── java/com/foundersphere/
│   │   │   ├── auth/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── dto/
│   │   │   │   └── entity/
│   │   │   ├── user/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── dto/
│   │   │   │   └── entity/
│   │   │   ├── profile/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── dto/
│   │   │   │   └── entity/
│   │   │   ├── skills/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── dto/
│   │   │   │   └── entity/
│   │   │   ├── startup/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── dto/
│   │   │   │   └── entity/
│   │   │   ├── application/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── dto/
│   │   │   │   └── entity/
│   │   │   ├── dashboard/
│   │   │   │   ├── controller/
│   │   │   │   └── service/
│   │   │   ├── search/
│   │   │   │   ├── controller/
│   │   │   │   └── service/
│   │   │   ├── common/
│   │   │   │   ├── exception/
│   │   │   │   ├── response/
│   │   │   │   └── config/
│   │   │   ├── security/
│   │   │   │   ├── jwt/
│   │   │   │   └── filter/
│   │   │   └── FoundersphereApplication.java
│   │   └── resources/
│   │       ├── application.properties
│   │       ├── application-dev.properties
│   │       └── application-prod.properties
│   └── test/
│       └── java/com/foundersphere/
├── pom.xml
└── README.md
```

| Folder | Explanation |
|---|---|
| `<module>/controller/` | REST endpoint definitions for that module only — implements the routes documented in `API_PLANNING.md` |
| `<module>/service/` | Business logic layer; the only layer permitted to call another module's Service (per `SOFTWARE_ARCHITECTURE.md` Section 12) |
| `<module>/repository/` | Spring Data JPA repositories, one per entity owned by that module |
| `<module>/dto/` | Request/response DTOs — entities never cross the Controller boundary directly |
| `<module>/entity/` | JPA entity classes mapping to the tables defined in `DATABASE_PLANNING.md` |
| `dashboard/`, `search/` | These two modules are read-aggregation/query-only per their nature (`SOFTWARE_ARCHITECTURE.md` Section 9) and therefore have no `repository/`, `dto/`-as-write, or `entity/` subfolders of their own — they compose data via the Service layers of Startup and Application instead |
| `common/exception/` | Global exception handler and custom exception classes, standardizing the error envelope from `API_PLANNING.md` Section 0 |
| `common/response/` | Shared response envelope wrapper classes (success/error structure) |
| `common/config/` | Cross-cutting Spring configuration (CORS, pagination defaults, etc.) |
| `security/jwt/` | JWT generation and validation utility classes |
| `security/filter/` | The JWT authentication filter intercepting protected requests, per `SOFTWARE_ARCHITECTURE.md` Section 14 |
| `resources/application*.properties` | Environment-specific configuration; `-prod` populated values never committed, per `GIT_WORKFLOW.md` Section 3 |
| `src/test/` | Mirrors the `main/java` package structure for future unit/integration tests (Phase 9) |
| `pom.xml` | Maven build configuration and dependencies |

---

## 4. Database Structure (`database/`)

```
database/
├── er-diagram/
│   └── foundersphere-er-diagram.png
├── schema-docs/
│   └── (mirrors DATABASE_PLANNING.md tables in diagram form)
└── README.md
```

| Folder | Explanation |
|---|---|
| `er-diagram/` | Visual entity-relationship diagram generated from `DATABASE_PLANNING.md` Section 4 (Relationships Summary) — a visual companion to, not a replacement for, the written planning document |
| `schema-docs/` | Any additional per-table reference material, kept in sync with `DATABASE_PLANNING.md` as the source of truth |

No SQL migration scripts exist yet — those are introduced in Phase 1 (Project Setup) as part of the Spring Boot project's schema management (e.g., Flyway/Liquibase or JPA auto-DDL, a decision reserved for Phase 1 and not made in Phase 0).

---

## 5. Documentation Structure (`docs/`)

```
docs/
├── PROJECT_BIBLE.md
├── MASTER_CONTEXT.md
├── SOFTWARE_ARCHITECTURE.md
├── DATABASE_PLANNING.md
├── API_PLANNING.md
├── UI_UX_PLANNING.md
├── DEVELOPMENT_ROADMAP.md
├── GIT_WORKFLOW.md
└── PROJECT_STRUCTURE.md
```

All nine Phase 0 deliverables live flat inside `docs/` at the repository root level — no subfolders needed at this scale. Later phases may add a `docs/phase-notes/` subfolder for phase-completion notes if useful, but this is not required by any current decision.

---

## 6. Configuration Files (Cross-Cutting)

| File | Location | Purpose |
|---|---|---|
| `.gitignore` | Repository root | Excludes `node_modules/`, backend build output (`target/`), populated `.env`/`application-prod.properties` values, IDE-specific files |
| `.env.example` | `frontend/` | Template for frontend environment variables |
| `application-dev.properties` / `application-prod.properties` | `backend/src/main/resources/` | Environment-specific backend configuration, per `SOFTWARE_ARCHITECTURE.md` Section 16 |

---

## 7. Assets

Frontend visual assets live exclusively under `frontend/src/assets/` (Section 2). No separate top-level `assets/` folder exists at the repository root — this avoids ambiguity about whether an asset belongs to the frontend build or is a general project asset (e.g., the ER diagram, which correctly lives under `database/er-diagram/` instead, scoped to its actual purpose).

---

## 8. GitHub Repository Conventions

- Single repository (`foundersphere`) contains all four areas (`frontend/`, `backend/`, `database/`, `docs/`) — a **monorepo**, consistent with the monolithic architecture decision in `SOFTWARE_ARCHITECTURE.md` Section 10. Splitting into multiple repositories is unnecessary complexity at this scale and is not planned.
- Branch protection on `main`: no direct pushes, pull request required (process detail; enforcement mechanism itself is a GitHub setting applied at Phase 1, not a Phase 0 design decision).
- Issue/PR templates are not required for MVP academic scope but may be added without affecting any decision in this document if the team later chooses to.

---

## 9. Full Alignment Confirmation

Every folder in this document corresponds to exactly one of: a module already named in `SOFTWARE_ARCHITECTURE.md` Section 9, a table already defined in `DATABASE_PLANNING.md`, an API group already defined in `API_PLANNING.md`, or a screen already defined in `UI_UX_PLANNING.md`. No new module, capability, or architectural concept has been introduced in this document — it is a physical projection of decisions already made.

---

## Phase 0 — Completion Statement

With `PROJECT_STRUCTURE.md` complete, all nine Phase 0 deliverables are finished:

1. ✅ `PROJECT_BIBLE.md`
2. ✅ `MASTER_CONTEXT.md`
3. ✅ `SOFTWARE_ARCHITECTURE.md`
4. ✅ `DATABASE_PLANNING.md`
5. ✅ `API_PLANNING.md`
6. ✅ `UI_UX_PLANNING.md`
7. ✅ `DEVELOPMENT_ROADMAP.md`
8. ✅ `GIT_WORKFLOW.md`
9. ✅ `PROJECT_STRUCTURE.md`

Per the project's governing rule, **no source code, components, or SQL will be generated until Phase 1 (Project Setup) is explicitly opened.** `MASTER_CONTEXT.md` Section 11 should be updated to reflect Phase 0 as fully complete before Phase 1 begins.
