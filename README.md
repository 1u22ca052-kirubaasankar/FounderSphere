# FounderSphere - Startup Co-Founder & Team Collaboration Platform

FounderSphere is a web application designed to connect startup founders with skilled team members and co-founders. Entrepreneurs can publish startup ideas, showcase required skills, and manage applications, while prospective team members can showcase their professional skills, search opportunities, and submit applications.

> **Project Type**: MCA Major Project  
> **Backend Stack**: Java 21, Spring Boot 3.3, Spring Security, JWT, BCrypt, Spring Data JPA, Hibernate, Maven  
> **Frontend Stack**: React 18, Vite, JavaScript, React Router DOM, Axios, Context API, Bootstrap 5  
> **Database**: MySQL (`foundersphere` database)

---

## 🚀 Key Modules & Features

1. **Authentication Module**:
   - User registration with name, email, and password.
   - Secure login generating JWT tokens.
   - Password encryption using BCrypt (`PasswordEncoder`).
   - Protected REST APIs & React client-side protected routes.

2. **User Profile Module**:
   - View, create, and update detailed user profiles (phone, bio, education, college, experience, city, LinkedIn, GitHub, portfolio, profile picture URL).

3. **Skills Module**:
   - Pre-populated skills dictionary + User Skills management (Many-to-Many via `user_skills` table).
   - Users can dynamically add and remove skills from their profile.

4. **Startup Management Module**:
   - Founders can publish startup ideas with startup name, description, problem statement, proposed solution, required skills, team size, startup stage, category, location, and funding status.
   - Founders can create, update, and delete their own startups.
   - Authorization rules: Only startup founders can edit or delete their startups.

5. **Application Management Module**:
   - Users can submit applications with custom messages to startups.
   - Applicants can track application status (`PENDING`, `ACCEPTED`, `REJECTED`) and withdraw pending applications.
   - Founders can review received applications and Accept or Reject applicants.
   - Authorization rules: Founders cannot apply to their own startups. Duplicate applications are strictly prevented. Only startup owners can accept/reject applications. Only pending applications can be withdrawn.

6. **Dashboard Module**:
   - **Founder Dashboard**: Total Startups, Total Applicants, Pending Applications, Accepted Members.
   - **User Dashboard**: Applied Startups, Accepted Applications, Rejected Applications, Profile Completion %.
   - Statistics are computed dynamically from MySQL backend.

7. **Search Module**:
   - Backend multi-criteria search and filtering by Keyword/Name, Category, Required Skill, Location, and Stage.

---

## 🛠️ Project Structure

```
foundersphere/
├── backend/
│   ├── pom.xml
│   └── src/main/
│       ├── java/com/foundersphere/
│       │   ├── config/ (SecurityConfig, CorsConfig)
│       │   ├── security/ (JwtTokenProvider, JwtAuthenticationFilter, CustomUserDetailsService, UserPrincipal)
│       │   ├── entity/ (User, Profile, Skill, Startup, Application, ApplicationStatus)
│       │   ├── dto/ (AuthDTOs, ProfileDto, StartupDto, ApplicationDto, DashboardDto)
│       │   ├── repository/ (UserRepository, ProfileRepository, SkillRepository, StartupRepository, ApplicationRepository)
│       │   ├── service/ (AuthService, ProfileService, SkillService, StartupService, ApplicationService, DashboardService, SearchService)
│       │   ├── controller/ (AuthController, ProfileController, SkillController, StartupController, ApplicationController, DashboardController, SearchController)
│       │   └── exception/ (GlobalExceptionHandler, ResourceNotFoundException, BadRequestException, UnauthorizedException)
│       └── resources/
│           └── application.properties
├── frontend/
│   ├── package.json
│   ├── vite.config.js
│   ├── index.html
│   └── src/
│       ├── components/ (Navbar, Footer, ProtectedRoute, ApplicationBadge)
│       ├── context/ (AuthContext.jsx)
│       ├── services/ (api.js)
│       ├── pages/ (Home, Register, Login, Dashboard, Profile, EditProfile, BrowseStartups, StartupDetails, CreateStartup, EditStartup, MyStartups, Applications, Search, NotFound)
│       ├── routes/ (AppRoutes.jsx)
│       ├── App.jsx
│       └── main.jsx
├── schema.sql
└── README.md
```

---

## ⚙️ Setup & Execution Guide

### 1. Database Setup (MySQL)
Make sure MySQL server is running on `localhost:3306`. Execute `schema.sql` to initialize database:
```sql
mysql -u root < schema.sql
```
*(Database configuration can be modified in `backend/src/main/resources/application.properties`)*

### 2. Running the Backend (Spring Boot)
Open terminal in the `backend/` folder:
```bash
mvn spring-boot:run
```
The backend REST API server will run on `http://localhost:8080`.

### 3. Running the Frontend (React + Vite)
Open terminal in the `frontend/` folder:
```bash
npm install
npm run dev
```
The React frontend application will run on `http://localhost:5173`.

---

## 📡 REST API Summary

| Module | Method | Endpoint | Access | Description |
|---|---|---|---|---|
| **Auth** | POST | `/api/auth/register` | Public | Register new user |
| **Auth** | POST | `/api/auth/login` | Public | Login and receive JWT token |
| **Profile** | GET | `/api/profile` | Authenticated | Get logged-in user profile |
| **Profile** | PUT | `/api/profile` | Authenticated | Update user profile |
| **Skills** | GET | `/api/skills/all` | Public | List all available skills |
| **Skills** | GET | `/api/skills` | Authenticated | Get current user's skills |
| **Skills** | POST | `/api/skills` | Authenticated | Add skill to user |
| **Skills** | DELETE | `/api/skills/{id}` | Authenticated | Remove skill from user |
| **Startups**| GET | `/api/startups` | Public | Get all startups |
| **Startups**| GET | `/api/startups/{id}` | Public | Get startup by ID |
| **Startups**| GET | `/api/startups/my` | Authenticated | Get current user's startups |
| **Startups**| POST | `/api/startups` | Authenticated | Create new startup |
| **Startups**| PUT | `/api/startups/{id}` | Authenticated | Update startup (Founder only) |
| **Startups**| DELETE| `/api/startups/{id}` | Authenticated | Delete startup (Founder only) |
| **Applications**| POST| `/api/applications` | Authenticated | Apply to a startup |
| **Applications**| GET | `/api/applications` | Authenticated | View submitted & received applications |
| **Applications**| PUT | `/api/applications/{id}`| Authenticated | Accept/Reject application (Founder only) |
| **Applications**| DELETE|`/api/applications/{id}`| Authenticated | Withdraw application (Applicant only) |
| **Dashboard**| GET | `/api/dashboard` | Authenticated | Get user & founder dashboard stats |
| **Search** | GET | `/api/search` | Public | Search startups with query parameters |

---
*Created for MCA Major Project Demonstration.*
