-- STEP 30: View invoices with patient and treatment names

SELECT
    Patients.FirstName,
    Patients.LastName,
    Treatment.TreatmentName,
    Invoice.InvoiceDate,
    Invoice.TotalAmount,
    Invoice.AmountDue
FROM Invoice
JOIN Patients
    ON Invoice.PatientID = Patients.PatientID
JOIN Invoice_Treatment
    ON Invoice.InvoiceID = Invoice_Treatment.InvoiceID
JOIN Appointment_Treatment
    ON Invoice_Treatment.AppointmentTreatmentID =
       Appointment_Treatment.AppointmentTreatmentID
JOIN Treatment
    ON Appointment_Treatment.TreatmentID = Treatment.TreatmentID
ORDER BY Invoice.InvoiceDate;
