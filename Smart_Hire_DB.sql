USE smart_hire_db;

CREATE TABLE Employers (
    EmployerID INT PRIMARY KEY,
    CompanyName VARCHAR(100),
    Industry VARCHAR(50),
    Company VARCHAR(50),
    City VARCHAR(50)
);

CREATE TABLE Candidates (
    CandidateID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Gender VARCHAR(10),
    Age INT,
    City VARCHAR(50),
    Education VARCHAR(50),
    ExperienceYears INT
);

CREATE TABLE Skills (
    SkillID INT PRIMARY KEY,
    SkillName VARCHAR(50)
);

CREATE TABLE CandidateSkills (
    CandidateID INT,
    SkillID INT,
    PRIMARY KEY (CandidateID,SkillID),
    FOREIGN KEY (CandidateID) REFERENCES Candidates(CandidateID),
    FOREIGN KEY (SkillID) REFERENCES Skills(SkillID)
);

CREATE TABLE Jobs (
    JobID INT PRIMARY KEY,
    EmployerID INT,
    Title VARCHAR(100),
    Category VARCHAR(50),
    Location VARCHAR(50),
    Salary DECIMAL(10,2),
    PostedDate DATE,
    Status VARCHAR(20),
    FOREIGN KEY (EmployerID) REFERENCES Employers(EmployerID)
);

CREATE TABLE Applications (
    ApplicationID INT PRIMARY KEY,
    JobID INT,
    CandidateID INT,
    AppliedDate DATE,
    Status VARCHAR(20),
    FOREIGN KEY (JobID) REFERENCES Jobs(JobID),
    FOREIGN KEY (CandidateID) REFERENCES Candidates(CandidateID)
);

CREATE TABLE Interviews (
    InterviewID INT PRIMARY KEY,
    ApplicationID INT,
    Stage VARCHAR(50),
    Feedback VARCHAR(50),
    Result VARCHAR(20),
    InterviewDate DATE,
    FOREIGN KEY (ApplicationID) REFERENCES Applications(ApplicationID)
);

CREATE TABLE Hires(
    HireId INT PRIMARY KEY,
    ApplicationID INT,
    HiredDate DATE,
    SalaryOffered DECIMAL(10,2),
    FOREIGN KEY (ApplicationID) REFERENCES Applications(ApplicationID)
);

#Analytical Queries
#1. Top 5 Most In-Demand Skills

SELECT s.SkillName,COUNT(cs.CandidateID) AS CandidateCount
FROM CandidateSkills cs
JOIN Skills s ON cs.SkillID = s.SkillID
GROUP BY s.SkillName
ORDER BY CandidateCount DESC
LIMIT 5;

#2. Cities With the Most Job Openings

SELECT Location,COUNT(*) AS JobCount
FROM Jobs
WHERE Status = 'Open'
GROUP BY Location
ORDER BY JobCount DESC;

#3. Candidate Interview Success Rate

SELECT c.FullName,
       COUNT(i.InterviewID) AS TotalInterviews,
       SUM(CASE WHEN i.Result ='Pass' THEN 1 ELSE 0 END) AS Passed,
       ROUND((SUM(CASE WHEN i.Result = 'Pass' THEN 1 ELSE 0 END)/ COUNT(i.InterviewID)) * 100, 2) AS SuccessRate
FROM Candidates c
JOIN Applications a ON c.CandidateID = a.CandidateID
JOIN Interviews i ON a.ApplicationID = i.ApplicationID
GROUP BY c.FullName
ORDER BY SuccessRate DESC
LIMIT 10;

#4. Hiring Conversion Rate by Job Title

SELECT j.Title, 
       COUNT(a.ApplicationID) AS Applications,
       COUNT(h.HireID) AS Hires,
       ROUND((COUNT(h.HireID) / COUNT(a.ApplicationID)) * 100, 2) AS ConversionRate
FROM Jobs j
JOIN Applications a ON j.JobID = a.JobID
LEFT JOIN Hires h ON a.ApplicationID = h.ApplicationID
GROUP BY j.Title
ORDER BY ConversionRate DESC;

#5. Average Salary Offered by Industry

SELECT e.Industry,ROUND(AVG(h.SalaryOffered),2) AS AvgOfferedSalary
FROM Employers e
JOIN Jobs j ON e.EmployerID = j.EmployerID
JOIN Applications a ON j.JobId =a.JobID
JOIN Hires h ON a.ApplicationID = h.ApplicationID
GROUP BY e.Industry
ORDER BY AvgOfferedSalary DESC;

#6. Gender Distribution in Hiring

SELECT c.Gender,COUNT(h.HireID) AS Hires
FROM Candidates c
JOIN Applications a ON c.CandidateID = a.CandidateID
JOIN Hires h ON a.ApplicationID = h.ApplicationID
GROUP BY c.GENDER;

#7. Average Experience of Hired Candidates

SELECT ROUND(AVG(c.ExperienceYears), 2) AS AvgExperience
FROM Candidates c
JOIN Applications a ON c.CandidateID = a.CandidateID
JOIN Hires h ON a.ApplicationID = h.ApplicationID;

# 8. Jobs With the Highest Applications

SELECT j.Title, COUNT(a.ApplicationID) AS TotalApplications
FROM Jobs j
JOIN Applications a ON j.JobID = a.JobID
GROUP BY j.Title
ORDER BY TotalApplications DESC
LIMIT 5;

#9. Time Taken from Application to Hire

SELECT a.ApplicationID,
       DATEDIFF(h.HiredDate,a.AppliedDate) AS DaysToHire
FROM Applications a
JOIN Hires h ON a.ApplicationID = h.ApplicationID
ORDER BY DaysToHire DESC;

#10. Monthly Hiring Trends
SELECT MONTH(HiredDate) AS Month,
       COUNT(*) AS TotalHires
FROM Hires
GROUP BY MONTH(HiredDate)
ORDER BY MONTH;
























































































































































































    
    