-- PHẦN a
-- FLOW
-- Nhận dữ liệu
-- Kiểm tra bệnh nhân
-- Tìm giường trống
-- Nếu lỗi → ROLLBACK
-- Nếu đúng:
-- Tạo lịch khám
-- Gán giường
-- COMMIT

-- THIẾT KẾ
-- IN  : nhận dữ liệu
-- OUT : trả mã giường

-- PHẦN B

USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS FindEmptyBed;
DROP PROCEDURE IF EXISTS EmergencyAdmission;

DELIMITER $$

-- PROCEDURE PHỤ
CREATE PROCEDURE FindEmptyBed(
IN p_dept_id INT,
OUT p_bed_id INT
)
BEGIN


SELECT bed_id
INTO p_bed_id
FROM Beds
WHERE dept_id = p_dept_id
AND patient_id IS NULL
LIMIT 1;

END $$

-- PROCEDURE MASTER
CREATE PROCEDURE EmergencyAdmission(
IN p_patient_id INT,
IN p_doctor_id INT,
IN p_time DATETIME,
IN p_dept_id INT,
OUT p_message VARCHAR(255)
)
BEGIN

DECLARE v_bed_id INT;
DECLARE v_count INT;

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
    ROLLBACK;
    SET p_message = 'Loi he thong';
END;

START TRANSACTION;

-- Kiểm tra khoa tồn tại
SELECT COUNT(*)
INTO v_count
FROM Departments
WHERE dept_id = p_dept_id;

IF v_count = 0 THEN

    ROLLBACK;
    SET p_message = 'Tu choi: Khoa khong ton tai';

ELSE

    -- Kiểm tra bệnh nhân đang nội trú
    SELECT COUNT(*)
    INTO v_count
    FROM Beds
    WHERE patient_id = p_patient_id;

    IF v_count > 0 THEN

        ROLLBACK;
        SET p_message = 'Tu choi: Benh nhan dang luu tru';

    ELSE

        -- Tìm giường trống
        CALL FindEmptyBed(p_dept_id, v_bed_id);

        -- Hết giường
        IF v_bed_id IS NULL THEN

            ROLLBACK;
            SET p_message = 'Tu choi: Khoa hien da het giuong';

        ELSE

            -- Tạo lịch khám
            INSERT INTO Appointments(
                appointment_id,
                patient_id,
                doctor_id,
                appointment_date,
                status
            )
            VALUES(
                FLOOR(RAND()*1000),
                p_patient_id,
                p_doctor_id,
                p_time,
                'Pending'
            );

            -- Gán giường
            UPDATE Beds
            SET patient_id = p_patient_id
            WHERE bed_id = v_bed_id;

            COMMIT;

            SET p_message = 'Nhap vien thanh cong';

        END IF;

    END IF;

END IF;


END $$

DELIMITER ;

CALL EmergencyAdmission(3, 101, NOW(), 2, @msg);
SELECT @msg;

CALL EmergencyAdmission(3, 101, NOW(), 99, @msg);
SELECT @msg;
