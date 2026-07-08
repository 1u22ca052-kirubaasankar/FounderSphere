# MASTER_CONTEXT.md — FounderSphere

**Purpose:** This document is designed to be pasted or uploaded into a **new** Claude conversation if the current one ends or runs out of context/credits. It contains everything necessary for a new session to continue the project **without re-deriving or redesigning** anything already decided. Treat every item below as a locked decision, not a suggestion.

---

## 1. Project Summary

FounderSphere is a web-based startup collaboration platform (MCA Mini Project, built to real-world engineering standards but scoped for academic delivery). It connects **Founders** (who post startup ideas with required skills) with **Applicants** (professionals across domains who browse ideas and apply to join). The entire application lifecycle — apply, review, accept/reject, team formation — happens inside the platform. No email or external communication is used in the MVP. A single user account can act as both Founder and Applicant (roles are capabilities, not exclusive account types).

This is explicitly **not** a job portal — the relationship modeled is peer co-founder/collaborator, not employer/employee.

---

## 2. Completed Decisions (Locked — Do Not Re-derive)

| Area | Decision |
|---|---|
| Project name | FounderSphere |
| Roles | Founder, Applicant (dual-role capable); no Admin role in MVP |
| Communication | No email/notifications in MVP |
| Architecture style | Monolith, MVC, package-by-feature (not package-by-layer) |
| API style | REST, versioned under `/api/v1/` |
| Auth | JWT, stateless, `Bearer` header |
| DB normalization | 3NF baseline, surrogate `id` PK on every table, hard deletes (no soft delete in MVP) |
| Frontend | React functional components + Hooks only, Tailwind utility classes only |
| Testing tool | Postman (manual/collection-based) |
| Deployment | Not yet decided in detail — to be covered in `SOFTWARE_ARCHITECTURE.md` Deployment Strategy section |

Full rationale for every item above lives in `PROJECT_BIBLE.md` — that document is the source of truth; this file is a compressed pointer to it.

---

## 3. Folder Structure (Top Level — Full Detail in PROJECT_STRUCTURE.md)

```
foundersphere/
├── frontend/        (React + Tailwind, feature-folder structure)
├── backend/         (Spring Boot, package-by-feature)
├── database/        (ER diagrams, schema docs — no raw SQL in Phase 0)
└── docs/            (all planning documents)
```

Backend package-by-feature means each module (auth, user, profile, skills, startup, application, dashboard, search) has its own package containing its own Controller, Service, Repository, DTOs, and Entity — never a global `controllers/` or `services/` folder shared across modules.

---

## 4. Module List

1. Auth Module — registration, login, JWT issuance/validation
2. User Module — core user entity, role handling
3. Profile Module — profile data, bio, links
4. Skills Module — skill tagging for users and startup ideas
5. Startup Module — CRUD for startup ideas
6. Application Module — apply, review, accept/reject workflow
7. Dashboard Module — aggregated views per role
8. Search Module — filtering/searching startup ideas

---

## 5. User Roles (Full Capability List)

**Founder:** register, login, create profile, add skills, post startup ideas, edit startup, delete startup, view applications, accept applications, reject applications, view team members.

**Applicant:** register, login, create profile, add skills, search startup ideas, view startup details, apply to startup, view application status.

---

## 6. Database Summary (High Level — Full Detail in DATABASE_PLANNING.md)

Core entities anticipated: `User`, `Profile`, `Skill`, `UserSkill` (join), `Startup`, `StartupSkill` (join), `Application`, `TeamMember` (derived from accepted applications).

All tables: `snake_case`, plural names, surrogate `id` PK (`BIGINT`, auto-increment), `created_at`/`updated_at` timestamps standard.

---

## 7. API Summary (High Level — Full Detail in API_PLANNING.md)

Grouped by module: Authentication APIs, User APIs, Profile APIs, Skills APIs, Startup APIs, Application APIs, Dashboard APIs, Search APIs. All versioned under `/api/v1/`, JWT-protected where applicable, kebab-case multi-word routes.

---

## 8. Technology Stack

| Layer | Technology |
|---|---|
| Frontend | React.js + Tailwind CSS |
| Backend | Java Spring Boot |
| Database | MySQL |
| Auth | JWT |
| Architecture | MVC + REST |
| VCS | Git + GitHub |
| Testing | Postman |
| IDE | VS Code |

---

## 9. Architecture Decisions (Why, Briefly)

- **Monolith over microservices:** scope is an MVC academic MVP; microservices would add operational complexity with no corresponding benefit at this scale.
- **Package-by-feature over package-by-layer:** keeps each module (e.g., Startup) self-contained, easing both academic explainability and future scaling of individual modules.
- **JWT over session-based auth:** stateless, standard for SPA + REST API pairing, avoids server-side session storage.
- **Hard deletes in MVP:** simplicity prioritized; soft-delete/audit trail explicitly deferred to Future Enhancements.
- **No AI in MVP:** all AI features are architecturally anticipated (see Section 10) but intentionally excluded from MVP scope to keep Phase 1–10 delivery realistic.

---

## 10. Future Enhancements (Conceptual Only — Not Designed in Detail)

AI Skill Matching, AI Co-Founder Recommendation, AI Team Compatibility Score, AI Startup Idea Validation, Resume Analysis, AI Chat Assistant, Admin role, Email notifications.

---

## 11. Development Status

- **Phase 0 (Planning):** In progress.
  - ✅ `PROJECT_BIBLE.md` — complete
  - ✅ `MASTER_CONTEXT.md` — complete (this document)
  - ⬜ `SOFTWARE_ARCHITECTURE.md` — pending
  - ⬜ `DATABASE_PLANNING.md` — pending
  - ⬜ `API_PLANNING.md` — pending
  - ⬜ `UI_UX_PLANNING.md` — pending
  - ⬜ `DEVELOPMENT_ROADMAP.md` — pending
  - ⬜ `GIT_WORKFLOW.md` — pending
  - ⬜ `PROJECT_STRUCTURE.md` — pending
- **Phase 1–10 (Implementation):** Not started. No source code, components, or SQL has been generated at any point in this project. This restriction remains in effect until Phase 1 is explicitly declared open.

---

## 12. Next Phase

Immediate next step: complete remaining Phase 0 documents in order (`SOFTWARE_ARCHITECTURE.md` → `DATABASE_PLANNING.md` → `API_PLANNING.md` → `UI_UX_PLANNING.md` → `DEVELOPMENT_ROADMAP.md` → `GIT_WORKFLOW.md` → `PROJECT_STRUCTURE.md`). Only after all Phase 0 documents are complete should Phase 1 (Project Setup) begin.

---

## 13. Instructions for a New Claude Session Reading This File

1. Do not redesign anything listed under Section 2 (Completed Decisions) unless the user explicitly requests a change.
2. Do not generate source code, React components, Spring Boot classes, or SQL unless the user has explicitly confirmed Phase 1 or later has begun.
3. Treat `PROJECT_BIBLE.md` as the authoritative rulebook if it is also available; treat this file as the authoritative status/summary if only this file is available.
4. Continue from the point marked in Section 11 (Development Status).
