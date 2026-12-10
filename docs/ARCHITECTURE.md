# E-COOP — Application Architecture

This document describes how the E-COOP Cooperative Training Management System is structured: its layers, the technology in each layer, how a request travels through the system, where the business rules are enforced, and how the system is secured and deployed.

> Documentation only. This file is not loaded by any page or script, so it does not change how the site runs.

---

## 1. Architectural style

E-COOP uses a **three-tier client–server architecture**. Each tier has one responsibility and talks only to the tier next to it:

| Tier | Responsibility | Technology | Location in the project |
|---|---|---|---|
| **Presentation Layer** | Shows the screens, collects input, validates forms in the browser | HTML pages, CSS (Bootstrap 5 + E-COOP design), vanilla JavaScript | `*.html`, `student/`, `company/`, `supervisor/`, `admin/`, `assets/`, `js/` |
| **Business (Application) Layer** | Authentication, sessions, permissions, business rules, reports, file handling | PHP 8 (PDO, sessions, `password_hash`) exposed as a JSON API | `api/`, `api/lib/` |
| **Data Layer** | Stores the data and protects its integrity with its own rules | MySQL / MariaDB | `database/ecoop.sql`, `storage/` (uploaded files) |

```mermaid
flowchart LR
    subgraph P["Presentation Layer (browser)"]
        H["HTML pages<br/>one file per screen"]
        J["JavaScript<br/>main.js + one file per role"]
    end
    subgraph B["Business (Application) Layer (PHP 8)"]
        S["state.php<br/>GET data"]
        A["action.php<br/>POST changes"]
        AU["auth.php<br/>login / register"]
        R["report.php<br/>tables + PDF"]
        U["upload.php / file.php"]
        L["lib/<br/>bootstrap, actions, state, reports"]
    end
    subgraph D["Data Layer"]
        DB[("MySQL / MariaDB<br/>22 tables")]
        FS[["storage/<br/>reports, CVs, avatars"]]
    end
    H --> J
    J -- "JSON over HTTP(S)" --> S & A & AU & R & U
    S & A & AU & R & U --> L
    L -- "PDO prepared statements" --> DB
    U --> FS
```

---

## 2. Presentation Layer

- **One HTML file per screen**, grouped by role: `student/`, `company/`, `supervisor/`, `admin/`, plus the public pages (`index.html`, `about.html`, `faq.html`, `contact.html`, `login.html`, `register.html`, `privacy.html`).
- **JavaScript** fills the pages with data from the API:
  - `js/main.js` — shared code: calls the API, builds the top bar, toasts and helpers.
  - `js/student.js`, `js/company.js`, `js/supervisor.js`, `js/admin.js` — one file per role.
  - `js/chat.js` (messages), `js/reports.js` (report tables, CSV export, print), `js/settings.js` (profile, photo, language, theme).
  - `js/lang.js` — English and Arabic texts; Arabic switches the page to right-to-left (`assets/css/rtl.css`).
- **Client-side validation** (e-mail format, phone number, GPA range, file type and size) gives the user fast feedback. It is a convenience only: every rule is checked again in the Business Layer.
- The browser never talks to the database directly. It only sends and receives JSON through the API.

## 3. Business (Application) Layer

### 3.1 API endpoints

| Endpoint | Method | Purpose |
|---|---|---|
| `api/state.php` | GET | Returns the signed-in user and the data that user is allowed to see |
| `api/auth.php` | POST | Login, logout, register |
| `api/action.php` | POST | Every change in the system (apply, accept, check-in, approve, evaluate, message …) |
| `api/report.php` | GET | The reports as a JSON table, or as an official PDF (`?format=pdf`) |
| `api/upload.php` | POST | Final report upload (PDF/DOCX, up to 10 MB) |
| `api/file.php` | GET | Opens a report or profile photo after a permission check |

### 3.2 Internal modules (`api/lib/`)

| File | Role |
|---|---|
| `bootstrap.php` | Loads settings, opens the PDO connection, starts the session, JSON output, central error handling |
| `actions.php` | One function per action (`act_apply`, `act_checkIn`, `act_appDecision`, `act_genCode` …), each mapped to a use case (UC) and business rule (BR) |
| `state.php` | Builds the data for each role (a student never receives the daily codes, a company never sees supervisor comments) |
| `reports.php`, `report_pdf.php` | Calculate the reports in PHP and lay them out as PDF with TCPDF (Arabic and English) |

### 3.3 Single entry point for changes

All changes go through `api/action.php`, which reads the `type` field and calls the matching `act_<type>` function. This keeps permission checks, auditing and error handling in one place instead of repeating them in many files.

## 4. Data Layer

The database is defined in a single script, `database/ecoop.sql`:

| Object | Count | Purpose |
|---|---|---|
| Tables | 22 | Users, students, companies, supervisors, admins, opportunities, applications, placements, daily codes, attendance, reports, evaluations, messages, notifications, audit log … |
| Foreign keys | 34 | Referential integrity between the tables |
| CHECK constraints | several | Value ranges (GPA 0–4, score 0–100, file size …) |
| Triggers | 13 | Business rules the database enforces itself (e.g. `trg_app_eligibility`, `trg_att_validate`, `trg_audit_no_update`) |
| Stored procedures | 2 | `sp_accept_application`, `sp_get_or_create_daily_code` |
| Views | 4 | `v_student_progress`, `v_placement_by_major`, `v_company_participation`, `v_supervisor_load` |
| Scheduled event | 1 | `ev_deactivate_daily_codes` — closes old daily codes |

Uploaded files (final reports, CVs, profile photos) are stored in `storage/`, outside the public web path. They are served only through `api/file.php` after checking that the user is allowed to open them.

## 5. How a request flows

Example: an academic supervisor approves a student's attendance.

```mermaid
sequenceDiagram
    actor Sup as Supervisor
    participant UI as Browser (supervisor.js)
    participant API as action.php
    participant BL as actions.php
    participant DB as MySQL
    Sup->>UI: Click "Approve"
    UI->>API: POST { "type": "attDecision", ... }
    API->>BL: run_action()
    BL->>BL: Check session role + ownership
    BL->>DB: UPDATE (prepared statement)
    DB->>DB: CHECK / UNIQUE / triggers
    DB-->>BL: Result
    BL->>DB: Write audit log entry
    BL-->>API: Fresh state for this user
    API-->>UI: JSON { ok: true, state }
    UI-->>Sup: Table updates + toast message
```

If a rule is broken in either PHP or MySQL, the API answers `{ "ok": false, "error": "…" }` and the page shows the message to the user.

## 6. Defense in depth: rules in two layers

Important business rules are enforced **both** in the Business Layer and in the Data Layer, so a bug in one layer cannot break the rule:

| Rule | Business Layer (PHP) | Data Layer (MySQL) |
|---|---|---|
| BR-08 one application per opportunity | `act_apply` | `UNIQUE (student_id, opportunity_id)` |
| BR-13 one daily code per placement per day | `random_int` (secure random) | `sp_get_or_create_daily_code`, `UNIQUE (placement_id, code_date)` |
| BR-14/15 valid code of your own placement | `act_checkIn` | trigger `trg_att_validate` |
| BR-16 one check-in per day | `act_checkIn` | `UNIQUE (student_id, daily_code_id)` |
| BR-17 PDF/DOCX ≤ 10 MB | `upload.php` (extension + file content) | `CHECK file_size_bytes` |
| BR-04 audit log cannot be edited | `audit()` on every action | triggers `trg_audit_no_update`, `trg_audit_no_delete` |

The full list is in the README under *Where the business rules live*.

## 7. Security

| Area | Measure |
|---|---|
| Passwords | Stored as hashes (`password_hash` / `password_verify`), never as plain text |
| Login | 5 wrong passwords lock the account for 15 minutes |
| Sessions | HTTP-only cookie, `SameSite=Lax`, session ID regenerated at login and logout |
| Authorization | Every endpoint checks the user's role and that the record belongs to them |
| SQL injection | All queries use PDO prepared statements (no emulated prepares) |
| Attendance codes | Generated with a secure random function; 5 wrong codes block check-in for 10 minutes; students never receive the codes |
| Files | Type checked by extension and content, size limited, stored outside the public folder |
| Private folders | `storage/`, `database/`, `api/lib/`, `api/config.php` are blocked (`.htaccess` for Apache, `router.php` for the PHP server) |
| Accountability | Every action is written to an audit log that cannot be edited or deleted |

## 8. Deployment

| Environment | How it runs |
|---|---|
| Local (Windows) | `START-E-COOP.bat` — starts MySQL from XAMPP and runs `php -S localhost:8000 router.php` |
| Local (Apache) | Folder in `C:\xampp\htdocs\coop55`, Apache + MySQL from the XAMPP Control Panel |
| Cloud server | Linux VM with a web server, PHP 8 and MySQL; a domain name pointing to the server's IP, and HTTPS with a free TLS certificate (Let's Encrypt) |

**Checklist before putting the system on a public server:**
1. Create the database once from the terminal (`php install.php --if-missing`), then **remove or rename `install.php`**, since it can reset the database from the browser.
2. Use a dedicated MySQL user with a strong password and put it in `api/config.php` (or the `ECOOP_DB_*` environment variables), not `root` without a password.
3. Enable HTTPS so passwords and session cookies are encrypted in transit.
4. Open only the needed ports (80/443) in the cloud firewall and on the server.
5. Change the demo passwords or remove the demo accounts if real data will be stored.

## 9. Why this architecture

- **Separation of concerns:** the design, the rules and the data can each change without rewriting the others.
- **Reliability:** rules enforced in two layers keep the data correct even if one layer has a bug.
- **Security:** the browser never reaches the database; every request passes authentication, authorization and validation first.
- **Simple to run:** one database script and standard tools (PHP + MySQL) that run on a student laptop or on a cloud server.
- **Scalability:** because the Business Layer returns plain JSON, it can later serve a mobile app using the same Business and Data layers.
