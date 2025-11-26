-- ======================================
-- DDL SCRIPT
-- ======================================

-- Creating Department
CREATE TABLE Department(
    DepartmentID NUMBER PRIMARY KEY,
    DeptName VARCHAR2(100) UNIQUE NOT NULL,
    Location VARCHAR2(100)
);

-- Creating Faculty
CREATE TABLE Faculty(
    FacultyID NUMBER PRIMARY KEY,
    FirstName VARCHAR2(50) NOT NULL,
    LastName VARCHAR2(50) NOT NULL,
    Email VARCHAR2(100) UNIQUE,
    HireDate DATE DEFAULT SYSDATE,
    Title VARCHAR2(50),
    DeptID NUMBER NOT NULL,
    CONSTRAINT fk_faculty_dept FOREIGN KEY(DeptID)
        REFERENCES Department(DepartmentID) ON DELETE CASCADE
);

-- Creating Student
CREATE TABLE Student(
    StudentID NUMBER PRIMARY KEY,
    FirstName VARCHAR2(50) NOT NULL,
    LastName VARCHAR2(50) NOT NULL,
    Email VARCHAR2(100) UNIQUE,
    EnrollYear NUMBER(4),
    DeptID NUMBER,
    CONSTRAINT fk_student_dept FOREIGN KEY(DeptID)
        REFERENCES Department(DepartmentID) ON DELETE SET NULL
);

-- Creating Course
CREATE TABLE Course(
    CourseID NUMBER PRIMARY KEY,
    CourseCode VARCHAR2(20) UNIQUE NOT NULL,
    Title VARCHAR2(200) NOT NULL,
    CreditHours NUMBER(2) CHECK(CreditHours BETWEEN 1 AND 6),
    DeptID NUMBER NOT NULL,
    CONSTRAINT fk_course_dept FOREIGN KEY(DeptID)
        REFERENCES Department(DepartmentID)
);

-- Creating Section
CREATE TABLE Section(
    SectionID NUMBER PRIMARY KEY,
    CourseID NUMBER NOT NULL,
    FacultyID NUMBER NOT NULL,
    Semester VARCHAR2(10) NOT NULL,
    Year NUMBER(4) NOT NULL,
    SectionNo VARCHAR2(10) NOT NULL,
    Capacity NUMBER DEFAULT 30 CHECK(Capacity >= 0),
    CONSTRAINT fk_section_course FOREIGN KEY(CourseID)
        REFERENCES Course(CourseID) ON DELETE CASCADE,
    CONSTRAINT fk_section_faculty FOREIGN KEY(FacultyID)
        REFERENCES Faculty(FacultyID)
);

CREATE UNIQUE INDEX idx_sec_unique ON Section(CourseID, Semester, Year, SectionNo);

-- Creating Enrollment
CREATE TABLE Enrollment(
    EnrollmentID NUMBER PRIMARY KEY,
    StudentID NUMBER NOT NULL,
    SectionID NUMBER NOT NULL,
    Semester VARCHAR2(10) NOT NULL,
    Year NUMBER(4) NOT NULL,
    Grade VARCHAR2(2),
    CONSTRAINT fk_enroll_student FOREIGN KEY(StudentID)
        REFERENCES Student(StudentID) ON DELETE CASCADE,
    CONSTRAINT fk_enroll_section FOREIGN KEY(SectionID)
        REFERENCES Section(SectionID) ON DELETE CASCADE,
    CONSTRAINT uc_enroll UNIQUE(StudentID, SectionID)
);

-- Creating Project
CREATE TABLE Project(
    ProjectID NUMBER PRIMARY KEY,
    Title VARCHAR2(300) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    PI_FacultyID NUMBER NOT NULL,
    CONSTRAINT fk_project_pi FOREIGN KEY(PI_FacultyID)
        REFERENCES Faculty(FacultyID)
);

ALTER TABLE Project ADD CONSTRAINT chk_project_dates CHECK(EndDate IS NULL OR EndDate >= StartDate);

-- Creating ProjectMember
CREATE TABLE ProjectMember(
    ProjectID NUMBER NOT NULL,
    MemberType VARCHAR2(10) CHECK(MemberType IN ('FACULTY','STUDENT')),
    MemberID NUMBER NOT NULL,
    Role VARCHAR2(100),
    PRIMARY KEY(ProjectID, MemberType, MemberID),
    CONSTRAINT fk_pm_project FOREIGN KEY(ProjectID)
        REFERENCES Project(ProjectID) ON DELETE CASCADE
);

-- Creating Publication
CREATE TABLE Publication(
    PublicationID NUMBER PRIMARY KEY,
    ProjectID NUMBER NOT NULL,
    Title VARCHAR2(400) NOT NULL,
    PubYear NUMBER(4),
    PubType VARCHAR2(50),
    DOI VARCHAR2(200),
    CONSTRAINT fk_pub_project FOREIGN KEY(ProjectID)
        REFERENCES Project(ProjectID) ON DELETE CASCADE
);

COMMIT;


-- ======================================
-- SAMPLE DATA
-- ======================================

-- Inserting Departments
INSERT INTO Department VALUES(1,'Computer Science','Main Campus');
INSERT INTO Department VALUES(2,'Software Engineering','Tech Block');
INSERT INTO Department VALUES(3,'Electrical Engineering','EE Building');

-- Inserting Faculty
INSERT INTO Faculty VALUES(1,'Din','Muhammad','din.muh@univ.edu',DATE '2015-08-01','Professor',2);
INSERT INTO Faculty VALUES(2,'Aisha','Khan','aisha.khan@univ.edu',DATE '2018-03-15','Assistant Professor',2);
INSERT INTO Faculty VALUES(3,'Imran','Ali','imran.ali@univ.edu',DATE '2020-01-10','Lecturer',1);

-- Inserting Students
INSERT INTO Student VALUES(1,'Muhammad','Suleman','m.suleman@student.univ.edu',2023,2);
INSERT INTO Student VALUES(2,'Sara','Hussain','sara.h@student.univ.edu',2022,2);
INSERT INTO Student VALUES(3,'Bilal','Shah','bilal.shah@student.univ.edu',2021,1);

COMMIT;

-- Inserting Courses
INSERT INTO Course VALUES(1,'SW426','Software Quality Engineering',3,2);
INSERT INTO Course VALUES(2,'CS301','Database Systems',3,1);
INSERT INTO Course VALUES(3,'SW310','Software Engineering',3,2);

-- Inserting Sections
INSERT INTO Section VALUES(1,1,1,'Fall',2025,'A',40);
INSERT INTO Section VALUES(2,2,3,'Fall',2025,'A',35);
INSERT INTO Section VALUES(3,3,2,'Spring',2025,'B',30);

-- Inserting Enrollment
INSERT INTO Enrollment VALUES(1,1,1,'Fall',2025,'A');
INSERT INTO Enrollment VALUES(2,2,1,'Fall',2025,'B+');
INSERT INTO Enrollment VALUES(3,3,2,'Fall',2025,'A-');

-- Inserting Projects
INSERT INTO Project VALUES(1,'Smart Attendance System',DATE '2024-01-01',NULL,1);
INSERT INTO Project VALUES(2,'Research on Code Quality Metrics',DATE '2023-06-01',DATE '2024-12-31',1);
INSERT INTO Project VALUES(3,'AI-Based Risk Prediction',DATE '2024-03-15',NULL,2);

-- Inserting Project Members
INSERT INTO ProjectMember VALUES(1,'FACULTY',1,'Principal Investigator');
INSERT INTO ProjectMember VALUES(1,'STUDENT',1,'Research Assistant');
INSERT INTO ProjectMember VALUES(2,'FACULTY',1,'Principal Investigator');
INSERT INTO ProjectMember VALUES(2,'FACULTY',2,'Co-Investigator');

-- Inserting Publications
INSERT INTO Publication VALUES(1,2,'Measuring Code Smells for Predictive Models',2024,'Journal','10.1000/j.journal.2024.001');
INSERT INTO Publication VALUES(2,2,'Conference Paper on Quality Metrics',2023,'Conference',NULL);
INSERT INTO Publication VALUES(3,1,'AI-Based Risk Prediction Model',2024,'Journal','10.2000/ai.2024.002');
INSERT INTO Publication VALUES(4,1,'Progress Report for Smart Attendance Project',2025,'Report',NULL);

COMMIT;

-- Creating Indexes
CREATE INDEX idx_std_email ON Student(Email);
CREATE INDEX idx_fac_email ON Faculty(Email);

-- ======================================
-- TRIGGER
-- ======================================

-- Trigger for section capacity
CREATE OR REPLACE TRIGGER trg_check_capacity
BEFORE INSERT ON Enrollment
FOR EACH ROW
DECLARE
    v_cap NUMBER;
    v_count NUMBER;
BEGIN
SELECT Capacity INTO v_cap FROM Section WHERE SectionID = :NEW.SectionID;
SELECT COUNT(*) INTO v_count FROM Enrollment WHERE SectionID = :NEW.SectionID;

    IF v_count >= v_cap THEN
        RAISE_APPLICATION_ERROR(-20001,'Section is already full, cannot enroll');
    END IF;
END;
/
-- trigger created

-- ======================================
-- PROCEDURE
-- ======================================

-- Procedure to add publication
CREATE OR REPLACE PROCEDURE Add_Publication(
    p_ProjectID IN NUMBER,
    p_Title IN VARCHAR2,
    p_PubYear IN NUMBER,
    p_PubType IN VARCHAR2,
    p_DOI IN VARCHAR2)
AS
BEGIN
    INSERT INTO Publication(ProjectID,Title,PubYear,PubType,DOI)
    VALUES(p_ProjectID,p_Title,p_PubYear,p_PubType,p_DOI);
    COMMIT;
END;
/
-- procedure created

-- Transaction Example
SAVEPOINT sp1;
INSERT INTO Student VALUES(99,'Temp','Student','temp@student.univ.edu',2025,2);
ROLLBACK TO sp1;

INSERT INTO Publication VALUES(5,1,'Interim Progress Report',2025,'Report',NULL);
COMMIT;

-- ======================================
-- VIEW
-- ======================================

-- Creating View
CREATE OR REPLACE VIEW vw_project_members AS
SELECT pm.ProjectID,
       pm.MemberType,
       pm.MemberID,
       pm.Role,
       CASE
           WHEN pm.MemberType='FACULTY'
           THEN (SELECT FirstName||' '||LastName FROM Faculty f WHERE f.FacultyID=pm.MemberID)
           WHEN pm.MemberType='STUDENT'
           THEN (SELECT FirstName||' '||LastName FROM Student s WHERE s.StudentID=pm.MemberID)
       END AS MemberName
FROM ProjectMember pm;
COMMIT;

-- ======================================
-- REQUIRED SQL QUERIES
-- ======================================

-- Basic SELECT
SELECT * FROM Student ORDER BY EnrollYear DESC;

-- INNER JOIN
SELECT s.FirstName, s.LastName, d.DeptName
FROM Student s
INNER JOIN Department d ON s.DeptID = d.DepartmentID;
-- LEFT JOIN
SELECT c.CourseCode, c.Title, s.SectionNo
FROM Course c
LEFT JOIN Section s ON c.CourseID = s.CourseID;

-- RIGHT JOIN
SELECT s.SectionID, c.CourseCode
FROM Course c
RIGHT JOIN Section s ON c.CourseID = s.CourseID;

-- FULL JOIN
SELECT d.DeptName, f.FirstName
FROM Department d
FULL JOIN Faculty f ON d.DepartmentID = f.DeptID;

-- SELF JOIN
SELECT f1.FirstName AS A, f2.FirstName AS B, EXTRACT(YEAR FROM f1.HireDate) AS HY
FROM Faculty f1
JOIN Faculty f2 ON EXTRACT(YEAR FROM f1.HireDate)=EXTRACT(YEAR FROM f2.HireDate)
WHERE f1.FacultyID < f2.FacultyID;

-- GROUP BY AND HAVING
SELECT DeptID, COUNT(*) AS Total
FROM Student
GROUP BY DeptID
HAVING COUNT(*) > 0;

-- Subquery
SELECT Title FROM Course
WHERE DeptID = (SELECT DepartmentID FROM Department WHERE Location='Tech Block');
-- Publications per project
SELECT ProjectID, COUNT(*) AS TotalPublications
FROM Publication
GROUP BY ProjectID
HAVING COUNT(*) >= 1;
-- View usage
SELECT * FROM vw_project_members ORDER BY ProjectID;

