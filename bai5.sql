CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN
    SELECT bed_id INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id AND status = 'Available'
    LIMIT 1;
END //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT,
    IN p_dept_id INT,
    OUT p_new_bed_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_status VARCHAR(50);
    DECLARE v_old_bed INT;
    DECLARE v_count INT;

    SELECT COUNT(*), status, bed_id
    INTO v_count, v_status, v_old_bed
    FROM Patients
    WHERE patient_id = p_patient_id;

    IF v_count = 0 THEN
        SET p_message = 'Không tìm thấy bệnh nhân';
        SET p_new_bed_id = NULL;

    ELSEIF v_status = 'Completed' THEN
        SET p_message = 'Từ chối: Bệnh nhân đã xuất viện';
        SET p_new_bed_id = NULL;

    ELSE
        SELECT COUNT(*) INTO v_count
        FROM Departments
        WHERE dept_id = p_dept_id;

        IF v_count = 0 THEN
            SET p_message = 'Từ chối: Khoa không tồn tại';
            SET p_new_bed_id = NULL;

        ELSE
            CALL FindAvailableBed(p_dept_id, p_new_bed_id);

            IF p_new_bed_id IS NULL THEN
                SET p_message = CONCAT('Từ chối: Khoa ', p_dept_id, ' đã hết giường');

            ELSE
                START TRANSACTION;

                UPDATE Beds
                SET status = 'Available'
                WHERE bed_id = v_old_bed;

                UPDATE Beds
                SET status = 'Occupied'
                WHERE bed_id = p_new_bed_id;

                UPDATE Patients
                SET bed_id = p_new_bed_id
                WHERE patient_id = p_patient_id;

                COMMIT;

                SET p_message = 'Chuyển giường thành công';
            END IF;
        END IF;
    END IF;
END //

DELIMITER ;