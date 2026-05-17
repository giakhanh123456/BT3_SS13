create table Price_Changes_Log (
	log_id INT PRIMARY KEY NOT NULL auto_increment,
	medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    status VARCHAR(50) NOT NULL,
    price_difference DECIMAL(18,2) NOT NULL,
    foreign key (medicine_id) references Medicines(medicine_id)
);

DELIMITER //
create trigger UpdateMedinePrice
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
IF NEW.price <= 0 THEN
signal sqlstate '45000' set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
ELSEIF NEW.price = OLD.price THEN
signal sqlstate '45000' set message_text = 'Giá không thay đổi';
ELSEIF NEW.price <> OLD.price THEN
	IF NEW.price > OLD.price THEN
    insert into Price_Changes_Log (medicine_id, old_price, new_price, status, price_difference) values
    (NEW.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
    ELSEIF NEW.price < OLD.price THEN
    insert into Price_Changes_Log (medicine_id, old_price, new_price, status, price_difference) values
    (NEW.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
    END IF;
END IF;
END //
DELIMITER ;

UPDATE Medicines SET price = 0;
UPDATE Medicines SET price = 15000 WHERE medicine_id = 1;
UPDATE Medicines SET price = 30000 WHERE medicine_id = 1;
UPDATE Medicines SET price = 90000 WHERE medicine_id = 2;