# Museum Management System

A Node.js + Express + MySQL + vanilla JavaScript prototype for the museum workflows agreed in the project discussion.

## Included
- Public registration/login, artifact catalogue, exhibitions, artifact submission with up to five photographs, and personal submission tracking.
- Owner dashboard, staff management, public submission overview, assignment creation/cancellation/reassignment, exhibition management, artifact registration/editing, and movement history.
- Staff task list, task details, start actions, submission decisions, exhibition return confirmations, and inspection/repair reports.
- Shared three-active-assignment limit across submission, exhibition and inspection assignments.
- Inspection movement at assignment time; exhibition movement is handled by the scheduler notes below.

## Setup (Windows + XAMPP)
1. Install Node.js LTS and start MySQL in XAMPP.
2. Open phpMyAdmin and import `database/schema.sql`. **This script drops and recreates the 16 project tables. Use a fresh database or back up existing data first.**
3. Copy `.env.example` to `.env` and enter your MySQL credentials. The database name defaults to `museum_management`.
4. Open a terminal in the project folder and run `npm install` once.
5. Create the first Owner account (this creates both the STAFF and OWNER_LOGIN records):

```bash
npm run create-owner -- "Museum Owner" owner@example.com StrongPassword8
```

Use a password of at least 8 characters. Sign in through the Owner tab using that email and password.
6. Start the application:

```bash
npm start
```

7. Open `http://localhost:3000`. Check `http://localhost:3000/api/health` if you want to confirm the server can reach MySQL.

Owner can then create staff accounts from Staff Management. Staff accounts receive a temporary password and must change it at first login.

## Important notes / known boundaries
- The schema follows the agreed 16-table model. No ROLE, STAFF_ROLE, ACTIVITY_AUDIT, artifact photos, or source-submission foreign key are introduced.
- Public submissions and registered artifacts remain independent. An approval does not automatically create an artifact.
- Exhibition outbound movements are processed by a server-side job at startup and every minute after the scheduled start time. The job uses an idempotent movement reason and stores each artifact’s original location. Return is staff-confirmed per artifact.
- The exhibition completion form requires per-artifact return confirmation. The current form sends a selected return location only if provided; by default it uses each artifact's current location as its return location. For a real venue workflow, configure and use the museum's return location.
- The app is a presentation prototype. JavaScript syntax and ZIP integrity are checked, but it has not been end-to-end tested against your local MySQL/XAMPP setup. Validate the health endpoint and each workflow before presenting.
