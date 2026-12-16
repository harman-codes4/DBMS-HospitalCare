CALL sp_cursor_pending_bills_report();

CALL sp_cursor_sync_bed_status(@beds_checked, @beds_updated);
SELECT @beds_checked AS BedsChecked, @beds_updated AS BedsUpdated;

CALL sp_book_appointment(1001, 101, '2026-12-20', '10:00-10:30', 'Follow-up consultation', @appointment_id, @booking_message);
SELECT @appointment_id AS AppointmentID, @booking_message AS BookingMessage;

SELECT fn_appointment_total(5001) AS AppointmentTotal;
SELECT fn_insurance_status(1001) AS InsuranceStatus;

CALL sp_generate_bill(5001, @bill_id, @bill_total, @bill_message);
SELECT @bill_id AS GeneratedBillID, @bill_total AS BillTotal, @bill_message AS BillMessage;

UPDATE Bill SET PaymentStatus = 'Paid' WHERE BillID = 9002;
SELECT * FROM BillAudit;
SELECT * FROM Bill ORDER BY BillID;

SELECT fn_appointment_total(5001);
SELECT fn_appointment_total(9999);

SELECT fn_insurance_status(1001);
SELECT fn_insurance_status(9999);

CALL sp_book_appointment(
1001,101,'2026-12-20','10:00-10:30',
'Duplicate booking',@id,@msg
);
SELECT @id,@msg;

CALL sp_cursor_sync_bed_status(@checked,@updated);

SELECT @checked AS BedsChecked,
       @updated AS BedsUpdated;


SELECT * FROM Bill
WHERE BillID = 9002;

SELECT fn_appointment_total(5001) AS TotalAmount;

SELECT fn_appointment_total(9999) AS TotalAmount;

SELECT fn_insurance_status(1001) AS InsuranceStatus;

CALL sp_book_appointment(
    1001,
    101,
    '2026-12-20',
    '10:00-10:30',
    'Follow-up consultation',
    @appointment_id,
    @booking_message
);

SELECT @appointment_id, @booking_message;

SELECT * FROM Bill
WHERE BillID = 9002;

CALL sp_cursor_sync_bed_status(@checked, @updated);

SELECT @checked AS BedsChecked,
       @updated AS BedsUpdated;

SELECT * FROM Appointment;   

SELECT * FROM Bill;   

SELECT * FROM BillAudit;

SELECT * FROM Bed;

SELECT * FROM Admission;