CREATE DATABASE Hospital;
USE Hospital;

CREATE TABLE Doctors (
  doctor_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  specialization VARCHAR(50),
  fee DECIMAL(10,2) CHECK (fee > 0)
);
CREATE TABLE Patients (
  patient_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(15),
  city VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE Appointments (
  appt_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT,
  doctor_id INT,
  appt_date DATE,
  status VARCHAR(20) DEFAULT 'Booked',
  FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
  FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);
CREATE TABLE Billing (
  bill_id INT AUTO_INCREMENT PRIMARY KEY,
  appt_id INT,
  amount DECIMAL(10,2),
  FOREIGN KEY (appt_id) REFERENCES Appointments(appt_id)
);
CREATE TABLE Admins (
  admin_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE,
  password_hash VARCHAR(255),
  role VARCHAR(30)
);

INSERT INTO Doctors (name,specialization,fee) VALUES
('Dr. Ravi','Cardiology',800),('Dr. Meena','Dermatology',500),('Dr. Kumar','General',300);
INSERT INTO Patients (name,email,phone,city) VALUES
('Priya','priya@mail.com','9876543210','Chennai'),
('Arun','arun@mail.com','9123456780','Madurai'),
('Sara','sara@mail.com','9988776655','Chennai');
INSERT INTO Appointments (patient_id,doctor_id,appt_date,status) VALUES
(1,1,'2026-11-02','Completed'),(2,3,'2026-11-05','Completed'),
(1,2,'2026-11-20','Booked'),(3,3,'2026-11-22','Cancelled');
INSERT INTO Billing (appt_id,amount) VALUES (1,800),(2,300);
INSERT INTO Admins (username,password_hash,role) VALUES ('admin1',SHA2('admin123',256),'manager');

-- Revenue per doctor
SELECT d.name, SUM(b.amount) AS revenue
FROM Doctors d JOIN Appointments a ON d.doctor_id=a.doctor_id
JOIN Billing b ON a.appt_id=b.appt_id
GROUP BY d.name ORDER BY revenue DESC;

-- Patients with more than 1 appointment
SELECT name FROM Patients WHERE patient_id IN
(SELECT patient_id FROM Appointments GROUP BY patient_id HAVING COUNT(*)>1);

-- Doctors earning above average fee
SELECT name, fee FROM Doctors WHERE fee > (SELECT AVG(fee) FROM Doctors);

-- Auto-create bill when appointment is completed
CREATE TRIGGER AutoBill AFTER UPDATE ON Appointments
FOR EACH ROW
INSERT INTO Billing (appt_id,amount)
SELECT NEW.appt_id, fee FROM Doctors WHERE doctor_id = NEW.doctor_id
AND NEW.status='Completed' AND OLD.status<>'Completed';

DELIMITER //
CREATE PROCEDURE BookAppointment(IN p_pid INT, IN p_did INT, IN p_date DATE)
BEGIN
  INSERT INTO Appointments (patient_id, doctor_id, appt_date)
  VALUES (p_pid, p_did, p_date);
END //
DELIMITER ;

CALL BookAppointment(2, 1, '2026-12-10');
UPDATE Appointments SET status='Completed' WHERE appt_id=3;  -- trigger makes the bill
SELECT * FROM Billing;

START TRANSACTION;
INSERT INTO Appointments (patient_id,doctor_id,appt_date) VALUES (3,2,'2026-12-15');
INSERT INTO Billing (appt_id,amount) VALUES (LAST_INSERT_ID(),500);
ROLLBACK;   -- change to COMMIT to save

CREATE INDEX idx_patient_email ON Patients(email);
EXPLAIN SELECT * FROM Appointments WHERE patient_id = 1;

CREATE VIEW AppointmentSummary AS
SELECT a.appt_id, p.name AS patient, d.name AS doctor, a.appt_date, a.status
FROM Appointments a JOIN Patients p ON a.patient_id=p.patient_id
JOIN Doctors d ON a.doctor_id=d.doctor_id;

SELECT * FROM AppointmentSummary;

DELIMITER //
CREATE FUNCTION SeniorDiscount(amount DECIMAL(10,2)) RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  RETURN amount * 0.20;
END //
DELIMITER ;

SELECT bill_id, amount, SeniorDiscount(amount) AS discount FROM Billing;

CREATE USER 'admin_user'@'localhost' IDENTIFIED BY 'securepassword';
GRANT ALL PRIVILEGES ON Hospital.* TO 'admin_user'@'localhost';
CREATE USER 'reception'@'localhost' IDENTIFIED BY 'password123';
GRANT SELECT, INSERT ON Hospital.Appointments TO 'reception'@'localhost';
GRANT SELECT ON Hospital.Patients TO 'reception'@'localhost';
REVOKE INSERT ON Hospital.Appointments FROM 'reception'@'localhost';
