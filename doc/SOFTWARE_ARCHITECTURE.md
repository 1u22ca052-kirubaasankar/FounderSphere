# SOFTWARE_ARCHITECTURE.md — FounderSphere

**Phase:** 0 — Planning
**Consistency Note:** All decisions in this document conform to `PROJECT_BIBLE.md` and `MASTER_CONTEXT.md`. No naming, stack, or role decision is re-derived here — only expanded upon.

---

## 1. Project Overview

FounderSphere is a monolithic, MVC-based web application connecting Founders (who publish startup ideas with required skills) with Applicants (professionals who discover and apply to those ideas). The system manages the full application lifecycle in-platform, from idea publication through team formation, without external communication dependencies. The architecture is intentionally simple relative to enterprise systems, but structured to reflect real-world engineering discipline suitable for an MCA-level academic delivery.

---

## 2. Problem Statement

Aspiring founders often lack a structured channel to find collaborators who complement their skill gaps, while professionals interested in joining early-stage ventures lack a dedicated, searchable space to discover such opportunities. General job portals model an employer/employee relationship that does not fit co-founder or early-collaborator dynamics, and informal channels (social media, personal networks) offer no structure, searchability, or status tracking. FounderSphere addresses this gap with a dedicated, structured, skills-based collaboration platform.

---

## 3. Objectives

1. Provide founders a structured way to publish startup ideas with explicit skill requirements.
2. Provide professionals a structured way to discover and apply to startup ideas matching their skills.
3. Manage the complete application lifecycle within the platform.
4. Maintain a clean, modular, maintainable MVC architecture.
5. Design for future AI-based enhancement without requiring architectural rework.
6. Avoid unnecessary complexity (no microservices, no distributed systems) at MVP scale.

---

## 4. Scope

### In Scope (MVP)
Registration/login (JWT), dual-role profile and skill management, startup idea CRUD, search/browse, in-platform application workflow (apply/review/accept/reject), role-based dashboards, team member visibility.

### Out of Scope (MVP)
Email/notification systems, payments/equity handling, real-time chat, native mobile apps, AI features (matching/scoring/validation/chat assistant), microservices/distributed deployment.

*(Full scope table retained from `PROJECT_BIBLE.md` Section 5; not restated in full here to avoid duplication of the source of truth.)*

---

## 5. Functional Requirements

| ID | Requirement |
|---|---|
| FR-01 | System shall allow a user to register with email and password. |
| FR-02 | System shall allow a registered user to log in and receive a JWT. |
| FR-03 | System shall allow a user to create and edit a profile. |
| FR-04 | System shall allow a user to add and remove skills from their profile. |
| FR-05 | System shall allow a Founder to create a startup idea with title, description, and required skills. |
| FR-06 | System shall allow a Founder to edit or delete their own startup idea. |
| FR-07 | System shall allow an Applicant to browse and search published startup ideas. |
| FR-08 | System shall allow an Applicant to view full details of a startup idea. |
| FR-09 | System shall allow an Applicant to apply to a startup idea. |
| FR-10 | System shall prevent duplicate applications by the same user to the same startup. |
| FR-11 | System shall allow a Founder to view all applications received for their startup ideas. |
| FR-12 | System shall allow a Founder to accept or reject an application. |
| FR-13 | System shall automatically add an accepted Applicant to the startup's team member list. |
| FR-14 | System shall allow an Applicant to view the status of their submitted applications. |
| FR-15 | System shall provide a dashboard summarizing relevant data per role (Founder/Applicant). |
| FR-16 | System shall restrict all write operations to authenticated users via JWT validation. |

---

## 6. Non-Functional Requirements

| ID | Requirement |
|---|---|
| NFR-01 | **Maintainability** — Package-by-feature backend structure to keep modules independently understandable and modifiable. |
| NFR-02 | **Scalability** — Stateless JWT auth and normalized schema allow horizontal scaling of the application tier without redesign. |
| NFR-03 | **Security** — Passwords hashed (never stored in plaintext); JWT signed and validated on every protected request. |
| NFR-04 | **Usability** — Clean, minimal Tailwind-based UI, consistent navigation across Founder and Applicant views. |
| NFR-05 | **Performance** — Paginated list endpoints (startups, applications) to avoid unbounded query loads. |
| NFR-06 | **Portability** — Standard Spring Boot + MySQL stack deployable on any conventional Java hosting environment. |
| NFR-07 | **Extensibility** — Module boundaries designed so AI features (Future Enhancements) can be added as new services without touching core CRUD logic. |
| NFR-08 | **Testability** — Clear separation of Controller/Service/Repository layers to allow isolated testing of business logic. |

---

## 7. User Roles

Two roles, non-exclusive per account: **Founder** and **Applicant**. Full capability matrix is defined in `PROJECT_BIBLE.md` Section 8 and `MASTER_CONTEXT.md` Section 5 and is not restated here.

---

## 8. System Workflow

```
                 ┌────────────────────┐
                 │      Register      │
                 └─────────┬──────────┘
                           │
                 ┌─────────▼──────────┐
                 │        Login       │
                 └─────────┬──────────┘
                           │
                 ┌─────────▼──────────┐
                 │  Complete Profile   │
                 │    + Add Skills     │
                 └─────────┬──────────┘
              ┌────────────┴────────────┐
              ▼                         ▼
     ┌─────────────────┐       ┌─────────────────┐
     │  Founder Track   │       │ Applicant Track │
     └────────┬─────────┘       └────────┬────────┘
              │                          │
     Post Startup Idea           Browse / Search Ideas
              │                          │
     Startup Published          View Startup Details
              │                          │
     Receive Applications              Apply
              │                          │
     Review Applicant           Application Stored
              │                          │
     Accept / Reject  ───────────► Founder Reviews
              │                          │
              ▼                          ▼
        Team Formation  ◄──────  Accepted → Team Member
```

This diagram is a direct architectural expansion of the workflow already fixed in the original project brief; no new workflow decisions have been introduced.

---

## 9. Module Design

| Module | Core Responsibility | Depends On |
|---|---|---|
| Auth | Registration, login, JWT issuance/validation | User |
| User | Core identity, role flags | — |
| Profile | Bio, links, display info | User |
| Skills | Skill catalog, tagging (user + startup) | User, Startup |
| Startup | Startup idea CRUD | User, Skills |
| Application | Apply/review/accept/reject | User, Startup |
| Dashboard | Aggregated read views | Startup, Application |
| Search | Filtering/query of Startup module | Startup, Skills |

Each module is self-contained on the backend (own Controller/Service/Repository/DTO/Entity) and mirrored by a feature folder on the frontend, per the package-by-feature decision in `PROJECT_BIBLE.md`.

---

## 10. System Architecture

FounderSphere follows a classic **three-tier monolithic architecture**:

```
┌───────────────────────────┐
│   Presentation Tier        │
│   React.js + Tailwind CSS  │
│   (SPA, consumes REST API) │
└──────────────┬─────────────┘
               │ HTTPS / JSON (REST)
┌──────────────▼─────────────┐
│   Application Tier          │
│   Spring Boot (MVC)         │
│   Controller → Service →    │
│   Repository layers         │
│   JWT filter for auth       │
└──────────────┬─────────────┘
               │ JDBC
┌──────────────▼─────────────┐
│   Data Tier                 │
│   MySQL (normalized, 3NF)   │
└─────────────────────────────┘
```

No message broker, no separate microservices, no distributed cache layer — deliberately excluded per the complexity-avoidance objective in `PROJECT_BIBLE.md`.

---

## 11. Frontend Architecture

- **Pattern:** Feature-folder SPA; each module (auth, profile, skills, startup, application, dashboard, search) owns its components, hooks, and API calls.
- **State Management:** React Context + Hooks for auth/session state; local component state for UI; no external state library (Redux, Zustand) introduced in MVP — deferred as a future decision if complexity grows.
- **Routing:** Client-side routing (React Router) with route guards for authenticated/role-specific pages.
- **API Layer:** Centralized Axios (or fetch) service per feature, attaching JWT from auth context to headers.
- **Styling:** Tailwind CSS utility classes exclusively; no component libraries mixed in for MVP to keep design system single-sourced.

---

## 12. Backend Architecture

- **Pattern:** Layered MVC per module — Controller (REST endpoints) → Service (business logic) → Repository (Spring Data JPA) → Entity (MySQL mapping).
- **DTO Boundary:** Entities are never returned directly from Controllers; every response is shaped by a response DTO, every write request validated via a request DTO.
- **Cross-Cutting Concerns:**
  - JWT authentication filter intercepts protected routes.
  - Global exception handler standardizes error responses across all modules.
  - Validation annotations (`@Valid`, Bean Validation) enforce request-level constraints before reaching the Service layer.
- **Module Independence:** Each module's Service may call another module's Service (e.g., Application Service calling Startup Service) but never reaches directly into another module's Repository — preserving encapsulation.

---

## 13. Database Architecture

High-level entity relationships (full attribute-level detail in `DATABASE_PLANNING.md`):

- `User` 1—1 `Profile`
- `User` M—N `Skill` (via `user_skills`)
- `User` (as Founder) 1—M `Startup`
- `Startup` M—N `Skill` (via `startup_skills`)
- `User` (as Applicant) 1—M `Application`
- `Startup` 1—M `Application`
- Accepted `Application` rows derive `TeamMember` visibility (no separate physical table required unless normalization analysis in `DATABASE_PLANNING.md` determines otherwise)

All tables 3NF-normalized, surrogate `id` primary keys, `created_at`/`updated_at` timestamps, per `PROJECT_BIBLE.md` Section 13.

---

## 14. Authentication Flow

```
1. User submits credentials → POST /api/v1/auth/login
2. Backend validates credentials against hashed password
3. Backend issues signed JWT (contains user id, roles-capability flags, expiry)
4. Frontend stores JWT (memory/secure storage) and attaches as
   Authorization: Bearer <token> on subsequent requests
5. Backend JWT filter validates token signature + expiry on every
   protected endpoint before request reaches Controller
6. On expiry, user is redirected to login (no refresh-token flow in MVP —
   refresh tokens are a documented future enhancement, not implemented now)
```

---

## 15. Folder Structure

Top-level structure fixed in `MASTER_CONTEXT.md` Section 3; full detailed breakdown reserved for `PROJECT_STRUCTURE.md` (Document 9) to avoid duplicating content across documents.

---

## 16. Deployment Strategy

- **MVP Deployment Target:** Single-server deployment — Spring Boot backend packaged as a runnable JAR, React frontend built to static assets and served either via the same origin (reverse proxy) or a separate static host.
- **Database:** Single MySQL instance, no read replicas or sharding at MVP scale.
- **Environment Config:** Externalized via Spring profiles (`application-dev.properties`, `application-prod.properties`) — no hardcoded credentials.
- **CI/CD:** Not required for MVP academic delivery; manual build/deploy is acceptable. Documented as a future enhancement if the project extends beyond academic scope.
- **Containerization:** Not included in MVP scope (avoids Docker/orchestration complexity per the complexity-avoidance objective) but the layered architecture does not preclude it later.

---

## 17. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Scope creep toward AI features before MVP is stable | Delays core delivery | Strict phase gating — AI explicitly deferred to Future Enhancements |
| Role ambiguity (dual-role users) causing inconsistent UI states | User confusion | Dashboard and navigation explicitly designed per active role context, detailed in `UI_UX_PLANNING.md` |
| Unbounded list queries (all startups, all applications) | Performance degradation | Pagination standard enforced at API level (`API_PLANNING.md`) |
| JWT without refresh tokens causing frequent re-login | UX friction | Acceptable tradeoff for MVP; refresh-token flow documented as future enhancement |
| Tight coupling between modules if Service-to-Repository boundary is violated | Reduced maintainability | Explicit architectural rule (Section 12) — Services never access another module's Repository directly |

---

## 18. Future Enhancements

Conceptually acknowledged, not designed in implementation detail:

- **AI Skill Matching** — would extend the Skills module with a scoring service consuming existing skill data; no schema changes to core tables anticipated.
- **AI Co-Founder Recommendation** — a new read-only recommendation service layered on top of existing User/Skill/Startup data.
- **AI Team Compatibility Score** — could attach to the Application module as an additional computed field on review.
- **AI Startup Idea Validation** — a new module consuming Startup data at creation time, non-blocking (advisory only).
- **Resume Analysis** — extension of the Profile module, likely requiring file storage (not in MVP scope).
- **AI Chat Assistant** — a new standalone module, isolated from core CRUD flows, communicating via its own service boundary.

The module-based, layered architecture defined above is specifically structured so each of these can be introduced as an additional module/service without modifying the core Auth, User, Startup, or Application modules.
