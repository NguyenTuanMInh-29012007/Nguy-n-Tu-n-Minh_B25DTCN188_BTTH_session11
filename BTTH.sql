CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE ProcessPrescription(
				IN p_patient_id INT,	
                IN p_medicine_id INT,
                IN p_quantity INT,
                IN p_discount_code VARCHAR(10),
                OUT p_status_content VARCHAR(255)
			)
BEGIN
	DECLARE current_stock INT;
    DECLARE temp_price DECIMAL(18,2);
    DECLARE total_amount DECIMAL(18,2);
    DECLARE final_amount DECIMAL(18,2);
    
    SELECT stock, price INTO current_stock, temp_price
    FROM medicines
    WHERE p_medicine_id = medicine_id;
    
    IF current_stock < p_quantity THEN
		SET p_status_content = 'Thất bại: Kho không đủ thuốc';
	ELSE 
		SET total_amount = p_quantity * temp_price;
        
        IF p_discount_code = 'NV-RIKKEI' THEN
			SET final_amount = total_amount * 0.5;
		ELSE 
			SET final_amount = total_amount;
		END IF;
        
        UPDATE  medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;
        
        UPDATE patient_invoices
        SET total_due = total_due + final_amount
        WHERE p_patient_id = patient_id;
        
        SET p_status_content = 'Thành công: Đã xử lý đơn thuốc';
	END IF;
END //
DELIMITER ;


-- kê đơn bthuong khong có mã giảm giá
CALL ProcessPrescription(1, 1, 2, null, @content);
SELECT @content;

SELECT * FROM patient_invoices
WHERE patient_id = 1;


-- đơn có mã giảm giá NV-RIKEEI
CALL ProcessPrescription(1, 1, 2, 'NV-RIKKEI', @content);
SELECT @content;
SELECT * FROM patient_invoices
WHERE patient_id = 1;


-- kê đơn vượt số tồn kho
CALL ProcessPrescription(2, 2, 30, 'NV-RIKKEI', @content);
SELECT @content;
SELECT * FROM patient_invoices
WHERE patient_id = 2;