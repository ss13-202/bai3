CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    difference DECIMAL(10,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER ValidateMedicinePrice
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER LogMedicinePriceChanges
AFTER UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF OLD.price <> NEW.price THEN

        INSERT INTO Price_Changes_Log (
            medicine_id,
            old_price,
            new_price,
            status,
            difference
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,

            CASE
                WHEN NEW.price > OLD.price
                    THEN 'TĂNG GIÁ'
                ELSE 'GIẢM GIÁ'
            END,

            ABS(NEW.price - OLD.price)
        );

    END IF;

END //

DELIMITER ;

UPDATE Medicines 
SET 
    price = 120000
WHERE
    medicine_id = 1;
    
UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

