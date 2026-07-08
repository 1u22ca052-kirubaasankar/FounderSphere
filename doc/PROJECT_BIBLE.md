# PROJECT_BIBLE.md — FounderSphere

**Status:** Permanent Reference Document
**Phase:** 0 — Planning
**Rule:** Every decision recorded here is final unless explicitly revised by the Project Owner in writing (i.e., in a future prompt). No future phase may silently override this document.

---

## 1. Vision

FounderSphere is a web-based startup collaboration platform designed to solve one of the most persistent problems in entrepreneurship: finding the right people to build a company with. Unlike a job board, where the relationship is employer-to-employee, FounderSphere is built around a peer relationship — founders and collaborators who share risk, ownership, and vision.

The long-term vision is a platform where an idea, no matter how early, can attract the skills it lacks — a designer, a developer, a marketer, a strategist — through a structured, transparent, in-platform process, with the eventual introduction of AI-assisted matching to reduce the noise and mismatch that plagues comparable platforms today.

---

## 2. Mission

To provide a focused, modular, and maintainable platform where:

- Founders can articulate a startup idea and the skills required to build it.
- Professionals across disciplines can discover ideas aligned with their skills and interests.
- The full application-to-team-formation lifecycle happens inside the platform, with no dependency on external communication channels.
- The system is architected so that AI-driven enhancements (matching, scoring, validation) can be added later without restructuring the core.

---

## 3. Problem Statement

Aspiring founders frequently possess an idea and a subset of the skills required to execute it, but lack a structured way to find complementary collaborators. Existing solutions fall into two unsatisfactory categories:

1. **General job portals** — built around employer/employee dynamics, salary negotiation, and formal recruitment, which do not fit the co-founder or early-collaborator relationship.
2. **Informal channels** (social media, personal networks, forums) — unstructured, unsearchable, and with no accountability or status tracking for applications.

There is a need for a dedicated, structured, skills-based matching platform where the entire lifecycle — from idea publication to team formation — is tracked and managed in one place.

---

## 4. Objectives

| # | Objective |
|---|-----------|
| O1 | Provide a platform for founders to publish startup ideas with clearly defined skill requirements. |
| O2 | Allow professionals to discover and apply to startup ideas based on their own skill profiles. |
| O3 | Manage the entire application lifecycle (apply → review → accept/reject → team formation) within the platform. |
| O4 | Maintain a clean, modular MVC architecture that is simple enough for academic delivery but realistic enough to mirror industry practice. |
| O5 | Design the system so that future AI-based enhancements can be layered on without re-architecting core modules. |
| O6 | Avoid unnecessary complexity (no microservices, no distributed systems) while preserving scalability of the monolith. |

---

## 5. Scope

### 5.1 In Scope (MVP)

- User registration and authentication (JWT-based).
- Dual-role capability: a single user can act as Founder and Applicant.
- Profile management with skill tagging.
- Startup idea creation, editing, deletion, and publishing.
- Search and browse of published startup ideas.
- In-platform application workflow (apply, review, accept, reject).
- Dashboards for both roles reflecting live status.
- Team member visibility once applications are accepted.

### 5.2 Out of Scope (MVP)

- Email or external notification systems.
- Payment processing, equity management, or legal agreement handling.
- Real-time chat/messaging between users.
- Mobile native applications.
- AI-based features (matching, scoring, validation, chat assistant) — architecturally anticipated, not implemented.
- Microservices, message queues, or distributed deployment.

### 5.3 Future Scope

Documented conceptually in `SOFTWARE_ARCHITECTURE.md` and `DEVELOPMENT_ROADMAP.md` under Future Enhancements; not designed in database or API detail during Phase 0 beyond extensibility considerations.

---

## 6. Technology Stack (Locked)

| Layer | Technology | Notes |
|---|---|---|
| Frontend | React.js + Tailwind CSS | Component-based SPA |
| Backend | Java Spring Boot | Layered MVC, RESTful |
| Database | MySQL | Relational, normalized schema |
| Authentication | JWT | Stateless token-based auth |
| Architecture Style | MVC + REST | Monolithic, modular internally |
| Version Control | Git + GitHub | Feature-branch workflow |
| Testing | Postman | Manual/collection-based API testing for MVP |
| IDE | Visual Studio Code | Standardized dev environment |

This stack is **fixed** for the duration of the project. No substitutions (e.g., PostgreSQL instead of MySQL, or Vue instead of React) are permitted without an explicit revision request.

---

## 7. Modules

| Module | Responsibility |
|---|---|
| Auth Module | Registration, login, JWT issuance/validation |
| User Module | Core user entity, role handling |
| Profile Module | Profile data, bio, links |
| Skills Module | Skill tagging for users and startup ideas |
| Startup Module | CRUD for startup ideas |
| Application Module | Apply, review, accept/reject workflow |
| Dashboard Module | Aggregated views per role |
| Search Module | Filtering/searching startup ideas |

Each module maps directly to a backend package and a frontend feature folder — see `PROJECT_STRUCTURE.md` (Document 9) for the physical layout.

---

## 8. User Roles

Two roles exist in the MVP, and a single account may hold both simultaneously (i.e., roles are **capabilities**, not mutually exclusive account types):

**Founder** — register, login, manage profile/skills, post/edit/delete startup ideas, view and act on applications, view team members.

**Applicant** — register, login, manage profile/skills, search/browse/view startups, apply, track application status.

There is no separate "Admin" role in the MVP. This is a deliberate scope decision; an Admin role is listed under Future Enhancements only.

---

## 9. Naming Conventions

These conventions are permanent and apply from Phase 1 onward.

### 9.1 General

- All naming is in **English**, descriptive, and unabbreviated except for well-known technical abbreviations (`id`, `url`, `dto`, `jwt`).

### 9.2 Backend (Java / Spring Boot)

| Element | Convention | Example |
|---|---|---|
| Package | lowercase, dot-separated | `com.foundersphere.startup` |
| Class | PascalCase | `StartupService`, `ApplicationController` |
| Interface | PascalCase, no `I` prefix | `StartupRepository` |
| Method | camelCase | `getStartupById()` |
| Variable | camelCase | `startupId` |
| Constant | UPPER_SNAKE_CASE | `MAX_SKILLS_PER_USER` |
| DTO | Suffix `Dto` | `StartupRequestDto`, `StartupResponseDto` |
| Entity | Singular noun, PascalCase | `Startup`, `Application`, `User` |

### 9.3 Frontend (React)

| Element | Convention | Example |
|---|---|---|
| Component file | PascalCase | `StartupCard.jsx` |
| Hook | camelCase, `use` prefix | `useAuth.js` |
| Utility file | camelCase | `formatDate.js` |
| CSS (Tailwind) | Utility-first, no custom class naming needed | — |
| Context | PascalCase, `Context` suffix | `AuthContext.jsx` |

### 9.4 Database

| Element | Convention | Example |
|---|---|---|
| Table | snake_case, plural | `startups`, `applications` |
| Column | snake_case | `created_at`, `founder_id` |
| Primary Key | `id` | `id` |
| Foreign Key | `<referenced_table_singular>_id` | `startup_id`, `user_id` |

### 9.5 API Routes

- All routes are lowercase, kebab-case where multi-word, and versioned under `/api/v1/`.
- Example: `/api/v1/startup-ideas`, `/api/v1/applications`.

Full detail is reserved for `API_PLANNING.md` (Document 5); this section fixes only the convention, not the exhaustive list.

---

## 10. Folder Structure (Summary — Detailed in Document 9)

At the rulebook level, the project is fixed into three physical repositories/areas:

```
foundersphere/
├── frontend/        (React + Tailwind)
├── backend/         (Spring Boot, package-by-feature)
├── database/        (schema docs, ER diagrams — no raw SQL in Phase 0)
└── docs/            (all 9 planning documents + future phase docs)
```

The backend follows **package-by-feature**, not package-by-layer (i.e., not global `controllers/`, `services/`, `repositories/` folders) — chosen for maintainability as modules grow. This decision is locked and detailed in `PROJECT_STRUCTURE.md`.

---

## 11. Coding Standards

- **Backend:** Standard Java naming and formatting conventions; layered responsibility per module (Controller → Service → Repository); DTOs used at API boundaries, entities never exposed directly in responses.
- **Frontend:** Functional components only, Hooks-based state management; no class components; Tailwind utility classes only, no external CSS frameworks mixed in.
- **Comments:** Meaningful, explaining "why" not "what," on complex logic only.
- **Error Handling:** Centralized exception handling on backend (global exception handler pattern — described conceptually in `SOFTWARE_ARCHITECTURE.md`, not implemented until later phases).
- **Consistency Rule:** Any new module must follow the same structural pattern as existing modules (Controller–Service–Repository–DTO–Entity) with no exceptions.

---

## 12. API Standards

- RESTful conventions: nouns for resources, HTTP verbs for actions (`GET`, `POST`, `PUT`, `DELETE`).
- All endpoints versioned: `/api/v1/...`.
- All protected endpoints require a `Bearer` JWT in the `Authorization` header.
- Standard response envelope (conceptually fixed here, detailed in `API_PLANNING.md`):
  - Success: status code + data payload.
  - Failure: status code + error code + human-readable message.
- Pagination standard for list endpoints: `page`, `size` query parameters, default `page=0`, `size=10`.

---

## 13. Database Standards

- Third Normal Form (3NF) as the baseline for all tables unless a documented exception is made for performance.
- Every table has a surrogate primary key `id` (auto-increment, `BIGINT`).
- All foreign keys explicitly constrained with `ON DELETE` behavior documented per relationship (see `DATABASE_PLANNING.md`).
- Timestamps (`created_at`, `updated_at`) standard on all core entities.
- No soft-delete pattern in MVP unless explicitly required — deletions are hard deletes for MVP simplicity; documented as a future enhancement if audit trails are needed.

---

## 14. Git Workflow (Summary — Detailed in Document 8)

- `main` — production-ready code only.
- `develop` — integration branch.
- `feature/<module>-<short-description>` — all feature work.
- Commit convention: `type(module): short description` (e.g., `feat(startup): add create startup endpoint`).

Full detail in `GIT_WORKFLOW.md`.

---

## 15. Future Enhancements (Conceptual Only)

These are acknowledged now so that no architectural decision above blocks them later. None are designed in detail or implemented in the MVP.

- AI Skill Matching
- AI Co-Founder Recommendation
- AI Team Compatibility Score
- AI Startup Idea Validation
- Resume Analysis
- AI Chat Assistant
- Admin role and moderation tools
- Email notification system

---

## 16. Governing Rule for All Future Phases

Any future Claude conversation, or any future phase of this project, must treat this document as authoritative. If a future instruction conflicts with this document, the conflict must be flagged explicitly rather than silently resolved — the architecture, naming, and stack decisions here are not to be re-derived or reinterpreted from scratch.
