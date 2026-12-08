-- Hospital Management Database
-- SQL Server learning project. All sample records are fictional.
IF DB_ID(N'HospitalManagementDB') IS NULL
    CREATE DATABASE HospitalManagementDB;
GO
USE HospitalManagementDB;
GO

-- Drop child tables first so the script can be re-run.
IF OBJECT_ID(N'dbo.Prescriptions', N'U') IS NOT NULL DROP TABLE dbo.Prescriptions;
IF OBJECT_ID(N'dbo.Admissions', N'U') IS NOT NULL DROP TABLE dbo.Admissions;
IF OBJECT_ID(N'dbo.Appointments', N'U') IS NOT NULL DROP TABLE dbo.Appointments;
IF OBJECT_ID(N'dbo.Doctors', N'U') IS NOT NULL DROP TABLE dbo.Doctors;
IF OBJECT_ID(N'dbo.Departments', N'U') IS NOT NULL DROP TABLE dbo.Departments;
IF OBJECT_ID(N'dbo.Patients', N'U') IS NOT NULL DROP TABLE dbo.Patients;
GO

CREATE TABLE dbo.Departments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL UNIQUE,
    Location NVARCHAR(100) NULL
);

CREATE TABLE dbo.Patients (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    DateOfBirth DATE NULL,
    Gender NVARCHAR(10) NULL CHECK (Gender IN (N'Male', N'Female')),
    Phone NVARCHAR(20) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.Doctors (
    DoctorID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentID INT NOT NULL,
    FullName NVARCHAR(120) NOT NULL,
    Specialty NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NULL,
    CONSTRAINT FK_Doctors_Departments FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Departments(DepartmentID)
);

CREATE TABLE dbo.Appointments (
    AppointmentID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    AppointmentDate DATETIME2 NOT NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT N'Scheduled'
        CHECK (Status IN (N'Scheduled', N'Completed', N'Cancelled')),
    Notes NVARCHAR(300) NULL,
    CONSTRAINT FK_Appointments_Patients FOREIGN KEY (PatientID)
        REFERENCES dbo.Patients(PatientID),
    CONSTRAINT FK_Appointments_Doctors FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctors(DoctorID)
);

CREATE TABLE dbo.Admissions (
    AdmissionID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DepartmentID INT NOT NULL,
    AdmissionDate DATE NOT NULL,
    DischargeDate DATE NULL,
    RoomNumber NVARCHAR(10) NULL,
    CONSTRAINT FK_Admissions_Patients FOREIGN KEY (PatientID)
        REFERENCES dbo.Patients(PatientID),
    CONSTRAINT FK_Admissions_Departments FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Departments(DepartmentID),
    CONSTRAINT CK_Admissions_Dates CHECK
        (DischargeDate IS NULL OR DischargeDate >= AdmissionDate)
);

CREATE TABLE dbo.Prescriptions (
    PrescriptionID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    MedicationName NVARCHAR(120) NOT NULL,
    Dosage NVARCHAR(80) NULL,
    PrescribedDate DATE NOT NULL,
    CONSTRAINT FK_Prescriptions_Patients FOREIGN KEY (PatientID)
        REFERENCES dbo.Patients(PatientID),
    CONSTRAINT FK_Prescriptions_Doctors FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctors(DoctorID)
);
GO

INSERT INTO dbo.Departments (DepartmentName, Location) VALUES
(N'Cardiology', N'Floor 2'),
(N'Pediatrics', N'Floor 1'),
(N'Orthopedics', N'Floor 3'),
(N'Emergency', N'Ground Floor');

INSERT INTO dbo.Patients (FullName, DateOfBirth, Gender, Phone) VALUES
(N'Ahmed Hassan', '1990-03-14', N'Male', '01000000101'),
(N'Mariam Ali', '2002-07-22', N'Female', '01000000102'),
(N'Omar Samir', '1985-11-05', N'Male', '01000000103'),
(N'Farah Mostafa', '2012-01-18', N'Female', '01000000104'),
(N'Nour Adel', '1997-09-09', N'Female', '01000000105');

INSERT INTO dbo.Doctors (DepartmentID, FullName, Specialty, Phone) VALUES
(1, N'Dr. Salma Ibrahim', N'Cardiology', '01100000101'),
(2, N'Dr. Karim Nabil', N'Pediatrics', '01100000102'),
(3, N'Dr. Hany Fawzy', N'Orthopedics', '01100000103'),
(4, N'Dr. Mona Sherif', N'Emergency Medicine', '01100000104');

INSERT INTO dbo.Appointments (PatientID, DoctorID, AppointmentDate, Status, Notes) VALUES
(1, 1, '2026-12-09T09:00:00', N'Scheduled', N'Routine consultation'),
(2, 2, '2026-12-09T10:30:00', N'Completed', N'General check-up'),
(3, 3, '2026-12-10T11:00:00', N'Scheduled', N'Follow-up visit'),
(4, 2, '2026-12-11T12:00:00', N'Scheduled', N'Pediatric consultation'),
(5, 4, '2026-12-08T15:00:00', N'Cancelled', N'Appointment cancelled');

INSERT INTO dbo.Admissions (PatientID, DepartmentID, AdmissionDate, DischargeDate, RoomNumber) VALUES
(1, 1, '2026-12-01', '2026-12-03', N'C201'),
(3, 3, '2026-12-05', NULL, N'O305');

INSERT INTO dbo.Prescriptions (PatientID, DoctorID, MedicationName, Dosage, PrescribedDate) VALUES
(1, 1, N'Example Medication A', N'As directed by physician', '2026-12-03'),
(2, 2, N'Example Medication B', N'As directed by physician', '2026-12-09');

-- Example queries
-- 1. View appointments with patient, doctor, and department details.
SELECT a.AppointmentID, p.FullName AS PatientName, d.FullName AS DoctorName,
       dep.DepartmentName, a.AppointmentDate, a.Status
FROM dbo.Appointments AS a
JOIN dbo.Patients AS p ON a.PatientID = p.PatientID
JOIN dbo.Doctors AS d ON a.DoctorID = d.DoctorID
JOIN dbo.Departments AS dep ON d.DepartmentID = dep.DepartmentID
ORDER BY a.AppointmentDate;

-- 2. List current admissions (patients without a discharge date).
SELECT ad.AdmissionID, p.FullName AS PatientName, dep.DepartmentName,
       ad.AdmissionDate, ad.RoomNumber
FROM dbo.Admissions AS ad
JOIN dbo.Patients AS p ON ad.PatientID = p.PatientID
JOIN dbo.Departments AS dep ON ad.DepartmentID = dep.DepartmentID
WHERE ad.DischargeDate IS NULL;

-- 3. Count doctors in each department.
SELECT dep.DepartmentName, COUNT(d.DoctorID) AS DoctorCount
FROM dbo.Departments AS dep
LEFT JOIN dbo.Doctors AS d ON dep.DepartmentID = d.DepartmentID
GROUP BY dep.DepartmentName
ORDER BY dep.DepartmentName;

-- 4. View prescriptions with patient and doctor names.
SELECT p.FullName AS PatientName, d.FullName AS DoctorName,
       pr.MedicationName, pr.Dosage, pr.PrescribedDate
FROM dbo.Prescriptions AS pr
JOIN dbo.Patients AS p ON pr.PatientID = p.PatientID
JOIN dbo.Doctors AS d ON pr.DoctorID = d.DoctorID;
