# Hospital Appointment Management System (MySQL)

## Problem it solves
Many small hospitals and clinics still track appointments and bills on paper or in spreadsheets. This causes:
- Double bookings and lost appointment records
- Bills that are forgotten or entered wrongly
- No quick way to see how much each doctor earns
- Anyone being able to see and change all the data

## Solution
A MySQL database that stores doctors, patients, appointments and billing in one place. It automates billing, keeps data consistent, and gives each user only the access they need.

## How it works
1. **Patients and doctors** are stored in their own tables.
2. **Booking:** the stored procedure `BookAppointment(patient, doctor, date)` creates an appointment with status "Booked".
3. **Billing:** when an appointment is changed to "Completed", a trigger automatically creates a bill using that doctor's fee.
4. **Safe updates:** transactions with rollback make sure a booking and its bill are saved together, or not at all.
5. **Reports:** the view `AppointmentSummary` shows patient, doctor, date and status. Queries show revenue per doctor and repeat patients.
6. **Discounts:** the function `SeniorDiscount(amount)` calculates a 20% discount.
7. **Speed:** an index on patient email makes searches faster (checked with EXPLAIN).
8. **Security:** the `reception` user can only view patients and appointments, while `admin_user` has full access.

## Database tables
| Table | Purpose |
|---|---|
| Doctors | Name, specialization, consultation fee |
| Patients | Contact details and city |
| Appointments | Links patient and doctor, with date and status |
| Billing | Amount for each completed appointment |
| Admins | Staff login with hashed passwords |

## Concepts used
Joins, subqueries, GROUP BY / HAVING, triggers, stored procedures, transactions, indexing, views, user-defined functions, user privileges.

## How to run
1. Install MySQL and MySQL Workbench
2. Open `hospital_capstone.sql` in Workbench
3. Run the whole script (Ctrl+Shift+Enter). Each query result appears in its own tab.

## Screenshots
See the `screenshots` folder.

Note: passwords in the script are demo values only.
