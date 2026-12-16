DROP DATABASE IF EXISTS HospitalCare;
CREATE DATABASE HospitalCare;
USE HospitalCare;

CREATE TABLE Department (
   DeptID INT AUTO_INCREMENT PRIMARY KEY,
   DeptName VARCHAR(100) NOT NULL UNIQUE,
   Location VARCHAR(100) NOT NULL,
   HeadOfDept VARCHAR(120)
);

CREATE TABLE Doctor (
   DoctorID INT AUTO_INCREMENT PRIMARY KEY,
   DoctorName VARCHAR(120) NOT NULL,
   Specialization VARCHAR(100) NOT NULL,
   Qualification VARCHAR(120) NOT NULL,
   YearsOfExperience SMALLINT UNSIGNED NOT NULL CHECK (YearsOfExperience >= 0),
   ContactNumber VARCHAR(20) NOT NULL,
   DeptID INT NOT NULL,
   FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Patient (
   PatientID INT AUTO_INCREMENT PRIMARY KEY,
   FirstName VARCHAR(60) NOT NULL,
   LastName VARCHAR(60) NOT NULL,
   DateOfBirth DATE NOT NULL,
   Gender ENUM('Male','Female','Other') NOT NULL,
   BloodGroup VARCHAR(3),
   Address VARCHAR(255) NOT NULL
);

CREATE TABLE PatientContact (
   PatientID INT NOT NULL,
   ContactNumber VARCHAR(20) NOT NULL,
   PRIMARY KEY (PatientID, ContactNumber),
   FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
);

CREATE TABLE Appointment (
   AppointmentID INT AUTO_INCREMENT PRIMARY KEY,
   PatientID INT NOT NULL,
   DoctorID INT NOT NULL,
   AppointmentDate DATE NOT NULL,
   TimeSlot VARCHAR(30) NOT NULL,
   Reason VARCHAR(255) NOT NULL,
   Status ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
   UNIQUE (DoctorID, AppointmentDate, TimeSlot),
   FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
   FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
);

CREATE TABLE Prescription (
   PrescriptionID INT AUTO_INCREMENT PRIMARY KEY,
   AppointmentID INT NOT NULL UNIQUE,
   DoctorID INT NOT NULL,
   DateIssued DATE NOT NULL,
   Instructions TEXT,
   FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID),
   FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
);

CREATE TABLE Medicine (
   MedicineID INT AUTO_INCREMENT PRIMARY KEY,
   MedicineName VARCHAR(120) NOT NULL,
   Manufacturer VARCHAR(120) NOT NULL,
   UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
   UNIQUE (MedicineName, Manufacturer)
);

CREATE TABLE PrescriptionMedicine (
   PrescriptionID INT NOT NULL,
   MedicineID INT NOT NULL,
   Dosage VARCHAR(100) NOT NULL,
   Duration VARCHAR(60) NOT NULL,
   Quantity INT UNSIGNED NOT NULL CHECK (Quantity > 0),
   PRIMARY KEY (PrescriptionID, MedicineID),
   FOREIGN KEY (PrescriptionID) REFERENCES Prescription(PrescriptionID),
   FOREIGN KEY (MedicineID) REFERENCES Medicine(MedicineID)
);

CREATE TABLE LabTest (

  TestID INT AUTO_INCREMENT PRIMARY KEY,
  TestName VARCHAR(120) NOT NULL,
  Cost DECIMAL(10,2) NOT NULL CHECK (Cost > 0),
  NormalRange VARCHAR(120) NOT NULL
);

CREATE TABLE AppointmentLabTest (
   AppointmentID INT NOT NULL,
   TestID INT NOT NULL,
   DateOrdered DATE NOT NULL,
   Priority ENUM('Routine','Urgent') NOT NULL DEFAULT 'Routine',
   PRIMARY KEY (AppointmentID, TestID),
   FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID),
   FOREIGN KEY (TestID) REFERENCES LabTest(TestID)
);

CREATE TABLE LabReport (
   ReportID INT AUTO_INCREMENT PRIMARY KEY,
   AppointmentID INT NOT NULL,
   TestID INT NOT NULL,
   DateConducted DATE NOT NULL,
   ResultValue VARCHAR(255) NOT NULL,
   ResultStatus ENUM('Normal','Abnormal') NOT NULL,
   UNIQUE (AppointmentID, TestID),
   FOREIGN KEY (AppointmentID, TestID)
     REFERENCES AppointmentLabTest(AppointmentID, TestID)
);

CREATE TABLE Bill (
   BillID INT AUTO_INCREMENT PRIMARY KEY,
   PatientID INT NOT NULL,
   DateGenerated DATE NOT NULL,
   TotalAmount DECIMAL(12,2) NOT NULL CHECK (TotalAmount >= 0),
   PaymentStatus ENUM('Paid','Pending') NOT NULL DEFAULT 'Pending',
   FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
);

CREATE TABLE InsurancePolicy (
   PolicyID INT AUTO_INCREMENT PRIMARY KEY,
   PatientID INT NOT NULL,
   ProviderName VARCHAR(120) NOT NULL,
   CoverageAmount DECIMAL(12,2) NOT NULL CHECK (CoverageAmount >= 0),
   ExpiryDate DATE NOT NULL,
   FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
);

CREATE TABLE Ward (
   WardID INT AUTO_INCREMENT PRIMARY KEY,
   WardType VARCHAR(80) NOT NULL,
   Floor VARCHAR(30) NOT NULL,
   Capacity INT UNSIGNED NOT NULL CHECK (Capacity > 0)
);

CREATE TABLE Bed (
   WardID INT NOT NULL,
   BedNumber VARCHAR(20) NOT NULL,
   Status ENUM('Occupied','Vacant') NOT NULL DEFAULT 'Vacant',
   PRIMARY KEY (WardID, BedNumber),
   FOREIGN KEY (WardID) REFERENCES Ward(WardID)
);

CREATE TABLE Staff (
   StaffID INT AUTO_INCREMENT PRIMARY KEY,
   StaffName VARCHAR(120) NOT NULL,
   Role VARCHAR(60) NOT NULL,
   Shift VARCHAR(30) NOT NULL,
   ContactNumber VARCHAR(20) NOT NULL,
   WardID INT NOT NULL,
   FOREIGN KEY (WardID) REFERENCES Ward(WardID)
);

CREATE TABLE Admission (
   AdmissionID INT AUTO_INCREMENT PRIMARY KEY,
   PatientID INT NOT NULL,
   WardID INT NOT NULL,
   BedNumber VARCHAR(20) NOT NULL,
   AdmissionDate DATE NOT NULL,
   DischargeDate DATE,
   Reason VARCHAR(255) NOT NULL,
   CHECK (DischargeDate IS NULL OR DischargeDate > AdmissionDate),
   FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
   FOREIGN KEY (WardID, BedNumber) REFERENCES Bed(WardID, BedNumber)
);

CREATE TABLE AdmissionStaff (
  AdmissionID INT NOT NULL,
  StaffID INT NOT NULL,
  Shift VARCHAR(30) NOT NULL,

  AttendanceDate DATE NOT NULL,
  PRIMARY KEY (AdmissionID, StaffID, Shift, AttendanceDate),
  FOREIGN KEY (AdmissionID) REFERENCES Admission(AdmissionID),
  FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

INSERT INTO Department (DeptName, Location, HeadOfDept)
VALUES
('Cardiology', 'Block A', 'Dr Asha Mehta'),
('General Medicine', 'Block B', 'Dr Kabir Singh');

INSERT INTO Doctor VALUES
(101,'Dr Asha Mehta','Cardiology','MBBS, MD',12,'9876500001',1),
(102,'Dr Kabir Singh','General Medicine','MBBS, MD',8,'9876500002',2);

INSERT INTO Patient VALUES
(1001,'Riya','Sharma','2002-04-12','Female','B+','Ludhiana'),
(1002,'Aman','Verma','1998-09-23','Male','O+','Jalandhar');

INSERT INTO PatientContact VALUES
(1001,'9876510001'),(1001,'9876510002'),(1002,'9876510003');

INSERT INTO Appointment VALUES
(5001,1001,101,'2026-11-15','10:00-10:30','Chest discomfort','Completed'),
(5002,1002,102,'2026-11-15','11:00-11:30','Fever','Scheduled');

INSERT INTO Prescription VALUES
(7001,5001,101,'2026-11-15','Take medicine after meals.'),
(7002,5002,102,'2026-11-15','Rest and maintain hydration.');

INSERT INTO Medicine VALUES
(301,'Paracetamol 500mg','ABC Pharma',2.50),
(302,'Aspirin 75mg','HealthCare Labs',4.00);

INSERT INTO PrescriptionMedicine VALUES
(7001,302,'75 mg once daily','5 days',5),
(7002,301,'500 mg when required','3 days',6);

INSERT INTO LabTest VALUES
(401,'Complete Blood Count',450.00,'As per laboratory reference range'),
(402,'Lipid Profile',700.00,'As per laboratory reference range');

INSERT INTO AppointmentLabTest VALUES
(5001,402,'2026-11-15','Routine'),
(5002,401,'2026-11-15','Urgent');

INSERT INTO LabReport VALUES
(8001,5001,402,'2026-11-15','Within reference range','Normal'),
(8002,5002,401,'2026-11-15','Haemoglobin below reference range','Abnormal');

INSERT INTO Bill VALUES
(9001,1001,'2026-11-15',1150.00,'Paid'),
(9002,1002,'2026-11-15',650.00,'Pending');

INSERT INTO InsurancePolicy VALUES
(6001,1001,'Secure Health',200000.00,'2027-12-31'),
(6002,1002,'National Health Cover',150000.00,'2027-06-30');

INSERT INTO Ward VALUES
(10,'General Ward','1st Floor',30),
(20,'Cardiac Ward','2nd Floor',20);

INSERT INTO Bed VALUES
(10,'B-01','Occupied'),(10,'B-02','Vacant'),(20,'C-01','Occupied');

INSERT INTO Staff VALUES
(201,'Neha Kapoor','Nurse','Day','9876520001',10),
(202,'Rahul Das','Nurse','Night','9876520002',20);

INSERT INTO Admission VALUES
(3001,1001,20,'C-01','2026-11-14',NULL,'Cardiac observation'),
(3002,1002,10,'B-01','2026-11-13','2026-11-16','Fever monitoring');

INSERT INTO AdmissionStaff VALUES
(3001,202,'Night','2026-11-14'),
(3002,201,'Day','2026-11-14');

DELIMITER $$
CREATE FUNCTION fn_appointment_total(p_appointment_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
DECLARE v_exists INT DEFAULT 0;
DECLARE v_med DECIMAL(12,2) DEFAULT 0;
DECLARE v_lab DECIMAL(12,2) DEFAULT 0;
DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -1;
SELECT COUNT(*) INTO v_exists
FROM Appointment WHERE AppointmentID = p_appointment_id;
IF v_exists = 0 THEN
RETURN -1;
END IF;
SELECT COALESCE(SUM(pm.Quantity * m.UnitPrice), 0) INTO v_med
FROM Prescription pr
JOIN PrescriptionMedicine pm ON pr.PrescriptionID = pm.PrescriptionID
JOIN Medicine m ON pm.MedicineID = m.MedicineID
WHERE pr.AppointmentID = p_appointment_id;
SELECT COALESCE(SUM(lt.Cost), 0) INTO v_lab
FROM AppointmentLabTest alt
JOIN LabTest lt ON alt.TestID = lt.TestID
WHERE alt.AppointmentID = p_appointment_id;
RETURN v_med + v_lab;
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_insurance_status(p_patient_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
DECLARE v_patient INT DEFAULT 0;
DECLARE v_policies INT DEFAULT 0;
DECLARE v_active INT DEFAULT 0;
DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'Error';
SELECT COUNT(*) INTO v_patient FROM Patient WHERE PatientID = p_patient_id;
IF v_patient = 0 THEN
RETURN 'Invalid Patient';
END IF;
SELECT COUNT(*) INTO v_policies
FROM InsurancePolicy WHERE PatientID = p_patient_id;
IF v_policies = 0 THEN
RETURN 'No Policy';
END IF;
SELECT COUNT(*) INTO v_active
FROM InsurancePolicy
WHERE PatientID = p_patient_id AND ExpiryDate >= CURDATE();
IF v_active > 0 THEN
RETURN 'Active';
END IF;
RETURN 'Expired';
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_cursor_pending_bills_report()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_bill_id INT;
DECLARE v_patient_id INT;
DECLARE v_name VARCHAR(130);
DECLARE v_amount DECIMAL(12,2);
DECLARE v_ins VARCHAR(30);
DECLARE v_total DECIMAL(12,2) DEFAULT 0;
DECLARE v_count INT DEFAULT 0;
DECLARE cur_pending CURSOR FOR
SELECT b.BillID, b.PatientID, CONCAT(p.FirstName, ' ', p.LastName), b.TotalAmount
FROM Bill b
JOIN Patient p ON b.PatientID = p.PatientID
WHERE b.PaymentStatus = 'Pending'
ORDER BY b.BillID;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
DROP TEMPORARY TABLE IF EXISTS tmp_pending_report;
SELECT 'ERROR: Pending bill report could not be generated.' AS Message;
END;
DROP TEMPORARY TABLE IF EXISTS tmp_pending_report;
CREATE TEMPORARY TABLE tmp_pending_report (
BillID INT,
PatientName VARCHAR(130),
Amount DECIMAL(12,2),
InsuranceStatus VARCHAR(30),
Action VARCHAR(60)
);
OPEN cur_pending;
read_loop: LOOP
FETCH cur_pending INTO v_bill_id, v_patient_id, v_name, v_amount;
IF v_done = 1 THEN
LEAVE read_loop;
END IF;
SET v_ins = fn_insurance_status(v_patient_id);
INSERT INTO tmp_pending_report
VALUES (v_bill_id, v_name, v_amount, v_ins,
IF(v_ins = 'Active', 'Forward claim to insurer', 'Collect from patient'));
SET v_total = v_total + v_amount;
SET v_count = v_count + 1;
END LOOP;
CLOSE cur_pending;
SELECT * FROM tmp_pending_report;
SELECT v_count AS PendingBills, v_total AS TotalOutstanding;
DROP TEMPORARY TABLE tmp_pending_report;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_cursor_sync_bed_status(
OUT p_beds_checked INT,
OUT p_beds_updated INT)
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_ward INT;
DECLARE v_bed VARCHAR(20);
DECLARE v_status VARCHAR(10);
DECLARE v_active INT DEFAULT 0;
DECLARE v_checked INT DEFAULT 0;
DECLARE v_updated INT DEFAULT 0;
DECLARE cur_beds CURSOR FOR
SELECT WardID, BedNumber, Status FROM Bed ORDER BY WardID, BedNumber;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SET p_beds_checked = -1;
SET p_beds_updated = -1;
END;
START TRANSACTION;
OPEN cur_beds;
bed_loop: LOOP
FETCH cur_beds INTO v_ward, v_bed, v_status;
IF v_done = 1 THEN
LEAVE bed_loop;
END IF;
SET v_checked = v_checked + 1;
SELECT COUNT(*) INTO v_active
FROM Admission
WHERE WardID = v_ward AND BedNumber = v_bed AND DischargeDate IS NULL;
IF v_active > 0 AND v_status <> 'Occupied' THEN
UPDATE Bed SET Status = 'Occupied' WHERE WardID = v_ward AND BedNumber = v_bed;
SET v_updated = v_updated + 1;
ELSEIF v_active = 0 AND v_status <> 'Vacant' THEN
UPDATE Bed SET Status = 'Vacant' WHERE WardID = v_ward AND BedNumber = v_bed;
SET v_updated = v_updated + 1;
END IF;
END LOOP;
CLOSE cur_beds;
COMMIT;
SET p_beds_checked = v_checked;
SET p_beds_updated = v_updated;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_book_appointment(
IN p_patient_id INT,
IN p_doctor_id INT,
IN p_date        DATE,
IN p_slot        VARCHAR(30),
IN p_reason      VARCHAR(255),
OUT p_appointment_id INT,
OUT p_message    VARCHAR(200))
main: BEGIN
DECLARE v_count INT DEFAULT 0;
DECLARE EXIT HANDLER FOR 1062
BEGIN
ROLLBACK;
SET p_appointment_id = NULL;
SET p_message = 'ERROR: Doctor is already booked for this date and time slot.';
END;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SET p_appointment_id = NULL;
SET p_message = 'ERROR: Booking failed due to a database error.';
END;
SET p_appointment_id = NULL;
SELECT COUNT(*) INTO v_count FROM Patient WHERE PatientID = p_patient_id;
IF v_count = 0 THEN
SET p_message = 'ERROR: Patient does not exist.';
LEAVE main;
END IF;
SELECT COUNT(*) INTO v_count FROM Doctor WHERE DoctorID = p_doctor_id;
IF v_count = 0 THEN
SET p_message = 'ERROR: Doctor does not exist.';
LEAVE main;
END IF;
START TRANSACTION;
INSERT INTO Appointment (PatientID, DoctorID, AppointmentDate, TimeSlot, Reason, Status)
VALUES (p_patient_id, p_doctor_id, p_date, p_slot, p_reason, 'Scheduled');
SET p_appointment_id = LAST_INSERT_ID();
COMMIT;
SET p_message = CONCAT('SUCCESS: Appointment booked with ID ', p_appointment_id);
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_generate_bill(
IN p_appointment_id INT,
OUT p_bill_id INT,
OUT p_total   DECIMAL(12,2),
OUT p_message VARCHAR(200))
main: BEGIN
DECLARE v_patient INT;
DECLARE v_status VARCHAR(20);
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SET p_bill_id = NULL;
SET p_total = NULL;
SET p_message = 'ERROR: Bill generation failed due to a database error.';
END;
SET p_bill_id = NULL;
SET p_total = 0;
SELECT PatientID, Status INTO v_patient, v_status
FROM Appointment WHERE AppointmentID = p_appointment_id;
IF v_patient IS NULL THEN
SET p_message = 'ERROR: Appointment does not exist.';
LEAVE main;
END IF;
IF v_status = 'Cancelled' THEN
SET p_message = 'ERROR: Cannot bill a cancelled appointment.';
LEAVE main;
END IF;
SET p_total = fn_appointment_total(p_appointment_id);
IF p_total <= 0 THEN
SET p_total = 0;
SET p_message = 'INFO: No billable medicines or lab tests for this appointment.';
LEAVE main;
END IF;
START TRANSACTION;
INSERT INTO Bill (PatientID, DateGenerated, TotalAmount, PaymentStatus)
VALUES (v_patient, CURDATE(), p_total, 'Pending');
SET p_bill_id = LAST_INSERT_ID();
COMMIT;
SET p_message = CONCAT('SUCCESS: Bill ', p_bill_id, ' generated.');
END$$
DELIMITER ;

CREATE TABLE BillAudit (
  AuditID INT AUTO_INCREMENT PRIMARY KEY,
  BillID INT NOT NULL,
  OldStatus VARCHAR(10),
  NewStatus VARCHAR(10),
  OldAmount DECIMAL(12,2),
  NewAmount DECIMAL(12,2),
  ChangedBy VARCHAR(100),
  ChangedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$
CREATE TRIGGER trg_admission_before_insert
BEFORE INSERT ON Admission
FOR EACH ROW
BEGIN
DECLARE v_bed_status VARCHAR(10);
DECLARE v_active INT DEFAULT 0;
SELECT Status INTO v_bed_status
FROM Bed WHERE WardID = NEW.WardID AND BedNumber = NEW.BedNumber;
IF v_bed_status IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Admission rejected: bed does not exist.';
END IF;
IF NEW.DischargeDate IS NULL THEN
IF v_bed_status = 'Occupied' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Admission rejected: selected bed is already occupied.';
END IF;
SELECT COUNT(*) INTO v_active
FROM Admission WHERE PatientID = NEW.PatientID AND DischargeDate IS NULL;
IF v_active > 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Admission rejected: patient already has an active admission.';
END IF;
UPDATE Bed SET Status = 'Occupied'
WHERE WardID = NEW.WardID AND BedNumber = NEW.BedNumber;
END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_bill_before_update
BEFORE UPDATE ON Bill
FOR EACH ROW
BEGIN
IF OLD.PaymentStatus = 'Paid' AND NEW.TotalAmount <> OLD.TotalAmount THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Update rejected: amount of a paid bill cannot be changed.';
END IF;
IF OLD.PaymentStatus = 'Paid' AND NEW.PaymentStatus = 'Pending' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Update rejected: a paid bill cannot be reverted to pending.';
END IF;
IF OLD.PaymentStatus <> NEW.PaymentStatus OR OLD.TotalAmount <> NEW.TotalAmount THEN
INSERT INTO BillAudit (BillID, OldStatus, NewStatus, OldAmount, NewAmount, ChangedBy)
VALUES (OLD.BillID, OLD.PaymentStatus, NEW.PaymentStatus,
OLD.TotalAmount, NEW.TotalAmount, CURRENT_USER());
END IF;
END$$
DELIMITER ;
