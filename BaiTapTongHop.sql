CREATE DATABASE IF NOT EXISTS hospital;
USE hospital;

DROP TABLE IF EXISTS Vitals_Logs;
DROP TABLE IF EXISTS Patients;

CREATE TABLE Patients (
    Patient_ID VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID VARCHAR(5),
    Heart_Rate INT,
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID),
    CONSTRAINT CHK_HeartRate CHECK (Heart_Rate > 0)
);

INSERT INTO Patients (Patient_ID, Full_Name, Admission_Time) VALUES
('P001', 'Nguyen Van A', '2026-05-01 08:00:00'),
('P002', 'Tran Thi B', '2026-05-01 09:30:00'),
('P003', 'Le Van C', '2026-05-02 14:15:00');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time) VALUES
('P001', 75, '120/80', '2026-05-01 08:05:00'),
('P001', 78, '122/82', '2026-05-01 12:00:00'),
('P002', 90, '130/85', '2026-05-01 10:00:00'),
('P003', 65, '110/70', '2026-05-02 14:30:00'),
('P002', 130, '140/90', '2026-05-01 16:00:00'), 
('P002', NULL, '110/70', '2026-05-01 18:00:00'); 
CREATE INDEX idx_patient_time 
ON Vitals_Logs (Patient_ID, Record_Time DESC);

CREATE OR REPLACE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID, 
    p.Full_Name, 
    p.Admission_Time,
    COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate, 
    v.Blood_Pressure, 
    v.Record_Time,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        WHEN v.Heart_Rate IS NULL THEN 'Pending'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN Vitals_Logs v ON p.Patient_ID = v.Patient_ID
AND v.Record_Time = (
    SELECT MAX(v2.Record_Time) 
    FROM Vitals_Logs v2 
    WHERE v2.Patient_ID = p.Patient_ID
);

SELECT * FROM ER_Dashboard_View;

INSERT INTO ER_Dashboard_View (Patient_ID, Full_Name) VALUES ('P004', 'Test Security');
INSERT INTO ER_Dashboard_View (Patient_ID, Full_Name) VALUES ('P004', 'Test Security');