-- Giải pháp 1 — IF/ELSE phân nhánh rõ ràng
-- IF patient_id IS NOT NULL THEN tìm theo ID
-- ELSEIF phone IS NOT NULL THEN  tìm theo phone
-- ELSE báo lỗi
-- END IF
-- Giải pháp 2 — WHERE linh hoạt bằng OR
-- Viết 1 câu SELECT duy nhất:
-- WHERE patient_id = p_patient_id
-- OR phone = p_phone
-- Kết hợp điều kiện NULL.
-- Chọn giải pháp 1 : Logic rõ ràng,dễ bảo trì,dễ kiểm soát lỗi nghiệp vụ,phù hợp Stored Procedure enterprise
DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_patient_id INT;

    -- =========================
    -- 1. Chặn NULL toàn bộ input
    -- =========================
    IF p_patient_id IS NULL AND p_phone IS NULL THEN

        SET p_total_due = 0;
        SET p_message = 'Loi: Vui long nhap ID hoac So dien thoai';

    ELSE

        -- =========================
        -- 2. Tìm theo ID
        -- =========================
        IF p_patient_id IS NOT NULL THEN

            SELECT patient_id
            INTO v_patient_id
            FROM Patients
            WHERE patient_id = p_patient_id
            LIMIT 1;

        -- =========================
        -- 3. Tìm theo Phone
        -- =========================
        ELSE

            SELECT patient_id
            INTO v_patient_id
            FROM Patients
            WHERE phone = p_phone
            LIMIT 1;

        END IF;

        -- =========================
        -- 4. Không tìm thấy
        -- =========================
        IF v_patient_id IS NULL THEN

            SET p_total_due = 0;
            SET p_message = 'Khong tim thay benh nhan';

        ELSE

            -- =========================
            -- 5. Lấy công nợ
            -- =========================
            SELECT total_due
            INTO p_total_due
            FROM Patient_Invoices
            WHERE patient_id = v_patient_id;

            SET p_message = 'Tra cuu thanh cong';

        END IF;

    END IF;

END //

DELIMITER ;
-- Chỉ truyền ID
CALL GetPatientDebt(
    1,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;
-- Chỉ truyền Phone
CALL GetPatientDebt(
    NULL,
    '0912222333',
    @total_due,
    @message
);

SELECT @total_due, @message;
-- NULL cả 2
CALL GetPatientDebt(
    NULL,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;
-- Dữ liệu không tồn tại
CALL GetPatientDebt(
    999,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;