# UI_UX_PLANNING.md — FounderSphere

**Phase:** 0 — Planning
**Rule Compliance:** Conceptual design only. No React components, JSX, or implementation code. All screens described here map directly to the modules in `SOFTWARE_ARCHITECTURE.md` Section 9 and the APIs in `API_PLANNING.md`.

---

## 0. Design Principles (Apply Across All Screens)

- **Tailwind CSS utility-first**, no component library, per `PROJECT_BIBLE.md` Section 6 — visual consistency achieved through a shared, implicit design language (spacing scale, color palette, typography scale) rather than pre-built components.
- **Role-aware UI:** Since a single account can be Founder, Applicant, or both, navigation and dashboard content adapt to which capability flags (`isFounder`, `isApplicant`) are active — this directly mitigates the "Role ambiguity" risk flagged in `SOFTWARE_ARCHITECTURE.md` Section 17.
- **Minimal, uncluttered layouts:** Given the academic MVP scope, every screen favors clarity over density.
- **Consistent shell:** A persistent top navigation bar and (where relevant) a role-switch control appear on every authenticated screen.

---

## 1. Landing Page

| Aspect | Detail |
|---|---|
| Purpose | Introduce FounderSphere to unauthenticated visitors and drive registration/login |
| Components | Hero section (value proposition), brief "how it works" section (Founder path vs. Applicant path shown side by side), call-to-action buttons |
| Navigation | Links to Login and Register; no authenticated content accessible from here |
| Buttons | "Get Started" (→ Register), "Log In" (→ Login) |
| Forms | None |
| User Experience | First impression must clearly communicate the platform is for *collaboration*, not job-seeking — the "how it works" section explicitly separates the Founder journey and Applicant journey visually, echoing the workflow diagram in `SOFTWARE_ARCHITECTURE.md` Section 8 |

---

## 2. Register

| Aspect | Detail |
|---|---|
| Purpose | Create a new account (maps to API 1.1) |
| Components | Registration form, link to Login for existing users |
| Navigation | On success → redirect to a lightweight onboarding step (role selection) or directly to Dashboard |
| Buttons | "Create Account" (submit), "Already have an account? Log in" (link) |
| Forms | Fields: Full Name, Email, Password, Confirm Password. Client-side validation mirrors backend rules (required fields, email format, password minimum length) before submission |
| User Experience | Inline validation errors per field rather than a single generic error banner; password field includes a visibility toggle; no role selection forced at this step — role capabilities (`isFounder`/`isApplicant`) are set afterward via Settings or a first-run prompt, keeping registration itself fast |

---

## 3. Login

| Aspect | Detail |
|---|---|
| Purpose | Authenticate an existing user (maps to API 1.2) |
| Components | Login form, link to Register |
| Navigation | On success → Dashboard (role-aware, see Section 4) |
| Buttons | "Log In" (submit), "Don't have an account? Register" (link) |
| Forms | Fields: Email, Password |
| User Experience | Single, clear error state for invalid credentials (does not distinguish "wrong email" vs. "wrong password," to avoid leaking account existence); JWT stored client-side per the Authentication Flow in `SOFTWARE_ARCHITECTURE.md` Section 14 |

---

## 4. Dashboard

| Aspect | Detail |
|---|---|
| Purpose | Central hub after login; content adapts to active role capability (maps to APIs 7.1 / 7.2) |
| Components | Summary cards (e.g., startup count / application count), recent activity list, quick-action buttons; if a user has both capabilities, a segmented view or toggle presents Founder summary and Applicant summary as two clearly separated sections rather than merging them |
| Navigation | Primary hub — links out to Startup Listing, Applications, Profile, Settings; persistent nav bar present |
| Buttons | "Post a Startup Idea" (Founder view, → Create Startup), "Browse Startups" (Applicant view, → Startup Listing) |
| Forms | None directly; this screen is read/navigation-oriented |
| User Experience | This is the screen most exposed to the role-ambiguity risk noted in `SOFTWARE_ARCHITECTURE.md` — the design resolves it by never presenting a single undifferentiated feed, always labeling which role a given summary block belongs to |

---

## 5. Profile

| Aspect | Detail |
|---|---|
| Purpose | View/edit own profile and manage skills (maps to APIs 3.1, 3.2, 4.3, 4.4, 4.5); also used in read-only mode to view another user's public profile (API 3.3) |
| Components | Profile header (name, location), bio section, links section (LinkedIn/portfolio), skills tag list with add/remove controls |
| Navigation | Accessible from nav bar ("My Profile") and from any user's name/avatar elsewhere in the app (Applications list, Team Members list) |
| Buttons | "Edit Profile" (toggles form mode), "Save Changes", "Add Skill" (opens skill picker), "×" per skill tag (remove) |
| Forms | Bio (textarea), Location (text), LinkedIn URL (text), Portfolio URL (text); Skill picker is a searchable dropdown against the skill catalog (API 4.1), with an option to add a new skill (API 4.2) if not found |
| User Experience | Read-only mode by default when viewing your own profile, switching to edit mode explicitly, to avoid accidental edits; when viewing another user's profile, edit controls are entirely absent rather than disabled, to keep the distinction unambiguous |

---

## 6. Startup Listing

| Aspect | Detail |
|---|---|
| Purpose | Browse and search published startup ideas (maps to APIs 5.2, 8.1) |
| Components | Search bar, skill filter dropdown, paginated list of startup cards (title, founder name, required skills, posted date) |
| Navigation | Each card → Startup Details; search/filter state reflected in URL query params for shareable/bookmarkable searches |
| Buttons | "Search", "Clear Filters", pagination controls |
| Forms | Search input (keyword), Skill filter (single or multi-select against skill catalog) |
| User Experience | Empty state explicitly distinguishes "no startups match your filters" from "no startups exist yet," since the latter is more likely early in the platform's life and should encourage the user to check back later or post their own idea |

---

## 7. Startup Details

| Aspect | Detail |
|---|---|
| Purpose | View full detail of a single startup idea and apply (maps to APIs 5.3, 6.1); also serves as the owning Founder's management view for that startup |
| Components | Title, full description, founder profile summary (link to Profile), required skills list, status badge (`DRAFT`/`PUBLISHED`/`CLOSED`), application call-to-action (Applicant view) or management controls (Founder/owner view) |
| Navigation | Reached from Startup Listing, Search results, or Dashboard; owner view links to Applications screen filtered to this startup |
| Buttons | Applicant, non-owner view: "Apply to this Startup". Owner view: "Edit", "Change Status", "Delete", "View Applications", "View Team" |
| Forms | Application form appears inline or as a modal when "Apply" is clicked: optional Message field (maps to API 6.1 `message`) |
| User Experience | The screen renders differently depending on whether the viewer is the owning Founder, a non-owner Applicant who has already applied (shows current application status instead of the Apply button), or a non-owner Applicant who has not yet applied (shows the Apply button) — three distinct states, never conflated |

---

## 8. Create Startup

| Aspect | Detail |
|---|---|
| Purpose | Publish a new startup idea (maps to API 5.1); the same form, pre-filled, is reused for Edit (API 5.4) |
| Components | Form fields, live preview of the required-skills tag list as they're added |
| Navigation | Reached from Dashboard ("Post a Startup Idea") or Startup Listing; on success → Startup Details of the newly created idea |
| Buttons | "Publish", "Save as Draft" (sets `status = DRAFT` rather than `PUBLISHED`), "Cancel" |
| Forms | Title (text, required), Description (textarea, required), Required Skills (multi-select against skill catalog, min. one required) |
| User Experience | "Save as Draft" gives Founders a way to compose an idea without it being immediately visible in Search/Listing, directly leveraging the `status` field justified in `DATABASE_PLANNING.md` Section 3.5 |

---

## 9. Applications

| Aspect | Detail |
|---|---|
| Purpose | Founder view of applications received for a specific startup (API 6.2), and Applicant view of their own submitted applications across all startups (API 6.3) |
| Components | **Founder view:** list of applicant cards (name, skills, message, status) with Accept/Reject controls, filterable by status. **Applicant view:** list of the user's own applications (startup title, status, submitted date) |
| Navigation | Founder view reached from Startup Details ("View Applications"); Applicant view reached from Dashboard or nav bar ("My Applications") |
| Buttons | Founder view: "Accept", "Reject" per pending application. Applicant view: none actionable (status display only), each row links to the relevant Startup Details |
| Forms | None — status changes are single-action button clicks (maps to API 6.4), not form submissions |
| User Experience | Status is always shown as a clear colored badge (Pending / Accepted / Rejected); once an application is Accepted or Rejected, Accept/Reject buttons are replaced by a static status label — no re-toggling, consistent with the `CONFLICT` error defined for already-resolved applications in `API_PLANNING.md` Section 6.4 |

---

## 10. Team Members

| Aspect | Detail |
|---|---|
| Purpose | View the accepted team for a given startup (maps to API 5.7) |
| Components | List of team member cards (name, skills, accepted date), link to each member's profile |
| Navigation | Reached from Startup Details ("View Team"); visible to the owning Founder and, at minimum, to accepted team members themselves |
| Buttons | None beyond navigation to individual profiles |
| Forms | None — this is a read-only derived view, consistent with the "no separate `team_members` table" decision in `DATABASE_PLANNING.md` Section 1 |
| User Experience | Clearly labeled as "Team" rather than "Applications," even though the underlying data is the accepted subset of `applications`, so the distinction between the application workflow and the resulting team is visually and conceptually clear to the user |

---

## 11. Settings

| Aspect | Detail |
|---|---|
| Purpose | Manage account-level settings, primarily role capability toggles (maps to API 2.2) |
| Components | Account info summary (name, email — read-only here, edited via Profile instead where descriptive), role capability toggles ("I want to post startup ideas" / "I want to apply to startup ideas"), account actions |
| Navigation | Reached from nav bar/user menu |
| Buttons | "Save Changes", toggle switches for `isFounder` / `isApplicant` |
| Forms | Two boolean toggles; no free-text fields in MVP (password change / account deletion explicitly out of MVP scope unless later requested) |
| User Experience | Turning off a capability (e.g., disabling `isFounder`) does not delete existing data (startups remain, per the RESTRICT delete behavior in `DATABASE_PLANNING.md` Section 6) — the UI should surface a brief inline notice of this when a user disables a role that has existing associated data, so the non-destructive nature of the toggle is clear |

---

## 12. Screen-to-Module Cross-Reference

| Screen | Primary Module(s) | Primary API(s) |
|---|---|---|
| Landing Page | — | — |
| Register | Auth | 1.1 |
| Login | Auth | 1.2 |
| Dashboard | Dashboard | 7.1, 7.2 |
| Profile | Profile, Skills | 3.1, 3.2, 3.3, 4.3, 4.4, 4.5 |
| Startup Listing | Startup, Search | 5.2, 8.1 |
| Startup Details | Startup, Application | 5.3, 5.6, 6.1 |
| Create Startup | Startup | 5.1, 5.4 |
| Applications | Application | 6.2, 6.3, 6.4 |
| Team Members | Startup | 5.7 |
| Settings | User | 2.1, 2.2 |

This cross-reference confirms every screen maps to an already-documented API and module — no new backend surface is introduced by the UI design.
