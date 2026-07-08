# API_PLANNING.md — FounderSphere

**Phase:** 0 — Planning
**Rule Compliance:** Documentation only — no controller/service code is included. All conventions below conform to `PROJECT_BIBLE.md` Section 12 (API Standards) and Section 9.5 (route naming).

---

## 0. Global Conventions (Apply to Every Endpoint Below)

- **Base path:** `/api/v1/`
- **Format:** JSON request/response bodies.
- **Auth header (where required):** `Authorization: Bearer <jwt>`
- **Standard success envelope:** HTTP status code + `data` payload.
- **Standard error envelope:** HTTP status code + `errorCode` + `message`.
- **Pagination (all list endpoints):** query params `page` (default `0`), `size` (default `10`); response includes `content`, `totalElements`, `totalPages`, `page`, `size`.
- **Common error codes referenced throughout:** `VALIDATION_ERROR` (400), `UNAUTHORIZED` (401), `FORBIDDEN` (403), `NOT_FOUND` (404), `CONFLICT` (409), `INTERNAL_ERROR` (500). Individual APIs below reference only the errors specifically relevant to them, in addition to these common possibilities.

---

## 1. Authentication APIs

### 1.1 Register

| Field | Value |
|---|---|
| Purpose | Create a new user account |
| Endpoint | `/api/v1/auth/register` |
| Method | `POST` |
| Auth Required | No |
| Request Fields | `fullName` (string, required), `email` (string, required, unique), `password` (string, required, min length enforced) |
| Response Fields | `id`, `fullName`, `email`, `createdAt` |
| Possible Errors | `VALIDATION_ERROR` (missing/invalid fields), `CONFLICT` (email already registered) |

### 1.2 Login

| Field | Value |
|---|---|
| Purpose | Authenticate a user and issue a JWT |
| Endpoint | `/api/v1/auth/login` |
| Method | `POST` |
| Auth Required | No |
| Request Fields | `email` (string, required), `password` (string, required) |
| Response Fields | `token` (JWT), `expiresAt`, `user` (`id`, `fullName`, `email`, `isFounder`, `isApplicant`) |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED` (invalid credentials) |

---

## 2. User APIs

### 2.1 Get Current User

| Field | Value |
|---|---|
| Purpose | Retrieve the authenticated user's core identity data |
| Endpoint | `/api/v1/users/me` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | None |
| Response Fields | `id`, `fullName`, `email`, `isFounder`, `isApplicant`, `createdAt` |
| Possible Errors | `UNAUTHORIZED` |

### 2.2 Update Current User

| Field | Value |
|---|---|
| Purpose | Update core identity fields, including toggling role capability flags |
| Endpoint | `/api/v1/users/me` |
| Method | `PATCH` |
| Auth Required | Yes |
| Request Fields | `fullName` (string, optional), `isFounder` (boolean, optional), `isApplicant` (boolean, optional) |
| Response Fields | Updated `id`, `fullName`, `email`, `isFounder`, `isApplicant`, `updatedAt` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED` |

---

## 3. Profile APIs

### 3.1 Get My Profile

| Field | Value |
|---|---|
| Purpose | Retrieve the authenticated user's own profile |
| Endpoint | `/api/v1/profiles/me` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | None |
| Response Fields | `id`, `userId`, `bio`, `location`, `linkedinUrl`, `portfolioUrl`, `updatedAt` |
| Possible Errors | `UNAUTHORIZED`, `NOT_FOUND` (profile not yet created) |

### 3.2 Create or Update My Profile

| Field | Value |
|---|---|
| Purpose | Create the profile on first save, update thereafter (upsert) |
| Endpoint | `/api/v1/profiles/me` |
| Method | `PUT` |
| Auth Required | Yes |
| Request Fields | `bio` (string, optional), `location` (string, optional), `linkedinUrl` (string, optional), `portfolioUrl` (string, optional) |
| Response Fields | `id`, `userId`, `bio`, `location`, `linkedinUrl`, `portfolioUrl`, `updatedAt` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED` |

### 3.3 Get Public Profile

| Field | Value |
|---|---|
| Purpose | View another user's public profile (e.g., an applicant reviewing a founder, or vice versa) |
| Endpoint | `/api/v1/profiles/{userId}` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Path: `userId` |
| Response Fields | `userId`, `fullName`, `bio`, `location`, `linkedinUrl`, `portfolioUrl`, `skills` (array) |
| Possible Errors | `UNAUTHORIZED`, `NOT_FOUND` |

---

## 4. Skills APIs

### 4.1 List / Search Skill Catalog

| Field | Value |
|---|---|
| Purpose | Retrieve the shared master list of skills, optionally filtered by name |
| Endpoint | `/api/v1/skills` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Query: `query` (string, optional), `page`, `size` |
| Response Fields | Paginated list of `id`, `name` |
| Possible Errors | `UNAUTHORIZED` |

### 4.2 Add New Skill to Catalog

| Field | Value |
|---|---|
| Purpose | Add a new skill to the shared catalog if it does not already exist |
| Endpoint | `/api/v1/skills` |
| Method | `POST` |
| Auth Required | Yes |
| Request Fields | `name` (string, required) |
| Response Fields | `id`, `name` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `CONFLICT` (skill name already exists) |

### 4.3 Get My Skills

| Field | Value |
|---|---|
| Purpose | Retrieve the authenticated user's tagged skills |
| Endpoint | `/api/v1/users/me/skills` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | None |
| Response Fields | Array of `{ id, skillId, skillName }` |
| Possible Errors | `UNAUTHORIZED` |

### 4.4 Add Skill to My Profile

| Field | Value |
|---|---|
| Purpose | Tag a catalog skill onto the authenticated user's profile |
| Endpoint | `/api/v1/users/me/skills` |
| Method | `POST` |
| Auth Required | Yes |
| Request Fields | `skillId` (numeric, required) |
| Response Fields | `id`, `skillId`, `skillName` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `NOT_FOUND` (skill does not exist), `CONFLICT` (already tagged) |

### 4.5 Remove Skill from My Profile

| Field | Value |
|---|---|
| Purpose | Untag a skill from the authenticated user's profile |
| Endpoint | `/api/v1/users/me/skills/{skillId}` |
| Method | `DELETE` |
| Auth Required | Yes |
| Request Fields | Path: `skillId` |
| Response Fields | None (204 No Content) |
| Possible Errors | `UNAUTHORIZED`, `NOT_FOUND` |

---

## 5. Startup APIs

### 5.1 Create Startup Idea

| Field | Value |
|---|---|
| Purpose | Publish a new startup idea (Founder capability required) |
| Endpoint | `/api/v1/startup-ideas` |
| Method | `POST` |
| Auth Required | Yes (requires `isFounder = true`) |
| Request Fields | `title` (string, required), `description` (string, required), `skillIds` (array of numeric, required, min 1) |
| Response Fields | `id`, `founderId`, `title`, `description`, `status`, `skills` (array), `createdAt` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `FORBIDDEN` (user lacks Founder capability) |

### 5.2 List / Browse Startup Ideas

| Field | Value |
|---|---|
| Purpose | Browse all published startup ideas |
| Endpoint | `/api/v1/startup-ideas` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Query: `page`, `size` (returns only `status = PUBLISHED` by default) |
| Response Fields | Paginated list of `id`, `title`, `founderName`, `skills` (array), `createdAt` |
| Possible Errors | `UNAUTHORIZED` |

### 5.3 Get Startup Details

| Field | Value |
|---|---|
| Purpose | View full details of a specific startup idea |
| Endpoint | `/api/v1/startup-ideas/{id}` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Path: `id` |
| Response Fields | `id`, `founderId`, `founderName`, `title`, `description`, `status`, `skills` (array), `createdAt`, `updatedAt` |
| Possible Errors | `UNAUTHORIZED`, `NOT_FOUND` |

### 5.4 Edit Startup Idea

| Field | Value |
|---|---|
| Purpose | Update title, description, or required skills of an owned startup idea |
| Endpoint | `/api/v1/startup-ideas/{id}` |
| Method | `PUT` |
| Auth Required | Yes (must be the owning Founder) |
| Request Fields | `title` (string, optional), `description` (string, optional), `skillIds` (array, optional) |
| Response Fields | Updated startup object (as 5.3) |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `FORBIDDEN` (not the owner), `NOT_FOUND` |

### 5.5 Delete Startup Idea

| Field | Value |
|---|---|
| Purpose | Permanently delete a startup idea owned by the authenticated user |
| Endpoint | `/api/v1/startup-ideas/{id}` |
| Method | `DELETE` |
| Auth Required | Yes (must be the owning Founder) |
| Request Fields | Path: `id` |
| Response Fields | None (204 No Content) |
| Possible Errors | `UNAUTHORIZED`, `FORBIDDEN`, `NOT_FOUND`, `CONFLICT` (existing applications reference this startup — API should recommend closing via 5.6 instead, per `DATABASE_PLANNING.md` Section 6) |

### 5.6 Update Startup Status

| Field | Value |
|---|---|
| Purpose | Publish, unpublish (draft), or close a startup idea without deleting it |
| Endpoint | `/api/v1/startup-ideas/{id}/status` |
| Method | `PATCH` |
| Auth Required | Yes (must be the owning Founder) |
| Request Fields | `status` (enum: `DRAFT`, `PUBLISHED`, `CLOSED`, required) |
| Response Fields | `id`, `status`, `updatedAt` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `FORBIDDEN`, `NOT_FOUND` |

### 5.7 Get Team Members

| Field | Value |
|---|---|
| Purpose | View the team formed for a startup (derived from accepted applications, per `DATABASE_PLANNING.md` Section 1) |
| Endpoint | `/api/v1/startup-ideas/{id}/team-members` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Path: `id` |
| Response Fields | Array of `{ applicantId, fullName, skills, acceptedAt }` |
| Possible Errors | `UNAUTHORIZED`, `NOT_FOUND` |

---

## 6. Application APIs

### 6.1 Apply to a Startup

| Field | Value |
|---|---|
| Purpose | Submit an application to a published startup idea |
| Endpoint | `/api/v1/startup-ideas/{id}/applications` |
| Method | `POST` |
| Auth Required | Yes (requires `isApplicant = true`) |
| Request Fields | Path: `id` (startup); Body: `message` (string, optional) |
| Response Fields | `id`, `startupId`, `applicantId`, `status`, `message`, `createdAt` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `FORBIDDEN` (user lacks Applicant capability, or startup not `PUBLISHED`), `NOT_FOUND`, `CONFLICT` (duplicate application — enforced at DB level per `DATABASE_PLANNING.md` Section 3.7) |

### 6.2 List Applications for a Startup (Founder View)

| Field | Value |
|---|---|
| Purpose | View all applications received for an owned startup idea |
| Endpoint | `/api/v1/startup-ideas/{id}/applications` |
| Method | `GET` |
| Auth Required | Yes (must be the owning Founder) |
| Request Fields | Path: `id`; Query: `status` (optional filter), `page`, `size` |
| Response Fields | Paginated list of `{ id, applicantId, applicantName, applicantSkills, status, message, createdAt }` |
| Possible Errors | `UNAUTHORIZED`, `FORBIDDEN`, `NOT_FOUND` |

### 6.3 List My Applications (Applicant View)

| Field | Value |
|---|---|
| Purpose | View all applications submitted by the authenticated user, with status |
| Endpoint | `/api/v1/applications/me` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Query: `status` (optional filter), `page`, `size` |
| Response Fields | Paginated list of `{ id, startupId, startupTitle, status, createdAt, updatedAt }` |
| Possible Errors | `UNAUTHORIZED` |

### 6.4 Update Application Status (Accept / Reject)

| Field | Value |
|---|---|
| Purpose | Founder accepts or rejects a received application |
| Endpoint | `/api/v1/applications/{id}/status` |
| Method | `PATCH` |
| Auth Required | Yes (must be the Founder owning the related startup) |
| Request Fields | Path: `id`; Body: `status` (enum: `ACCEPTED`, `REJECTED`, required) |
| Response Fields | `id`, `status`, `updatedAt` |
| Possible Errors | `VALIDATION_ERROR`, `UNAUTHORIZED`, `FORBIDDEN`, `NOT_FOUND`, `CONFLICT` (application already resolved) |

---

## 7. Dashboard APIs

### 7.1 Founder Dashboard

| Field | Value |
|---|---|
| Purpose | Aggregated summary view for a user acting as Founder |
| Endpoint | `/api/v1/dashboard/founder` |
| Method | `GET` |
| Auth Required | Yes (requires `isFounder = true`) |
| Request Fields | None |
| Response Fields | `startupCount`, `pendingApplicationCount`, `recentStartups` (array), `recentApplications` (array) |
| Possible Errors | `UNAUTHORIZED`, `FORBIDDEN` |

### 7.2 Applicant Dashboard

| Field | Value |
|---|---|
| Purpose | Aggregated summary view for a user acting as Applicant |
| Endpoint | `/api/v1/dashboard/applicant` |
| Method | `GET` |
| Auth Required | Yes (requires `isApplicant = true`) |
| Request Fields | None |
| Response Fields | `applicationCount`, `pendingCount`, `acceptedCount`, `recentApplications` (array) |
| Possible Errors | `UNAUTHORIZED`, `FORBIDDEN` |

---

## 8. Search APIs

### 8.1 Search Startup Ideas

| Field | Value |
|---|---|
| Purpose | Search/filter published startup ideas by keyword and/or required skill |
| Endpoint | `/api/v1/search/startup-ideas` |
| Method | `GET` |
| Auth Required | Yes |
| Request Fields | Query: `query` (string, optional — matches title/description), `skillId` (numeric, optional), `page`, `size` |
| Response Fields | Paginated list of `{ id, title, founderName, skills, createdAt }` (same shape as 5.2) |
| Possible Errors | `UNAUTHORIZED`, `VALIDATION_ERROR` (invalid `skillId`) |

---

## 9. API Summary Table (Quick Reference)

| Module | Endpoint | Method | Auth |
|---|---|---|---|
| Auth | `/api/v1/auth/register` | POST | No |
| Auth | `/api/v1/auth/login` | POST | No |
| User | `/api/v1/users/me` | GET | Yes |
| User | `/api/v1/users/me` | PATCH | Yes |
| Profile | `/api/v1/profiles/me` | GET | Yes |
| Profile | `/api/v1/profiles/me` | PUT | Yes |
| Profile | `/api/v1/profiles/{userId}` | GET | Yes |
| Skills | `/api/v1/skills` | GET | Yes |
| Skills | `/api/v1/skills` | POST | Yes |
| Skills | `/api/v1/users/me/skills` | GET | Yes |
| Skills | `/api/v1/users/me/skills` | POST | Yes |
| Skills | `/api/v1/users/me/skills/{skillId}` | DELETE | Yes |
| Startup | `/api/v1/startup-ideas` | POST | Yes |
| Startup | `/api/v1/startup-ideas` | GET | Yes |
| Startup | `/api/v1/startup-ideas/{id}` | GET | Yes |
| Startup | `/api/v1/startup-ideas/{id}` | PUT | Yes |
| Startup | `/api/v1/startup-ideas/{id}` | DELETE | Yes |
| Startup | `/api/v1/startup-ideas/{id}/status` | PATCH | Yes |
| Startup | `/api/v1/startup-ideas/{id}/team-members` | GET | Yes |
| Application | `/api/v1/startup-ideas/{id}/applications` | POST | Yes |
| Application | `/api/v1/startup-ideas/{id}/applications` | GET | Yes |
| Application | `/api/v1/applications/me` | GET | Yes |
| Application | `/api/v1/applications/{id}/status` | PATCH | Yes |
| Dashboard | `/api/v1/dashboard/founder` | GET | Yes |
| Dashboard | `/api/v1/dashboard/applicant` | GET | Yes |
| Search | `/api/v1/search/startup-ideas` | GET | Yes |

This summary table is the canonical reference for `MASTER_CONTEXT.md` Section 7 going forward; if `MASTER_CONTEXT.md` is regenerated in a later phase, it should point here rather than restate this list.
