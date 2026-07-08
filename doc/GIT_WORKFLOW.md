# GIT_WORKFLOW.md — FounderSphere

**Phase:** 0 — Planning
**Consistency Note:** Expands the summary already locked in `PROJECT_BIBLE.md` Section 14. No branch names, commit conventions, or folder placements introduced here contradict that section.

---

## 1. Branch Strategy

FounderSphere uses a simplified **Git Flow**-inspired model, scaled down appropriately for a solo/small-team academic project — full Git Flow's `release/` and `hotfix/` branch classes are omitted as unnecessary complexity at this scale, consistent with the project's general complexity-avoidance principle.

| Branch | Purpose | Lifetime |
|---|---|---|
| `main` | Always reflects production-ready, deployed (or deployable) code | Permanent |
| `develop` | Integration branch; all completed features merge here first | Permanent |
| `feature/<module>-<short-description>` | One branch per unit of work, scoped to a single module/phase task | Temporary — deleted after merge |

### 1.1 Feature Branch Naming

Format: `feature/<module>-<short-description>`, all lowercase, hyphen-separated.

Examples:
- `feature/auth-register-endpoint`
- `feature/startup-crud-controller`
- `feature/profile-ui-screen`
- `feature/application-accept-reject`

The `<module>` segment must match one of the module names already fixed in `SOFTWARE_ARCHITECTURE.md` Section 9 (`auth`, `user`, `profile`, `skills`, `startup`, `application`, `dashboard`, `search`) so that branch history stays traceable to the architecture document without ambiguity.

### 1.2 Merge Flow

```
feature/xyz  ──►  develop  ──►  main
```

- Feature branches merge into `develop` via pull request, not direct push.
- `develop` merges into `main` only at the completion of a Phase (per `DEVELOPMENT_ROADMAP.md`), representing a stable, demoable checkpoint.
- No direct commits to `main`.

---

## 2. Commit Naming Convention

Format: `type(module): short description`, imperative mood, lowercase description, no trailing period.

### 2.1 Allowed Types

| Type | Use For |
|---|---|
| `feat` | New feature or capability |
| `fix` | Bug fix |
| `docs` | Documentation-only changes (including updates to Phase 0 documents) |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `test` | Adding or updating tests (Postman collections, etc.) |
| `chore` | Tooling, config, dependency updates — no source logic change |

### 2.2 Examples

- `feat(auth): add jwt validation filter`
- `fix(application): prevent duplicate application submission`
- `docs(api-planning): add search endpoint documentation`
- `refactor(startup): extract skill mapping into service method`
- `test(profile): add postman cases for profile upsert`
- `chore(frontend): configure tailwind base theme`

### 2.3 Module Token in Commits

The `(module)` token mirrors the same module vocabulary used in branch naming (Section 1.1), keeping branch names, commit messages, and the module list in `SOFTWARE_ARCHITECTURE.md` fully aligned — a commit touching cross-module glue code (e.g., dashboard aggregating startup + application data) uses the module most central to the change, with the commit body (if needed) noting the secondary module touched.

---

## 3. Folder Organization (Version Control Scope)

The Git repository root mirrors the top-level structure already fixed in `MASTER_CONTEXT.md` Section 3 and detailed fully in `PROJECT_STRUCTURE.md`:

```
foundersphere/
├── frontend/
├── backend/
├── database/
└── docs/
```

- `docs/` holds every Phase 0 document (and any later-phase documents) and is committed under `docs` type commits.
- Build artifacts, `node_modules/`, and compiled backend output are excluded via `.gitignore` — never committed.
- Environment-specific files containing credentials (`application-prod.properties` populated values, `.env` populated values) are never committed; only `.env.example` / property templates with placeholder values are tracked.

---

## 4. Versioning

FounderSphere follows **Semantic Versioning (SemVer)** at the application level once Phase 1 begins: `MAJOR.MINOR.PATCH`.

| Segment | Increments When |
|---|---|
| MAJOR | A breaking change to the API contract fixed in `API_PLANNING.md` (not expected during MVP delivery, since the contract is locked) |
| MINOR | A new module/phase is completed and merged to `main` (e.g., completion of Phase 5 → Startup Ideas live) |
| PATCH | Bug fixes or non-breaking refinements within an already-completed phase |

- The application starts at `0.1.0` upon completion of Phase 1 (Project Setup) merging to `main`.
- Version `1.0.0` is reserved for the completed MVP at the end of Phase 10 (Deployment).
- Version tags are applied on `main` only, at each `develop` → `main` merge corresponding to a completed phase.

---

## 5. README Standards

Each of the three code areas (`frontend/`, `backend/`, `database/`) carries its own `README.md`; the repository root also carries a top-level `README.md`.

### 5.1 Root README (Required Sections)

1. Project name and one-paragraph description (drawn from `PROJECT_BIBLE.md` Section 1–2)
2. Technology stack table (matches `PROJECT_BIBLE.md` Section 6 exactly)
3. Folder structure overview (link to `PROJECT_STRUCTURE.md`)
4. Setup instructions (how to run frontend and backend locally)
5. Link to all `docs/` planning documents
6. Current development status (mirrors `MASTER_CONTEXT.md` Section 11, kept in sync at each phase completion)

### 5.2 Module-Level READMEs (`frontend/`, `backend/`, `database/`)

Each contains, at minimum:
1. Purpose of that area
2. How to install dependencies and run/build
3. Folder structure specific to that area, with a one-line description per top-level subfolder

### 5.3 Maintenance Rule

The root README's "Current development status" section must be updated in the same commit (or immediately following commit, `docs(readme): update status`) whenever a phase in `DEVELOPMENT_ROADMAP.md` is completed — this keeps the README from silently drifting out of sync with actual progress, mirroring the same discipline already required of `MASTER_CONTEXT.md`.

---

## 6. Alignment Confirmation

This workflow document introduces no new module names, folder paths, or naming conventions beyond what is already fixed in `PROJECT_BIBLE.md`, `MASTER_CONTEXT.md`, and `SOFTWARE_ARCHITECTURE.md` — it only specifies how those existing decisions are expressed in Git branch names, commit messages, and README structure.
