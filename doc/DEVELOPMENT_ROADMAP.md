# DEVELOPMENT_ROADMAP.md — FounderSphere

**Phase:** 0 — Planning
**Rule Compliance:** Planning document only. No phase beyond Phase 0 may begin until Phase 0 is explicitly declared complete by the Project Owner. This roadmap reflects, and does not alter, the modules (`SOFTWARE_ARCHITECTURE.md` Section 9), tables (`DATABASE_PLANNING.md`), APIs (`API_PLANNING.md`), and screens (`UI_UX_PLANNING.md`) already fixed.

---

## Phase 0 — Planning

| Aspect | Detail |
|---|---|
| Objectives | Produce a complete, consistent architectural blueprint before any implementation begins |
| Deliverables | `PROJECT_BIBLE.md`, `MASTER_CONTEXT.md`, `SOFTWARE_ARCHITECTURE.md`, `DATABASE_PLANNING.md`, `API_PLANNING.md`, `UI_UX_PLANNING.md`, `DEVELOPMENT_ROADMAP.md` (this document), `GIT_WORKFLOW.md`, `PROJECT_STRUCTURE.md` |
| Dependencies | None (starting point) |
| Expected Outcome | A locked set of architectural decisions that every later phase implements without redesigning |

---

## Phase 1 — Project Setup

| Aspect | Detail |
|---|---|
| Objectives | Initialize the physical repository structure, base tooling, and empty scaffolding for both frontend and backend, matching `PROJECT_STRUCTURE.md` exactly |
| Deliverables | GitHub repository initialized with branch structure (`GIT_WORKFLOW.md`); Spring Boot project scaffolded with package-by-feature folders (empty, no logic); React project scaffolded with Tailwind configured and feature-folder structure created (empty, no components); base configuration files (`application-dev.properties`, `.env` equivalents) with placeholders only |
| Dependencies | Phase 0 complete (`PROJECT_STRUCTURE.md`, `PROJECT_BIBLE.md` finalized) |
| Expected Outcome | A running-but-empty application: backend starts and responds to a health check, frontend builds and renders a placeholder shell — no business logic yet |

---

## Phase 2 — Authentication

| Aspect | Detail |
|---|---|
| Objectives | Implement registration and login end-to-end, establishing the JWT flow all later phases depend on |
| Deliverables | `users` table implemented per `DATABASE_PLANNING.md` Section 3.1; Auth module (Controller/Service/Repository/DTOs) implementing APIs 1.1–1.2 from `API_PLANNING.md`; JWT issuance and validation filter per `SOFTWARE_ARCHITECTURE.md` Section 14; frontend Register and Login screens per `UI_UX_PLANNING.md` Sections 2–3; auth state management (React Context) |
| Dependencies | Phase 1 complete |
| Expected Outcome | A user can register, log in, receive a JWT, and access protected routes; unauthenticated access to protected endpoints correctly returns `401 UNAUTHORIZED` |

---

## Phase 3 — Profile

| Aspect | Detail |
|---|---|
| Objectives | Allow users to build out their profile information |
| Deliverables | `profiles` table (`DATABASE_PLANNING.md` Section 3.2); Profile module implementing APIs 2.1, 2.2, 3.1–3.3; frontend Profile screen (`UI_UX_PLANNING.md` Section 5) including read-only public view |
| Dependencies | Phase 2 complete (requires authenticated user context) |
| Expected Outcome | A logged-in user can view, create, and edit their own profile, and view another user's public profile |

---

## Phase 4 — Skills

| Aspect | Detail |
|---|---|
| Objectives | Implement the shared skill catalog and per-user skill tagging |
| Deliverables | `skills` and `user_skills` tables (`DATABASE_PLANNING.md` Sections 3.3–3.4); Skills module implementing APIs 4.1–4.5; frontend skill tag list and skill picker integrated into the Profile screen |
| Dependencies | Phase 3 complete (skills attach to an existing profile-bearing user) |
| Expected Outcome | A user can search the skill catalog, add a new skill if missing, tag skills to their own profile, and remove them |

---

## Phase 5 — Startup Ideas

| Aspect | Detail |
|---|---|
| Objectives | Implement startup idea creation, management, and public browsing |
| Deliverables | `startups` and `startup_skills` tables (`DATABASE_PLANNING.md` Sections 3.5–3.6); Startup module implementing APIs 5.1–5.7; frontend Startup Listing, Startup Details, and Create Startup screens (`UI_UX_PLANNING.md` Sections 6–8) |
| Dependencies | Phase 4 complete (startups reference the skill catalog) |
| Expected Outcome | A Founder-capable user can publish, edit, close, and delete startup ideas; any authenticated user can browse and view published startup details |

---

## Phase 6 — Applications

| Aspect | Detail |
|---|---|
| Objectives | Implement the full application lifecycle: apply, review, accept/reject, and derived team membership |
| Deliverables | `applications` table (`DATABASE_PLANNING.md` Section 3.7); Application module implementing APIs 6.1–6.4 and 5.7 (Team Members); frontend Applications screen (both Founder and Applicant views) and Team Members screen (`UI_UX_PLANNING.md` Sections 9–10) |
| Dependencies | Phase 5 complete (applications reference existing startups) |
| Expected Outcome | An Applicant-capable user can apply to a startup exactly once; a Founder can view, accept, or reject applications; accepted applicants appear in the Team Members view |

---

## Phase 7 — Dashboard

| Aspect | Detail |
|---|---|
| Objectives | Build the aggregated, role-aware landing view for authenticated users |
| Deliverables | Dashboard module implementing APIs 7.1–7.2 (read-only aggregation queries over Startup and Application data); frontend Dashboard screen (`UI_UX_PLANNING.md` Section 4) with role-segmented summaries |
| Dependencies | Phase 6 complete (dashboard aggregates startup and application data) |
| Expected Outcome | On login, a user sees a summary appropriate to their active capabilities (Founder summary, Applicant summary, or both, clearly separated) |

---

## Phase 8 — Search

| Aspect | Detail |
|---|---|
| Objectives | Implement keyword and skill-based search/filtering over published startup ideas |
| Deliverables | Search module implementing API 8.1; frontend search bar and skill filter integrated into the Startup Listing screen (`UI_UX_PLANNING.md` Section 6), including query-param-reflected search state |
| Dependencies | Phase 5 complete (search operates over existing startup data) |
| Expected Outcome | A user can search startups by keyword and/or required skill, with paginated, filtered results |

---

## Phase 9 — Testing

| Aspect | Detail |
|---|---|
| Objectives | Validate all implemented functional requirements (`SOFTWARE_ARCHITECTURE.md` Section 5) against the actual system |
| Deliverables | Postman collection covering every endpoint in `API_PLANNING.md` Section 9, including both success and documented error cases (validation errors, unauthorized access, forbidden role actions, not-found, conflict scenarios such as duplicate applications); manual UI walkthrough of every screen in `UI_UX_PLANNING.md` against its documented user experience notes |
| Dependencies | Phases 1–8 complete |
| Expected Outcome | Every functional requirement FR-01 through FR-16 is demonstrably satisfied; every documented API error case is confirmed to behave as specified |

---

## Phase 10 — Deployment

| Aspect | Detail |
|---|---|
| Objectives | Deploy the completed MVP per the strategy fixed in `SOFTWARE_ARCHITECTURE.md` Section 16 |
| Deliverables | Backend packaged as a runnable JAR with production Spring profile; frontend built to static assets; single-server deployment with MySQL instance provisioned; environment configuration externalized (no hardcoded credentials) |
| Dependencies | Phase 9 complete (testing passed) |
| Expected Outcome | A publicly accessible, functioning FounderSphere MVP satisfying all objectives defined in `PROJECT_BIBLE.md` Section 4 |

---

## Roadmap Dependency Chain (Summary)

```
Phase 0 (Planning)
   │
Phase 1 (Project Setup)
   │
Phase 2 (Authentication)
   │
Phase 3 (Profile)
   │
Phase 4 (Skills)
   │
Phase 5 (Startup Ideas) ──┬──► Phase 8 (Search)
   │                      │
Phase 6 (Applications)    │
   │                      │
Phase 7 (Dashboard) ◄─────┘
   │
Phase 9 (Testing)
   │
Phase 10 (Deployment)
```

Phases 5 and 8 both depend only on Phase 5's data existing; Search (Phase 8) can be developed in parallel with Phase 6/7 if desired, since it has no dependency on the Application or Dashboard modules — but Testing (Phase 9) requires all preceding phases complete regardless of build order.

---

## Governing Rule

No phase beyond the current one may be started out of order without an explicit instruction to do so, and no phase may introduce a module, table, endpoint, or screen not already defined in the Phase 0 documents. If implementation reveals a genuine gap in the Phase 0 design, the correct action is to raise it explicitly and update the relevant Phase 0 document — not to improvise a silent deviation during implementation.
