
USE LittleLemonDB;
DELIMITER $$

DROP PROCEDURE IF EXISTS GetMaxQuantity$$
CREATE PROCEDURE GetMaxQuantity()
BEGIN
    SELECT MAX(Quantity) AS `Max Quantity in Order` FROM Orders;
END$$

DROP PROCEDURE IF EXISTS ManageBooking$$
CREATE PROCEDURE ManageBooking(IN booking_date DATE, IN table_number INT)
BEGIN
    DECLARE booked INT DEFAULT 0;
    SELECT COUNT(*) INTO booked
      FROM Bookings
     WHERE BookingDate = booking_date AND TableNumber = table_number;

    IF booked > 0 THEN
        SELECT CONCAT('Table ', table_number, ' is already booked on ', booking_date) AS `Booking status`;
    ELSE
        SELECT CONCAT('Table ', table_number, ' is available on ', booking_date) AS `Booking status`;
    END IF;
END$$

DROP PROCEDURE IF EXISTS UpdateBooking$$
CREATE PROCEDURE UpdateBooking(IN booking_id INT, IN booking_date DATE)
BEGIN
    DECLARE tbl INT;
    DECLARE clash INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT CONCAT('Booking ', booking_id, ' could not be updated') AS `Confirmation`;
    END;

    SELECT TableNumber INTO tbl FROM Bookings WHERE BookingID = booking_id;
    IF tbl IS NULL THEN
        SELECT CONCAT('Booking ', booking_id, ' does not exist') AS `Confirmation`;
    ELSE
        SELECT COUNT(*) INTO clash FROM Bookings b
         WHERE b.BookingDate = booking_date AND b.TableNumber = tbl AND b.BookingID <> booking_id;
        IF clash > 0 THEN
            SELECT CONCAT('Table ', tbl, ' is already booked on ', booking_date, ' - booking ', booking_id, ' not updated') AS `Confirmation`;
        ELSE
            START TRANSACTION;
            UPDATE Bookings b SET b.BookingDate = booking_date WHERE b.BookingID = booking_id;
            COMMIT;
            SELECT CONCAT('Booking ', booking_id, ' updated') AS `Confirmation`;
        END IF;
    END IF;
END$$

DROP PROCEDURE IF EXISTS AddBooking$$
CREATE PROCEDURE AddBooking(IN booking_id INT, IN customer_id INT, IN booking_date DATE, IN table_number INT)
BEGIN
    DECLARE booked INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Booking could not be added (check customer and booking ID)' AS `Confirmation`;
    END;

    START TRANSACTION;
    SELECT COUNT(*) INTO booked FROM Bookings b
     WHERE b.BookingDate = booking_date AND b.TableNumber = table_number;

    IF booked > 0 THEN
        ROLLBACK;
        SELECT CONCAT('Table ', table_number, ' is already booked - booking cancelled') AS `Confirmation`;
    ELSE
        INSERT INTO Bookings (BookingID, BookingDate, TableNumber, CustomerID)
        VALUES (booking_id, booking_date, table_number, customer_id);
        COMMIT;
        SELECT 'New booking added' AS `Confirmation`;
    END IF;
END$$


DROP PROCEDURE IF EXISTS CancelBooking$$
CREATE PROCEDURE CancelBooking(IN booking_id INT)
BEGIN
    DECLARE affected INT DEFAULT 0;
    DELETE FROM Bookings WHERE BookingID = booking_id;
    SET affected = ROW_COUNT();

    IF affected > 0 THEN
        SELECT CONCAT('Booking ', booking_id, ' cancelled') AS `Confirmation`;
    ELSE
        SELECT CONCAT('Booking ', booking_id, ' does not exist') AS `Confirmation`;
    END IF;
END$$

DELIMITER ;
