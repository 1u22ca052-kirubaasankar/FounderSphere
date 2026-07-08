# DATABASE_PLANNING.md — FounderSphere

**Phase:** 0 — Planning
**Rule Compliance:** No SQL is generated in this document, per project rules. This is a structural design document only. Naming conventions follow `PROJECT_BIBLE.md` Section 9.4 (snake_case, plural table names, `id` surrogate primary keys, `<table_singular>_id` foreign keys).

---

## 1. Database Design Philosophy

The schema is designed to 3rd Normal Form (3NF) as a baseline, favoring correctness and low redundancy over premature optimization, since MVP scale does not justify denormalization. Every table carries a surrogate `id` primary key rather than a natural key, and every core entity carries `created_at` and `updated_at` timestamps for auditability, consistent with `PROJECT_BIBLE.md` Section 13.

A deliberate design decision made here: **there is no separate `team_members` table.** Team membership is a derived state — an `Application` row with status `ACCEPTED` *is* the team membership record. Introducing a second table to represent the same fact would violate normalization by duplicating a status already captured on `Application`. Team member views (as referenced in the UI/API) are read queries filtered on `applications.status = ACCEPTED`, not a distinct physical table. This decision is locked for the MVP; it may be revisited only if a future requirement demands team-member-specific attributes that do not belong on `Application` (e.g., a join date distinct from acceptance date, or a role title within the team).

---

## 2. Table Inventory

| Table | Purpose |
|---|---|
| `users` | Core account identity and credentials |
| `profiles` | Extended profile information, 1:1 with `users` |
| `skills` | Master catalog of skill names |
| `user_skills` | Join table: skills held by a user |
| `startups` | Startup ideas published by Founders |
| `startup_skills` | Join table: skills required by a startup |
| `applications` | Applicant-to-startup applications and their status |

---

## 3. Table Definitions

### 3.1 `users`

Core identity table. Every account — regardless of which role capabilities it exercises — has exactly one row here.

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `full_name` | Text | Not Null | |
| `email` | Text | Not Null, Unique | Used for login |
| `password_hash` | Text | Not Null | Never stores plaintext |
| `is_founder` | Boolean | Not Null, Default: false | Capability flag, not exclusive role |
| `is_applicant` | Boolean | Not Null, Default: false | Capability flag, not exclusive role |
| `created_at` | Timestamp | Not Null | |
| `updated_at` | Timestamp | Not Null | |

**Design note:** Role is modeled as two independent boolean capability flags rather than a single `role` enum column, because the project brief explicitly requires a single user to perform both roles simultaneously. An enum would force exclusivity; booleans allow both, one, or (transiently, before onboarding) neither.

---

### 3.2 `profiles`

Extended, optional-at-registration information about a user. Separated from `users` to keep the core identity table lean and to isolate frequently-edited descriptive data from rarely-edited credential data.

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `user_id` | Surrogate numeric | Foreign Key → `users.id`, Unique, Not Null | Enforces 1:1 |
| `bio` | Text | Nullable | |
| `location` | Text | Nullable | |
| `linkedin_url` | Text | Nullable | |
| `portfolio_url` | Text | Nullable | |
| `created_at` | Timestamp | Not Null | |
| `updated_at` | Timestamp | Not Null | |

**Relationship:** One `users` row ↔ exactly one `profiles` row. Enforced via a Unique constraint on `profiles.user_id`.

---

### 3.3 `skills`

Master catalog of distinct skill names, shared across the platform so that "React" typed by one user matches "React" tagged by a startup rather than existing as free-text duplicates.

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `name` | Text | Not Null, Unique | e.g., "React", "UI/UX Design" |
| `created_at` | Timestamp | Not Null | |

**Design note:** A shared master catalog (rather than free-text fields on `user_skills`/`startup_skills`) is chosen deliberately so that Search and future AI Skill Matching (Future Enhancement) can operate on a controlled vocabulary rather than fuzzy-matching arbitrary strings.

---

### 3.4 `user_skills` (Join Table)

Represents the many-to-many relationship between users and the skills they hold.

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `user_id` | Surrogate numeric | Foreign Key → `users.id`, Not Null | |
| `skill_id` | Surrogate numeric | Foreign Key → `skills.id`, Not Null | |
| `created_at` | Timestamp | Not Null | |

**Constraint:** Composite Unique constraint on (`user_id`, `skill_id`) to prevent a user from tagging the same skill twice.

---

### 3.5 `startups`

Startup ideas published by a Founder.

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `founder_id` | Surrogate numeric | Foreign Key → `users.id`, Not Null | The publishing user |
| `title` | Text | Not Null | |
| `description` | Long Text | Not Null | |
| `status` | Enumerated Text | Not Null, Default: `PUBLISHED` | Values: `DRAFT`, `PUBLISHED`, `CLOSED` |
| `created_at` | Timestamp | Not Null | |
| `updated_at` | Timestamp | Not Null | |

**Design note:** `status` is included (not present as an explicit field in the original brief) to allow a Founder to unpublish/close a startup without deleting historical application data — deletion of a `startups` row would cascade complications into `applications`. This is a minimal, justified addition consistent with the "Edit/Delete Startup" capability already specified; deletion remains supported, but `CLOSED` status is the recommended soft-stop to preserve application history. This addition does not alter any previously locked decision — it is a new attribute, not a schema restructure.

---

### 3.6 `startup_skills` (Join Table)

Represents the many-to-many relationship between startups and the skills they require.

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `startup_id` | Surrogate numeric | Foreign Key → `startups.id`, Not Null | |
| `skill_id` | Surrogate numeric | Foreign Key → `skills.id`, Not Null | |
| `created_at` | Timestamp | Not Null | |

**Constraint:** Composite Unique constraint on (`startup_id`, `skill_id`).

---

### 3.7 `applications`

Represents an Applicant's application to a specific startup, and doubles as the team-membership record once accepted (see Section 1).

| Attribute | Type Category | Constraints | Notes |
|---|---|---|---|
| `id` | Surrogate numeric | Primary Key, Auto-increment | |
| `startup_id` | Surrogate numeric | Foreign Key → `startups.id`, Not Null | |
| `applicant_id` | Surrogate numeric | Foreign Key → `users.id`, Not Null | The applying user |
| `status` | Enumerated Text | Not Null, Default: `PENDING` | Values: `PENDING`, `ACCEPTED`, `REJECTED` |
| `message` | Text | Nullable | Optional note from applicant at time of applying |
| `created_at` | Timestamp | Not Null | Application submission time |
| `updated_at` | Timestamp | Not Null | Last status change time (functions as acceptance date when status = `ACCEPTED`) |

**Constraint:** Composite Unique constraint on (`startup_id`, `applicant_id`) — enforces FR-10 ("System shall prevent duplicate applications by the same user to the same startup") at the database level, not only in application logic.

---

## 4. Relationships Summary

| Relationship | Cardinality | Enforced By |
|---|---|---|
| `users` — `profiles` | 1 : 1 | Unique FK `profiles.user_id` |
| `users` — `skills` | M : N | `user_skills` join table |
| `users` (Founder) — `startups` | 1 : M | FK `startups.founder_id` |
| `startups` — `skills` | M : N | `startup_skills` join table |
| `users` (Applicant) — `applications` | 1 : M | FK `applications.applicant_id` |
| `startups` — `applications` | 1 : M | FK `applications.startup_id` |

---

## 5. Primary Keys

Every table uses a single-column surrogate primary key named `id` (auto-incrementing numeric), per `PROJECT_BIBLE.md` Section 13. No table uses a composite or natural primary key, including join tables — join tables use their own surrogate `id` plus a composite Unique constraint, which keeps the pattern consistent across all tables and simplifies future ORM (JPA) entity mapping.

---

## 6. Foreign Keys

| Table | Foreign Key | References | On Delete (Recommended) |
|---|---|---|---|
| `profiles` | `user_id` | `users.id` | CASCADE (profile has no meaning without user) |
| `user_skills` | `user_id` | `users.id` | CASCADE |
| `user_skills` | `skill_id` | `skills.id` | RESTRICT (prevent deleting a skill in active use) |
| `startups` | `founder_id` | `users.id` | RESTRICT (prevent deleting a user with active startups; require reassignment or startup closure first) |
| `startup_skills` | `startup_id` | `startups.id` | CASCADE |
| `startup_skills` | `skill_id` | `skills.id` | RESTRICT |
| `applications` | `startup_id` | `startups.id` | RESTRICT (preserve application history; use `startups.status = CLOSED` instead of deletion) |
| `applications` | `applicant_id` | `users.id` | RESTRICT (preserve application history) |

**Rationale:** CASCADE is used only where the child row is meaningless without the parent (a profile without a user, a join-table row without its owning entity). RESTRICT is used wherever deleting the parent would silently destroy historically significant records (applications, startups-with-history) — this reinforces the hard-delete standard from `PROJECT_BIBLE.md` while still protecting data integrity; a Founder wishing to remove a startup with existing applications must be guided (at the application logic level, detailed in `API_PLANNING.md`) toward closing rather than deleting.

---

## 7. Constraints Summary

| Constraint Type | Location |
|---|---|
| Unique | `users.email`; `skills.name`; `profiles.user_id`; composite (`user_id`,`skill_id`) on `user_skills`; composite (`startup_id`,`skill_id`) on `startup_skills`; composite (`startup_id`,`applicant_id`) on `applications` |
| Not Null | All foreign keys; all `created_at`/`updated_at`; `users.full_name`, `users.email`, `users.password_hash`; `startups.title`, `startups.description`; `skills.name` |
| Default | `users.is_founder` / `users.is_applicant` default `false`; `startups.status` default `PUBLISHED`; `applications.status` default `PENDING` |
| Enumerated Values | `startups.status` ∈ {`DRAFT`, `PUBLISHED`, `CLOSED`}; `applications.status` ∈ {`PENDING`, `ACCEPTED`, `REJECTED`} |

---

## 8. Normalization Analysis

- **1NF:** All attributes are atomic (no multi-valued fields — skills, being multi-valued per user/startup, are correctly extracted into join tables rather than stored as delimited strings).
- **2NF:** All non-key attributes are fully dependent on the whole primary key; since every table uses a single-column surrogate key, partial dependency is structurally impossible.
- **3NF:** No transitive dependencies identified. For example, `applications.status` depends only on the application itself, not on attributes of `startups` or `users`; skill names live only in `skills`, referenced by ID everywhere else, avoiding duplication of skill-name strings across `user_skills` and `startup_skills`.

**Conclusion:** The schema satisfies 3NF as required by `PROJECT_BIBLE.md` Section 13, with one documented, justified denormalization-adjacent decision: using `applications.status = ACCEPTED` to represent team membership rather than a redundant `team_members` table (Section 1). This is not a normalization violation — it avoids one, since a separate table would duplicate a fact already fully determined by `applications.status`.

---

## 9. Future Scalability Considerations

- **Skill catalog growth:** `skills` as a shared master table allows future AI Skill Matching to operate on a bounded vocabulary; if free-text skill entry is ever introduced, a moderation/merge step would be needed to prevent catalog fragmentation.
- **Application volume:** `applications` is the highest-write-volume table; composite unique constraint and FK indexes on `startup_id`/`applicant_id` are essential from day one, not an afterthought, to keep Search/Dashboard queries performant as data grows.
- **Team member queries:** Since team membership is derived (Section 1), a future scalability step — if read load on this derived query becomes significant — would be to introduce a materialized/denormalized `team_members` read table populated by a trigger or application-level event when `applications.status` transitions to `ACCEPTED`. This is explicitly a *future* optimization, not a Phase 0 design change.
- **AI Enhancements:** Because `skills` is already a normalized, ID-referenced entity, AI Skill Matching and AI Co-Founder Recommendation can be built as read-only services querying existing tables — no schema migration anticipated for those two Future Enhancements. AI Team Compatibility Score would likely require a new `compatibility_scores` table (application-scoped), and Resume Analysis would require a new file-reference table — both additive, non-breaking changes to this schema.
- **Multi-role scale:** The boolean-flag approach on `users` (Section 3.1) scales cleanly if a third capability (e.g., "Mentor") were ever introduced — an additional boolean column, not a restructuring of the identity model.

---

## 10. Alignment Confirmation

This schema directly supports every capability listed in `PROJECT_BIBLE.md` Section 8 (User Roles) and every functional requirement in `SOFTWARE_ARCHITECTURE.md` Section 5, with no capability requiring a table or attribute not defined above. No naming, typing, or structural decision in this document contradicts `PROJECT_BIBLE.md` or `MASTER_CONTEXT.md`.
