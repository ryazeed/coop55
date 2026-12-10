# E-COOP — Database Guide

The Data Layer of E-COOP is a single MySQL / MariaDB database named `ecoop`, created from one script: `database/ecoop.sql`. The numbered ERD is in `docs/ERD.png` and `docs/ERD.pdf`.

> Documentation only. This file is not loaded by any page or script.

---

## 1. Summary

| Object | Count |
|---|---|
| Tables | 22 |
| Foreign keys | 34 |
| Triggers | 13 |
| Stored procedures | 2 |
| Views | 4 |
| Scheduled events | 1 |

- Engine: **InnoDB** (needed for foreign keys and transactions)
- Character set: **utf8mb4** (Arabic and English text)
- Time zone: **+03:00** (Asia/Riyadh)
- Works on XAMPP (MariaDB 10.4+) and MySQL 8

**Warning:** running `ecoop.sql` (or `install.php`) **drops and re-creates** the whole `ecoop` database with the demo data.

---

## 2. Tables

### Users and roles
| Table | Purpose |
|---|---|
| `users` | Every account: name, e-mail, password hash, role, status (Active / Suspended), failed-login counter and lockout time |
| `students` | Student profile: major, GPA, CV, academic supervisor, current placement, wrong-code counter |
| `companies` | Company profile and approval status |
| `academic_supervisors` | Supervisor profile, department and maximum student load |
| `admins` | COOP office accounts |
| `majors` | Lookup list of majors (Arabic and English names) |

`users` is the supertype; each user has exactly one profile, in the table that matches `users.role` (BR-01).

### Training cycle
| Table | Purpose |
|---|---|
| `coop_opportunities` | Opportunities posted by companies: title, capacity, minimum GPA, status |
| `opportunity_majors` | Which majors each opportunity accepts (M:N) |
| `applications` | Student applications and their status |
| `training_placements` | An accepted student at a company, with start and end dates |
| `daily_codes` | One 6-digit attendance code per placement per day |
| `attendance_records` | Each check-in and its approval status |
| `final_reports` | One final report file per student and its review status |
| `evaluations` | Company and academic evaluations (score 0–100) |

### Communication and security
| Table | Purpose |
|---|---|
| `notifications` | In-app notifications |
| `notification_preferences` | Each user's notification settings (FR-26) |
| `conversations`, `conversation_members`, `messages` | The chat between users |
| `contact_messages` | Messages from the public "Contact us" page |
| `audit_logs` | Every action, by whom and when — append-only (BR-04) |
| `password_reset_tokens` | Single-use reset links, valid 30 minutes |

---

## 3. Triggers (rules enforced by the database itself)

| Trigger | Table | Rule |
|---|---|---|
| `trg_audit_no_update` | `audit_logs` | The audit log cannot be edited |
| `trg_audit_no_delete` | `audit_logs` | The audit log cannot be deleted |
| `trg_student_email_domain` | `students` | Students must use an `@jic.edu.sa` or `@gmail.com` e-mail |
| `trg_student_email_change` | `users` | Same rule when a student changes the e-mail |
| `trg_opp_company_approved` | `coop_opportunities` | BR-05: only approved companies can post opportunities |
| `trg_app_eligibility` | `applications` | BR-07: apply only to approved opportunities; no new application with an active placement; GPA must meet the minimum |
| `trg_att_validate` | `attendance_records` | BR-14/15: the code must be valid for today and belong to the student's own placement |
| `trg_eval_academic_precondition` | `evaluations` | UC-16: academic evaluation only after the placement is completed and the report approved |
| `trg_report_window` | `final_reports` | UC-05: reports only while the submission window is open |
| `trg_app_transition` | `applications` | An application can change status only while Pending |
| `trg_opp_transition` | `coop_opportunities` | Only valid status changes (for example Approved → Closed) |
| `trg_att_transition` | `attendance_records` | Attendance can change status only while Pending |
| `trg_placement_transition` | `training_placements` | A completed placement cannot be re-opened |

When a trigger rejects a change it raises SQLSTATE `45000`; the API shows its message to the user.

---

## 4. Stored procedures

| Procedure | Use case | What it does |
|---|---|---|
| `sp_get_or_create_daily_code` | UC-11, BR-13 | Returns today's code for a placement, or stores the new code (generated in PHP with `random_int`) |
| `sp_accept_application` | UC-10 | Accepts an applicant in one transaction: checks capacity under a row lock, creates the placement, withdraws the student's other pending applications |

## 5. Scheduled event

| Event | What it does |
|---|---|
| `ev_deactivate_daily_codes` | Every day at midnight, deactivates all codes from earlier days (UC-11, NFR-SE-04) |

The event needs `SET GLOBAL event_scheduler = ON;`. The installer tries to switch it on; PHP also rejects old codes, so attendance stays correct even without it.

## 6. Views (used by the reports)

| View | Shows |
|---|---|
| `v_student_progress` | Per student: company, approved / pending / rejected attendance days, report status, company and academic scores |
| `v_placement_by_major` | Per major: students, placed students and placement rate |
| `v_company_participation` | Per company: opportunities, open seats, applications and trainees |
| `v_supervisor_load` | Per supervisor: assigned students and whether the maximum load is exceeded (UC-21) |

---

## 7. Integrity in numbers

- **34 foreign keys** link every record to its owner (for example an attendance record to its student and daily code).
- **UNIQUE** rules stop duplicates: one application per opportunity per student (BR-08), one check-in per day (BR-16), one final report per student (BR-18), one company and one academic evaluation per placement (BR-19).
- **CHECK** rules keep values in range: GPA 0–4, score 0–100, report file size up to 10 MB.

---

## 8. Common tasks

| Task | How |
|---|---|
| Create or reset the database | Open `install.php` in the browser and press **Install**, or import `database/ecoop.sql` in phpMyAdmin |
| Browse the data | phpMyAdmin → database `ecoop` (XAMPP: `http://localhost/phpmyadmin`) |
| Back up | phpMyAdmin → `ecoop` → **Export**, or `mysqldump -u root --routines --triggers --events ecoop > backup.sql` |
| Change the connection | `api/config.php` or the `ECOOP_DB_HOST`, `ECOOP_DB_PORT`, `ECOOP_DB_NAME`, `ECOOP_DB_USER`, `ECOOP_DB_PASS` environment variables |

Demo accounts all use the password `Coop@2026`.
