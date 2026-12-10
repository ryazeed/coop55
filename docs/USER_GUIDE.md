# E-COOP — User Guide

What each role can do in E-COOP, and a short demo you can follow in about five minutes.

> Documentation only. This file is not loaded by any page or script.

---

## 1. Signing in

Open the site and choose **Sign in**. The sign-in page lists the demo accounts with a **Continue** button for each one, or you can type an e-mail and password.

| Role | Demo e-mail |
|---|---|
| Student with a placement | `ahmed.almousa@jic.edu.sa` |
| Student without a placement | `yazeed.alqahtani@jic.edu.sa` |
| Company | `coop@easternlogistics.sa` |
| Academic supervisor | `abdullah.alrumi@jic.edu.sa` |
| COOP office (admin) | `coop.office@jic.edu.sa` |

Every demo password is **`Coop@2026`**.

- Five wrong passwords lock the account for 15 minutes.
- The language button switches between **English** and **العربية** (right-to-left), and the moon button switches between light and dark themes.
- New users can create an account with **Create account** (student, academic supervisor or company).

---

## 2. Roles

### Student
- Browse approved opportunities and filter them by major and city.
- Apply once per opportunity and follow each application (Pending, Accepted, Rejected, Withdrawn); a pending application can be withdrawn.
- Opportunities with a minimum GPA stay locked when the student's GPA is lower.
- After acceptance: log attendance every training day with the company's **6-digit daily code**. The code expires at midnight; five wrong codes block check-in for 10 minutes.
- Upload one **final report** (PDF or DOCX, up to 10 MB) and read the supervisor's decision.
- Read the company and academic evaluations.

### Company
- Post opportunities (title, description, capacity, majors, optional minimum GPA). New postings stay hidden until the COOP office approves them.
- Accept or reject applicants. Accepting fills a seat and creates the placement.
- Generate the **daily code** each morning and show it to the trainees. Regenerating it cancels the previous code.
- Evaluate each trainee (score 0–100 with comments).
- Download the **trainee report** as an official PDF (Arabic or English).

### Academic supervisor
- See the assigned students and their progress in one place.
- **Approve** or **reject** attendance check-ins (one by one or all at once); a rejection needs a reason.
- Approve final reports or request a revision.
- Submit the academic evaluation after the placement is completed and the report is approved.
- Print or export the cohort report (PDF or Excel/CSV).

### COOP office (admin)
- Approve or reject new companies and opportunities.
- Manage accounts: suspend or reactivate users.
- Assign an academic supervisor to every student (with a warning when a supervisor is over the maximum load).
- Mark placements as completed.
- Read analytics, three institutional reports (placement by major, company participation, completion and evaluations) and the **audit log** of every action.
- Read messages sent from the public "Contact us" page.

### Everyone
- **Messages:** chat with other users; new messages appear within a few seconds.
- **Notifications:** updates about applications, attendance, reports and evaluations.
- **Settings:** profile, photo, notification preferences, language and theme.

---

## 3. Five-minute demo

1. **Company** → **Daily code** → **Generate code**: today's 6-digit code appears.
2. **Student** (Ahmed) → home page → enter a wrong code: the server rejects it and shows the attempts left. Enter the correct code: attendance is saved as **Pending**.
3. **Supervisor** → **Attendance** → **Approve**, or **Reject** with a reason.
4. **Student** (Yazeed) → **Opportunities** → open "Procurement Analyst Trainee": the minimum GPA is 3.75 and his GPA is 3.52, so applying is locked.
5. **Admin** → **Audit log**: every step above is recorded with the user's name and time.
6. **Company** → **Trainee report** → **Download PDF**: an official report with the trainees, attendance, final reports, evaluations and supervisors.
7. **Messages**: send a message from one role and open it from the other.

To start the demo again from the beginning, open `install.php` and press **Install** (this resets all data).

---

## 4. Quick answers

| Question | Answer |
|---|---|
| The student cannot see today's code | Correct: only the company sees the codes; the student types the code the company shows |
| "Your company hasn't generated today's code yet" | The company must press **Generate code** first |
| An opportunity does not appear for students | It is waiting for admin approval, or it is closed or full |
| The academic evaluation button is disabled | The placement must be completed and the final report approved first |
| The report upload is refused | Only PDF or DOCX files up to 10 MB are accepted |
