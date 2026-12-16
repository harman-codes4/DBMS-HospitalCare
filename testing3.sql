USE HospitalCare;

SHOW TABLES;

DESCRIBE Patient;
DESCRIBE Appointment;

SHOW CREATE TABLE Admission;
SHOW CREATE TABLE LabReport;

SELECT 
    a.AppointmentID,
    CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
    d.DoctorName,
    a.AppointmentDate,
    a.TimeSlot,
    a.Status
FROM Appointment a
JOIN Patient p ON a.PatientID = p.PatientID
JOIN Doctor d ON a.DoctorID = d.DoctorID;

SELECT 
    pr.PrescriptionID,
    pr.DateIssued,
    m.MedicineName,
    pm.Dosage,
    pm.Duration,
    pm.Quantity
FROM Prescription pr
JOIN PrescriptionMedicine pm 
    ON pr.PrescriptionID = pm.PrescriptionID
JOIN Medicine m 
    ON pm.MedicineID = m.MedicineID;

SELECT 
    alt.AppointmentID,
    lt.TestName,
    alt.DateOrdered,
    alt.Priority,
    lr.DateConducted,
    lr.ResultValue,
    lr.ResultStatus
FROM AppointmentLabTest alt
JOIN LabTest lt 
    ON alt.TestID = lt.TestID
LEFT JOIN LabReport lr
    ON lr.AppointmentID = alt.AppointmentID
    AND lr.TestID = alt.TestID;

SELECT 
    ad.AdmissionID,
    CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
    w.WardType,
    b.BedNumber,
    ad.AdmissionDate,
    ad.DischargeDate
FROM Admission ad
JOIN Patient p 
    ON ad.PatientID = p.PatientID
JOIN Bed b 
    ON ad.WardID = b.WardID
    AND ad.BedNumber = b.BedNumber
JOIN Ward w 
    ON b.WardID = w.WardID;

SELECT 
    ast.AdmissionID,
    s.StaffName,
    ast.Shift,
    ast.AttendanceDate
FROM AdmissionStaff ast
JOIN Staff s 
    ON ast.StaffID = s.StaffID;

SELECT 
    p.PatientID,
    p.FirstName,
    pc.ContactNumber
FROM Patient p
JOIN PatientContact pc 
    ON p.PatientID = pc.PatientID
ORDER BY p.PatientID;

SELECT a.*
FROM Appointment a
LEFT JOIN Patient p 
    ON a.PatientID = p.PatientID
WHERE p.PatientID IS NULL;

SELECT ad.*
FROM Admission ad
LEFT JOIN Bed b 
    ON ad.WardID = b.WardID
    AND ad.BedNumber = b.BedNumber
WHERE b.WardID IS NULL;

SELECT 'Department' AS TableName, COUNT(*) AS RowsCount FROM Department
UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor
UNION ALL SELECT 'Patient', COUNT(*) FROM Patient
UNION ALL SELECT 'PatientContact', COUNT(*) FROM PatientContact
UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment
UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription
UNION ALL SELECT 'Medicine', COUNT(*) FROM Medicine
UNION ALL SELECT 'PrescriptionMedicine', COUNT(*) FROM PrescriptionMedicine
UNION ALL SELECT 'LabTest', COUNT(*) FROM LabTest
UNION ALL SELECT 'AppointmentLabTest', COUNT(*) FROM AppointmentLabTest
UNION ALL SELECT 'LabReport', COUNT(*) FROM LabReport
UNION ALL SELECT 'Bill', COUNT(*) FROM Bill
UNION ALL SELECT 'InsurancePolicy', COUNT(*) FROM InsurancePolicy
UNION ALL SELECT 'Ward', COUNT(*) FROM Ward
UNION ALL SELECT 'Bed', COUNT(*) FROM Bed
UNION ALL SELECT 'Staff', COUNT(*) FROM Staff
UNION ALL SELECT 'Admission', COUNT(*) FROM Admission
UNION ALL SELECT 'AdmissionStaff', COUNT(*) FROM AdmissionStaff;