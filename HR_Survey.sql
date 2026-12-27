USE HRSurvey;
GO
CREATE OR ALTER VIEW dbo.vw_Survey AS
WITH clean AS (
    SELECT DISTINCT
        CAST([Response_ID] AS int) AS ResponseID,
        Status,
        Department,
        CASE WHEN Director = '1' THEN 'Director'
             WHEN Manager = '1' THEN 'Manager'
             WHEN Supervisor = '1' THEN 'Supervisor'
             WHEN Staff = '1' THEN 'Staff'
             ELSE 'Not specified' END AS Role,
        CAST(LEFT(Question, CHARINDEX('.', Question) - 1) AS int) AS QuestionNo,
        LTRIM(RTRIM(REPLACE(Question, '&', 'and'))) AS Question,
        TRY_CAST(NULLIF(Response, '') AS int) AS Score,
        NULLIF([Response_Text], '') AS ResponseText
    FROM dbo.SurveyRaw
)
SELECT *,
    CASE QuestionNo
        WHEN 1 THEN 'Q01 Know expectations'
        WHEN 2 THEN 'Q02 Do what I do best'
        WHEN 3 THEN 'Q03 Recognition'
        WHEN 4 THEN 'Q04 Someone cares'
        WHEN 5 THEN 'Q05 Mission matters'
        WHEN 6 THEN 'Q06 Best friend at work'
        WHEN 7 THEN 'Q07 Learn and grow'
        WHEN 8 THEN 'Q08 Accountability'
        WHEN 9 THEN 'Q09 Inclusion'
        WHEN 10 THEN 'Q10 Job satisfaction'
    END AS QuestionShort
FROM clean;
GO
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT Question) AS questions,
       SUM(CASE WHEN Score BETWEEN 1 AND 4 THEN 1 ELSE 0 END) AS valid_answers,
       SUM(CASE WHEN Score = 0 THEN 1 ELSE 0 END) AS not_applicable,
       SUM(CASE WHEN Score IS NULL THEN 1 ELSE 0 END) AS blank
FROM dbo.vw_Survey;

-- Step 4a (Question 1): most agreed and disagreed
SELECT QuestionShort,
       COUNT(*) AS answers,
       CAST(100.0 * SUM(CASE WHEN Score >= 3 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(5,1)) AS agree_pct,
       CAST(100.0 * SUM(CASE WHEN Score <= 2 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(5,1)) AS disagree_pct
FROM dbo.vw_Survey
WHERE Score BETWEEN 1 AND 4
GROUP BY QuestionShort
ORDER BY agree_pct DESC;

-- Step 4b (Question 2): results by department
SELECT Department,
       COUNT(*) AS answers,
       CAST(100.0 * SUM(CASE WHEN Score >= 3 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(5,1)) AS agree_pct
FROM dbo.vw_Survey
WHERE Score BETWEEN 1 AND 4
GROUP BY Department
ORDER BY agree_pct;

-- Step 4c (Question 2): results by role
SELECT Role,
       COUNT(*) AS answers,
       CAST(100.0 * SUM(CASE WHEN Score >= 3 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(5,1)) AS agree_pct
FROM dbo.vw_Survey
WHERE Score BETWEEN 1 AND 4
GROUP BY Role
ORDER BY agree_pct DESC;