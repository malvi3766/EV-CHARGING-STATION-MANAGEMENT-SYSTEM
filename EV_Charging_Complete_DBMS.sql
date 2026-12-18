-- EV CHARGING STATION MANAGEMENT SYSTEM
-- MySQL 8.0.16+ | Based on submitted DBMS Phases 1-4
-- Run the whole file in MySQL Workbench on a fresh database.
CREATE DATABASE IF NOT EXISTS EV_Charging_DB;
USE EV_Charging_DB;

-- Reset tables in child-to-parent order (safe for a fresh demo database).
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS Feedback, Maintenance_Record, Station_Assignment, Payment, Tariff, Charging_Session, Booking, Charging_Point, EV_Vehicle, Operator, Charging_Station, Customer;
SET FOREIGN_KEY_CHECKS=1;

-- PHASE 2/3: NORMALIZED TABLES (12 entities)
CREATE TABLE Customer (
 Customer_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Name VARCHAR(120) NOT NULL,
 Email VARCHAR(254) NOT NULL UNIQUE, Phone VARCHAR(25), Registration_Date DATE NOT NULL,
 Account_Status ENUM('Active','Suspended','Closed') NOT NULL DEFAULT 'Active'
);
CREATE TABLE Charging_Station (
 Station_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Station_Name VARCHAR(150) NOT NULL,
 Address VARCHAR(500) NOT NULL, Latitude DECIMAL(9,6), Longitude DECIMAL(9,6),
 Operating_Status ENUM('Operational','Temporarily_Closed','Retired') NOT NULL DEFAULT 'Operational',
 CHECK (Latitude IS NULL OR Latitude BETWEEN -90 AND 90),
 CHECK (Longitude IS NULL OR Longitude BETWEEN -180 AND 180)
);
CREATE TABLE Operator (
 Operator_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Name VARCHAR(120) NOT NULL,
 Contact_No VARCHAR(25), Email VARCHAR(254) NOT NULL UNIQUE, Role VARCHAR(60) NOT NULL,
 Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
);
CREATE TABLE EV_Vehicle (
 Vehicle_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Customer_ID BIGINT NOT NULL,
 Registration_No VARCHAR(30) NOT NULL UNIQUE, Make VARCHAR(80) NOT NULL, Model VARCHAR(80) NOT NULL,
 Battery_Capacity DECIMAL(8,2), Vehicle_Status ENUM('Active','Inactive','Retired') NOT NULL DEFAULT 'Active',
 FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
 CHECK (Battery_Capacity IS NULL OR Battery_Capacity > 0)
);
CREATE TABLE Charging_Point (
 Point_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Station_ID BIGINT NOT NULL,
 Connector_Type VARCHAR(50) NOT NULL, Power_Capacity DECIMAL(8,2) NOT NULL,
 Point_Status ENUM('Available','In_Use','Unavailable','Maintenance') NOT NULL DEFAULT 'Available',
 FOREIGN KEY (Station_ID) REFERENCES Charging_Station(Station_ID), CHECK (Power_Capacity > 0)
);
CREATE TABLE Booking (
 Booking_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Customer_ID BIGINT NOT NULL,
 Vehicle_ID BIGINT NOT NULL, Point_ID BIGINT NOT NULL, Booking_Start DATETIME NOT NULL,
 Booking_End DATETIME NOT NULL,
 Booking_Status ENUM('Pending','Confirmed','Cancelled','Completed','No_Show') NOT NULL DEFAULT 'Pending',
 FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
 FOREIGN KEY (Vehicle_ID) REFERENCES EV_Vehicle(Vehicle_ID),
 FOREIGN KEY (Point_ID) REFERENCES Charging_Point(Point_ID), CHECK (Booking_End > Booking_Start)
);
CREATE TABLE Charging_Session (
 Session_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Booking_ID BIGINT NOT NULL UNIQUE,
 Point_ID BIGINT NOT NULL, Start_Time DATETIME NOT NULL, End_Time DATETIME NULL,
 Energy_Consumed DECIMAL(10,3) NULL,
 Session_Status ENUM('In_Progress','Completed','Interrupted') NOT NULL DEFAULT 'In_Progress',
 FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID),
 FOREIGN KEY (Point_ID) REFERENCES Charging_Point(Point_ID),
 CHECK (End_Time IS NULL OR End_Time >= Start_Time),
 CHECK (Energy_Consumed IS NULL OR Energy_Consumed >= 0)
);
CREATE TABLE Tariff (
 Tariff_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Station_ID BIGINT NOT NULL,
 Pricing_Type ENUM('Per_kWh','Time_Based','Mixed') NOT NULL,
 Rate_Per_kWh DECIMAL(10,4) NULL, Time_Rate DECIMAL(10,4) NULL,
 Effective_From DATETIME NOT NULL, Effective_To DATETIME NULL,
 FOREIGN KEY (Station_ID) REFERENCES Charging_Station(Station_ID),
 CHECK (Effective_To IS NULL OR Effective_To > Effective_From),
 CHECK (Rate_Per_kWh IS NULL OR Rate_Per_kWh >= 0), CHECK (Time_Rate IS NULL OR Time_Rate >= 0)
);
CREATE TABLE Payment (
 Payment_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Session_ID BIGINT NOT NULL UNIQUE,
 Amount DECIMAL(12,2) NOT NULL, Payment_Time DATETIME NULL,
 Payment_Method ENUM('Card','UPI','Wallet','Other') NOT NULL,
 Payment_Status ENUM('Pending','Successful','Failed','Refunded') NOT NULL DEFAULT 'Pending',
 Transaction_Reference VARCHAR(120) UNIQUE,
 FOREIGN KEY (Session_ID) REFERENCES Charging_Session(Session_ID), CHECK (Amount >= 0)
);
CREATE TABLE Station_Assignment (
 Assignment_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Operator_ID BIGINT NOT NULL, Station_ID BIGINT NOT NULL,
 Assigned_From DATE NOT NULL, Assigned_To DATE NULL, Assignment_Role VARCHAR(80) NOT NULL,
 FOREIGN KEY (Operator_ID) REFERENCES Operator(Operator_ID),
 FOREIGN KEY (Station_ID) REFERENCES Charging_Station(Station_ID),
 CHECK (Assigned_To IS NULL OR Assigned_To >= Assigned_From),
 UNIQUE (Operator_ID,Station_ID,Assigned_From)
);
CREATE TABLE Maintenance_Record (
 Maintenance_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Point_ID BIGINT NOT NULL, Operator_ID BIGINT NOT NULL,
 Maintenance_Type VARCHAR(100) NOT NULL, Reported_Date DATE NOT NULL, Completion_Date DATE NULL,
 Maintenance_Status ENUM('Open','In_Progress','Completed','Cancelled') NOT NULL DEFAULT 'Open',
 FOREIGN KEY (Point_ID) REFERENCES Charging_Point(Point_ID),
 FOREIGN KEY (Operator_ID) REFERENCES Operator(Operator_ID),
 CHECK (Completion_Date IS NULL OR Completion_Date >= Reported_Date)
);
CREATE TABLE Feedback (
 Feedback_ID BIGINT AUTO_INCREMENT PRIMARY KEY, Customer_ID BIGINT NOT NULL, Station_ID BIGINT NOT NULL,
 Session_ID BIGINT NULL, Rating TINYINT NOT NULL, Comments VARCHAR(1000), Feedback_Date DATETIME NOT NULL,
 FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
 FOREIGN KEY (Station_ID) REFERENCES Charging_Station(Station_ID),
 FOREIGN KEY (Session_ID) REFERENCES Charging_Session(Session_ID), CHECK (Rating BETWEEN 1 AND 5)
);

-- PHASE 3: SAMPLE DATA from the submitted report
INSERT INTO Customer VALUES
(1,'Aarav Sharma','aarav@example.com','9876500001','2026-01-10','Active'),
(2,'Diya Verma','diya@example.com','9876500002','2026-02-12','Active');
INSERT INTO Charging_Station VALUES
(1,'Chitkara EV Hub','Rajpura, Punjab',30.516000,76.659000,'Operational');
INSERT INTO Operator VALUES
(1,'Rohan Singh','9876500010','rohan.operator@example.com','Station Manager','Active');
INSERT INTO EV_Vehicle VALUES
(1,1,'PB00EV1001','Tata','Nexon EV',40.50,'Active'),
(2,2,'PB00EV1002','MG','ZS EV',50.30,'Active');
INSERT INTO Charging_Point VALUES
(1,1,'CCS2',60.00,'Available'),(2,1,'Type2',22.00,'Available');
INSERT INTO Booking VALUES
(1,1,1,1,'2026-11-20 10:00:00','2026-11-20 11:00:00','Completed'),
(2,2,2,2,'2026-11-21 12:00:00','2026-11-21 13:00:00','Confirmed');
INSERT INTO Charging_Session VALUES
(1,1,1,'2026-11-20 10:05:00','2026-11-20 10:50:00',28.750,'Completed');
INSERT INTO Tariff VALUES
(1,1,'Per_kWh',12.5000,NULL,'2026-01-01 00:00:00',NULL);
INSERT INTO Payment VALUES
(1,1,359.38,'2026-11-20 10:55:00','UPI','Successful','TXN-EV-0001');
INSERT INTO Station_Assignment VALUES
(1,1,1,'2026-01-01',NULL,'Station Supervisor');
INSERT INTO Maintenance_Record VALUES
(1,2,1,'Routine Inspection','2026-11-18','2026-11-18','Completed');
INSERT INTO Feedback VALUES
(1,1,1,1,5,'Charging was convenient and quick.','2026-11-20 11:10:00'),
(2,2,1,NULL,4,'Station location was easy to find.','2026-11-21 13:15:00');

-- PHASE 3: SQL CONCEPTS / QUERY DEMONSTRATIONS
SHOW TABLES;
SELECT * FROM Customer;
SELECT * FROM EV_Vehicle;
SELECT * FROM Charging_Station;
SELECT * FROM Charging_Point;
SELECT * FROM Booking;
SELECT * FROM Charging_Session;
SELECT * FROM Tariff;
SELECT * FROM Payment;
SELECT * FROM Operator;
SELECT * FROM Station_Assignment;
SELECT * FROM Maintenance_Record;
SELECT * FROM Feedback;

-- WHERE, AND, ORDER BY, DISTINCT
SELECT Name,Email FROM Customer WHERE Account_Status='Active' ORDER BY Name;
SELECT DISTINCT Connector_Type FROM Charging_Point;
-- INNER JOIN and LEFT JOIN
SELECT b.Booking_ID,c.Name AS Customer_Name,v.Registration_No,p.Point_ID,p.Connector_Type,b.Booking_Start,b.Booking_End,b.Booking_Status
FROM Booking b JOIN Customer c ON c.Customer_ID=b.Customer_ID
JOIN EV_Vehicle v ON v.Vehicle_ID=b.Vehicle_ID JOIN Charging_Point p ON p.Point_ID=b.Point_ID;
SELECT b.Booking_ID,cs.Session_ID,cs.Energy_Consumed,pay.Amount,pay.Payment_Status
FROM Booking b LEFT JOIN Charging_Session cs ON cs.Booking_ID=b.Booking_ID
LEFT JOIN Payment pay ON pay.Session_ID=cs.Session_ID;
-- Aggregate functions, GROUP BY, HAVING
SELECT Point_ID,COUNT(*) AS Total_Bookings FROM Booking GROUP BY Point_ID HAVING COUNT(*)>=1;
SELECT AVG(Rating) AS Average_Rating,MAX(Rating) AS Highest_Rating FROM Feedback;
-- Subquery
SELECT Name FROM Customer WHERE Customer_ID IN (SELECT Customer_ID FROM Booking);
-- UPDATE and DELETE examples (run only when you intend to change data)
-- UPDATE Customer SET Phone='9999999999' WHERE Customer_ID=1;
-- DELETE FROM Feedback WHERE Feedback_ID=2;
-- VIEW and INDEX
CREATE OR REPLACE VIEW Booking_Details AS
SELECT b.Booking_ID,c.Name AS Customer_Name,v.Registration_No,p.Connector_Type,b.Booking_Start,b.Booking_End,b.Booking_Status
FROM Booking b JOIN Customer c ON c.Customer_ID=b.Customer_ID
JOIN EV_Vehicle v ON v.Vehicle_ID=b.Vehicle_ID JOIN Charging_Point p ON p.Point_ID=b.Point_ID;
SELECT * FROM Booking_Details;
CREATE INDEX idx_booking_point_time ON Booking(Point_ID,Booking_Start,Booking_End);

-- PHASE 4: STORED PROGRAMS
DROP PROCEDURE IF EXISTS sp_cursor_booking_activity;
DROP PROCEDURE IF EXISTS sp_cursor_maintenance_report;
DROP PROCEDURE IF EXISTS sp_confirm_booking;
DROP PROCEDURE IF EXISTS sp_complete_charging_session;
DROP FUNCTION IF EXISTS fn_calculate_session_cost;
DROP FUNCTION IF EXISTS fn_booking_duration_minutes;
DROP TRIGGER IF EXISTS trg_validate_booking_before_insert;
DROP TRIGGER IF EXISTS trg_sync_point_status_after_session_update;
DELIMITER //
CREATE PROCEDURE sp_cursor_booking_activity()
BEGIN
 DECLARE v_done INT DEFAULT 0; DECLARE v_booking_id BIGINT; DECLARE v_customer_name VARCHAR(120);
 DECLARE v_registration_no VARCHAR(30); DECLARE v_point_id BIGINT; DECLARE v_connector VARCHAR(50);
 DECLARE v_start DATETIME; DECLARE v_end DATETIME; DECLARE v_status VARCHAR(20);
 DECLARE cur_booking CURSOR FOR
  SELECT b.Booking_ID,c.Name,v.Registration_No,p.Point_ID,p.Connector_Type,b.Booking_Start,b.Booking_End,b.Booking_Status
  FROM Booking b JOIN Customer c ON c.Customer_ID=b.Customer_ID
  JOIN EV_Vehicle v ON v.Vehicle_ID=b.Vehicle_ID JOIN Charging_Point p ON p.Point_ID=b.Point_ID ORDER BY b.Booking_ID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DROP TEMPORARY TABLE IF EXISTS tmp_booking_activity;
 CREATE TEMPORARY TABLE tmp_booking_activity(Booking_ID BIGINT,Customer_Name VARCHAR(120),Registration_No VARCHAR(30),Point_ID BIGINT,Connector_Type VARCHAR(50),Booking_Start DATETIME,Booking_End DATETIME,Booking_Status VARCHAR(20));
 OPEN cur_booking;
 booking_loop: LOOP
  FETCH cur_booking INTO v_booking_id,v_customer_name,v_registration_no,v_point_id,v_connector,v_start,v_end,v_status;
  IF v_done=1 THEN LEAVE booking_loop; END IF;
  INSERT INTO tmp_booking_activity VALUES(v_booking_id,v_customer_name,v_registration_no,v_point_id,v_connector,v_start,v_end,v_status);
 END LOOP;
 CLOSE cur_booking; SELECT * FROM tmp_booking_activity ORDER BY Booking_ID;
END//
CREATE PROCEDURE sp_cursor_maintenance_report()
BEGIN
 DECLARE v_done INT DEFAULT 0; DECLARE v_id BIGINT; DECLARE v_point BIGINT; DECLARE v_operator VARCHAR(120);
 DECLARE v_type VARCHAR(100); DECLARE v_reported DATE; DECLARE v_completed DATE; DECLARE v_status VARCHAR(20);
 DECLARE cur_maintenance CURSOR FOR
  SELECT mr.Maintenance_ID,mr.Point_ID,o.Name,mr.Maintenance_Type,mr.Reported_Date,mr.Completion_Date,mr.Maintenance_Status
  FROM Maintenance_Record mr JOIN Operator o ON o.Operator_ID=mr.Operator_ID ORDER BY mr.Reported_Date,mr.Maintenance_ID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DROP TEMPORARY TABLE IF EXISTS tmp_maintenance_report;
 CREATE TEMPORARY TABLE tmp_maintenance_report(Maintenance_ID BIGINT,Point_ID BIGINT,Operator_Name VARCHAR(120),Maintenance_Type VARCHAR(100),Reported_Date DATE,Completion_Date DATE,Maintenance_Status VARCHAR(20));
 OPEN cur_maintenance;
 maintenance_loop: LOOP
  FETCH cur_maintenance INTO v_id,v_point,v_operator,v_type,v_reported,v_completed,v_status;
  IF v_done=1 THEN LEAVE maintenance_loop; END IF;
  INSERT INTO tmp_maintenance_report VALUES(v_id,v_point,v_operator,v_type,v_reported,v_completed,v_status);
 END LOOP;
 CLOSE cur_maintenance; SELECT * FROM tmp_maintenance_report ORDER BY Reported_Date,Maintenance_ID;
END//
CREATE PROCEDURE sp_confirm_booking(IN p_booking_id BIGINT,OUT p_message VARCHAR(200))
BEGIN
 DECLARE v_count INT DEFAULT 0; DECLARE v_point BIGINT; DECLARE v_start DATETIME; DECLARE v_end DATETIME;
 DECLARE v_status VARCHAR(20); DECLARE v_conflicts INT DEFAULT 0; DECLARE v_maintenance INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_count FROM Booking WHERE Booking_ID=p_booking_id;
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Booking ID does not exist'; END IF;
 SELECT Point_ID,Booking_Start,Booking_End,Booking_Status INTO v_point,v_start,v_end,v_status FROM Booking WHERE Booking_ID=p_booking_id FOR UPDATE;
 IF v_status<>'Pending' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Only Pending bookings can be confirmed'; END IF;
 SELECT COUNT(*) INTO v_conflicts FROM Booking WHERE Point_ID=v_point AND Booking_ID<>p_booking_id AND Booking_Status='Confirmed' AND Booking_Start<v_end AND Booking_End>v_start;
 IF v_conflicts>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Overlapping confirmed booking exists for this point'; END IF;
 SELECT COUNT(*) INTO v_maintenance FROM Maintenance_Record WHERE Point_ID=v_point AND Maintenance_Status IN('Open','In_Progress');
 IF v_maintenance>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Charging point is under maintenance'; END IF;
 UPDATE Booking SET Booking_Status='Confirmed' WHERE Booking_ID=p_booking_id;
 COMMIT; SET p_message='Booking confirmed successfully';
END//
CREATE PROCEDURE sp_complete_charging_session(IN p_session_id BIGINT,IN p_energy DECIMAL(10,3),IN p_payment_method VARCHAR(10),OUT p_amount DECIMAL(12,2))
BEGIN
 DECLARE v_count INT DEFAULT 0; DECLARE v_status VARCHAR(20); DECLARE v_point BIGINT; DECLARE v_start DATETIME; DECLARE v_rate DECIMAL(10,4);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 IF p_energy IS NULL OR p_energy<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Energy must be zero or a positive value'; END IF;
 IF p_payment_method NOT IN('Card','UPI','Wallet','Other') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid payment method'; END IF;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_count FROM Charging_Session WHERE Session_ID=p_session_id;
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Charging session does not exist'; END IF;
 SELECT Session_Status,Point_ID,Start_Time INTO v_status,v_point,v_start FROM Charging_Session WHERE Session_ID=p_session_id FOR UPDATE;
 IF v_status<>'In_Progress' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Only an In_Progress session can be completed'; END IF;
 SELECT COUNT(*) INTO v_count FROM Payment WHERE Session_ID=p_session_id;
 IF v_count>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment already exists for this session'; END IF;
 SELECT COUNT(*) INTO v_count FROM Tariff t JOIN Charging_Point cp ON cp.Station_ID=t.Station_ID
 WHERE cp.Point_ID=v_point AND t.Pricing_Type='Per_kWh' AND t.Effective_From<=v_start AND (t.Effective_To IS NULL OR t.Effective_To>v_start);
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No applicable Per_kWh tariff found'; END IF;
 SELECT t.Rate_Per_kWh INTO v_rate FROM Tariff t JOIN Charging_Point cp ON cp.Station_ID=t.Station_ID
 WHERE cp.Point_ID=v_point AND t.Pricing_Type='Per_kWh' AND t.Effective_From<=v_start AND (t.Effective_To IS NULL OR t.Effective_To>v_start)
 ORDER BY t.Effective_From DESC LIMIT 1;
 SET p_amount=ROUND(p_energy*v_rate,2);
 UPDATE Charging_Session SET Energy_Consumed=p_energy,End_Time=NOW(),Session_Status='Completed' WHERE Session_ID=p_session_id;
 INSERT INTO Payment(Session_ID,Amount,Payment_Time,Payment_Method,Payment_Status) VALUES(p_session_id,p_amount,NOW(),p_payment_method,'Pending');
 COMMIT;
END//
CREATE FUNCTION fn_calculate_session_cost(p_session_id BIGINT) RETURNS DECIMAL(12,2) READS SQL DATA
BEGIN
 DECLARE v_count INT DEFAULT 0; DECLARE v_point BIGINT; DECLARE v_start DATETIME; DECLARE v_energy DECIMAL(10,3); DECLARE v_rate DECIMAL(10,4);
 SELECT COUNT(*) INTO v_count FROM Charging_Session WHERE Session_ID=p_session_id;
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Session ID not found'; END IF;
 SELECT Point_ID,Start_Time,Energy_Consumed INTO v_point,v_start,v_energy FROM Charging_Session WHERE Session_ID=p_session_id;
 IF v_energy IS NULL OR v_energy<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Session energy is missing or invalid'; END IF;
 SELECT COUNT(*) INTO v_count FROM Tariff t JOIN Charging_Point cp ON cp.Station_ID=t.Station_ID
 WHERE cp.Point_ID=v_point AND t.Pricing_Type='Per_kWh' AND t.Effective_From<=v_start AND (t.Effective_To IS NULL OR t.Effective_To>v_start);
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No applicable Per_kWh tariff found'; END IF;
 SELECT t.Rate_Per_kWh INTO v_rate FROM Tariff t JOIN Charging_Point cp ON cp.Station_ID=t.Station_ID
 WHERE cp.Point_ID=v_point AND t.Pricing_Type='Per_kWh' AND t.Effective_From<=v_start AND (t.Effective_To IS NULL OR t.Effective_To>v_start)
 ORDER BY t.Effective_From DESC LIMIT 1;
 RETURN ROUND(v_energy*v_rate,2);
END//
CREATE FUNCTION fn_booking_duration_minutes(p_booking_id BIGINT) RETURNS INT READS SQL DATA
BEGIN
 DECLARE v_count INT DEFAULT 0; DECLARE v_start DATETIME; DECLARE v_end DATETIME;
 SELECT COUNT(*) INTO v_count FROM Booking WHERE Booking_ID=p_booking_id;
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Booking ID not found'; END IF;
 SELECT Booking_Start,Booking_End INTO v_start,v_end FROM Booking WHERE Booking_ID=p_booking_id;
 IF v_end<=v_start THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Booking end must be later than booking start'; END IF;
 RETURN TIMESTAMPDIFF(MINUTE,v_start,v_end);
END//
CREATE TRIGGER trg_validate_booking_before_insert BEFORE INSERT ON Booking FOR EACH ROW
BEGIN
 DECLARE v_count INT DEFAULT 0;
 IF NEW.Booking_End<=NEW.Booking_Start THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Booking end must be later than booking start'; END IF;
 SELECT COUNT(*) INTO v_count FROM EV_Vehicle WHERE Vehicle_ID=NEW.Vehicle_ID AND Customer_ID=NEW.Customer_ID;
 IF v_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Vehicle does not belong to the selected customer'; END IF;
 SELECT COUNT(*) INTO v_count FROM Maintenance_Record WHERE Point_ID=NEW.Point_ID AND Maintenance_Status IN('Open','In_Progress');
 IF v_count>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Charging point is under maintenance'; END IF;
 IF NEW.Booking_Status='Confirmed' THEN
  SELECT COUNT(*) INTO v_count FROM Booking WHERE Point_ID=NEW.Point_ID AND Booking_Status='Confirmed' AND Booking_Start<NEW.Booking_End AND Booking_End>NEW.Booking_Start;
  IF v_count>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Confirmed booking overlaps an existing booking'; END IF;
 END IF;
END//
CREATE TRIGGER trg_sync_point_status_after_session_update AFTER UPDATE ON Charging_Session FOR EACH ROW
BEGIN
 IF OLD.Session_Status<>NEW.Session_Status THEN
  IF NEW.Session_Status='In_Progress' THEN UPDATE Charging_Point SET Point_Status='In_Use' WHERE Point_ID=NEW.Point_ID;
  ELSEIF NEW.Session_Status IN('Completed','Interrupted') THEN
   IF EXISTS(SELECT 1 FROM Maintenance_Record WHERE Point_ID=NEW.Point_ID AND Maintenance_Status IN('Open','In_Progress')) THEN
    UPDATE Charging_Point SET Point_Status='Maintenance' WHERE Point_ID=NEW.Point_ID;
   ELSE UPDATE Charging_Point SET Point_Status='Available' WHERE Point_ID=NEW.Point_ID;
   END IF;
  END IF;
 END IF;
END//
DELIMITER ;

-- PHASE 4: TEST / DEMONSTRATE PROGRAMS
CALL sp_cursor_booking_activity();
CALL sp_cursor_maintenance_report();
SELECT fn_calculate_session_cost(1) AS Charging_Cost;       -- expected 359.38
SELECT fn_booking_duration_minutes(1) AS Duration_Minutes; -- expected 60

-- Booking 2 is Confirmed in sample data. To demonstrate confirmation,
-- first set it Pending, then execute these statements separately:
-- UPDATE Booking SET Booking_Status='Pending' WHERE Booking_ID=2;
-- SET @booking_message='';
-- CALL sp_confirm_booking(2,@booking_message);
-- SELECT @booking_message AS Result;

-- To demonstrate completion, create a session only if Booking 2 has none:
-- INSERT INTO Charging_Session(Booking_ID,Point_ID,Start_Time,Session_Status)
-- VALUES(2,2,'2026-11-21 12:05:00','In_Progress');
-- SET @amount=0;
-- CALL sp_complete_charging_session(2,20.000,'UPI',@amount);
-- SELECT @amount AS Amount_To_Pay;
-- SELECT * FROM Payment WHERE Session_ID=2;

-- Verification
SHOW PROCEDURE STATUS WHERE Db='EV_Charging_DB';
SHOW FUNCTION STATUS WHERE Db='EV_Charging_DB';
SHOW TRIGGERS FROM EV_Charging_DB;
