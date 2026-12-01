
DROP TRIGGER IF EXISTS rates_timestamp_trigger;
DROP TRIGGER IF EXISTS Role_insert_trigger;

DELIMITER //
CREATE TRIGGER rates_timestamp_trigger
BEFORE INSERT ON Rates
FOR EACH ROW
BEGIN
    IF NEW.rates_timestamp IS NULL OR NEW.rates_timestamp > UTC_TIMESTAMP() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid rates_timestamp';
    END IF;

END//



CREATE TRIGGER Role_insert_trigger
BEFORE INSERT ON Role
FOR EACH ROW
BEGIN

END//
DELIMITER ;