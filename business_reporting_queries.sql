-- DR. HOLMES DENTAL OFFICE
-- BTA 415 BUSINESS REPORTING SOLUTION
-- Presentation report queries
--
-- NOTE:
-- These are SELECT queries for reporting. They do not change stored data.
-- The database keeps primary/foreign keys for relationships, while reports
-- display patient, staff, and treatment names wherever possible.


-- ============================================================
-- REPORT 1: DR. HOLMES (OWNER) - REVENUE VS. COLLECTIONS
-- Purpose: Compare total charges, payments applied, and balances.
-- Payment_Invoice.AmountApplied is used for collections so payments
-- allocated across invoices are not double-counted.
-- ============================================================

SELECT
    (SELECT COALESCE(SUM(Invoice.TotalAmount), 0)
     FROM Invoice) AS TotalInvoiced,

    (SELECT COALESCE(SUM(Payment_Invoice.AmountApplied), 0)
     FROM Payment_Invoice) AS TotalCollected,

    (SELECT COALESCE(SUM(Invoice.AmountDue), 0)
     FROM Invoice) AS TotalOutstanding;


-- ============================================================
-- REPORT 2: DR. HOLMES (DENTIST) - PATIENT CLINICAL & TREATMENT HISTORY
-- Purpose: Review patient appointment history, completed treatments,
-- clinical notes, allergies, medications, and medical conditions.
-- ============================================================

SELECT
    Patients.FirstName AS PatientFirstName,
    Patients.LastName AS PatientLastName,
    Appointments.AppointmentDate,
    Appointments.AppointmentTime,
    Appointments.Status AS AppointmentStatus,
    Treatment.TreatmentName,
    Appointment_Treatment.ClinicalNotes,
    Medical_Info.Allergies,
    Medical_Info.Medications,
    Medical_Info.MedicalConditions
FROM Patients
JOIN Appointments
    ON Patients.PatientID = Appointments.PatientID
LEFT JOIN Appointment_Treatment
    ON Appointments.AppointmentID = Appointment_Treatment.AppointmentID
LEFT JOIN Treatment
    ON Appointment_Treatment.TreatmentID = Treatment.TreatmentID
LEFT JOIN Medical_Info
    ON Patients.PatientID = Medical_Info.PatientID
ORDER BY
    Patients.LastName,
    Patients.FirstName,
    Appointments.AppointmentDate,
    Appointments.AppointmentTime;


-- ============================================================
-- REPORT 3: RECEPTIONIST - UPCOMING APPOINTMENT REMINDERS
-- Purpose: Provide patient names, phone numbers, and upcoming
-- appointment dates/times for reminder calls.
-- ============================================================

SELECT
    Patients.FirstName AS PatientFirstName,
    Patients.LastName AS PatientLastName,
    Patients.Phone,
    Appointments.AppointmentDate,
    Appointments.AppointmentTime,
    Appointments.Status,
    Staff.FirstName || ' ' || Staff.LastName AS AssignedStaff
FROM Appointments
JOIN Patients
    ON Appointments.PatientID = Patients.PatientID
LEFT JOIN Staff
    ON Appointments.StaffID = Staff.StaffID
WHERE Appointments.AppointmentDate >= CURRENT_DATE
  AND Appointments.Status = 'Scheduled'
ORDER BY
    Appointments.AppointmentDate,
    Appointments.AppointmentTime;


-- ============================================================
-- REPORT 4: KAREN (DENTAL ASSISTANT) - PATIENT PREPARATION
-- Purpose: Show upcoming scheduled patients, planned treatments,
-- allergies, medications, and relevant medical conditions.
-- This report supports preparation before the appointment.
-- ============================================================

SELECT
    Patients.FirstName AS PatientFirstName,
    Patients.LastName AS PatientLastName,
    Appointments.AppointmentDate,
    Appointments.AppointmentTime,
    Treatment.TreatmentName AS ScheduledTreatment,
    Medical_Info.Allergies,
    Medical_Info.Medications,
    Medical_Info.MedicalConditions,
    Medical_Info.Notes AS MedicalNotes
FROM Appointments
JOIN Patients
    ON Appointments.PatientID = Patients.PatientID
LEFT JOIN Appointment_Treatment
    ON Appointments.AppointmentID = Appointment_Treatment.AppointmentID
LEFT JOIN Treatment
    ON Appointment_Treatment.TreatmentID = Treatment.TreatmentID
LEFT JOIN Medical_Info
    ON Patients.PatientID = Medical_Info.PatientID
WHERE Appointments.AppointmentDate >= CURRENT_DATE
  AND Appointments.Status = 'Scheduled'
ORDER BY
    Appointments.AppointmentDate,
    Appointments.AppointmentTime;


-- ============================================================
-- REPORT 5: SUSAN HOLMES (ACCOUNTANT) - OUTSTANDING PATIENT BALANCES
-- Purpose: Show original invoice amounts, payments applied,
-- current balances, and payment status for each patient.
-- Invoice.AmountDue is the current balance maintained by the database.
-- ============================================================

SELECT
    Patients.FirstName AS PatientFirstName,
    Patients.LastName AS PatientLastName,
    Invoice.InvoiceID,
    Invoice.InvoiceDate,
    Invoice.TotalAmount AS OriginalInvoiceAmount,
    COALESCE(SUM(Payment_Invoice.AmountApplied), 0) AS AmountPaid,
    Invoice.AmountDue AS OutstandingBalance,
    CASE
        WHEN Invoice.AmountDue = 0 THEN 'Paid'
        WHEN Invoice.AmountDue < Invoice.TotalAmount THEN 'Partially Paid'
        ELSE 'Unpaid'
    END AS PaymentStatus
FROM Invoice
JOIN Patients
    ON Invoice.PatientID = Patients.PatientID
LEFT JOIN Payment_Invoice
    ON Invoice.InvoiceID = Payment_Invoice.InvoiceID
GROUP BY
    Patients.FirstName,
    Patients.LastName,
    Invoice.InvoiceID,
    Invoice.InvoiceDate,
    Invoice.TotalAmount,
    Invoice.AmountDue
ORDER BY
    Invoice.AmountDue DESC,
    Patients.LastName,
    Patients.FirstName;
