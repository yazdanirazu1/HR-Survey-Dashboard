# HR Employee Survey Dashboard

An end-to-end HR analytics project using **Excel, SQL Server and Power BI Desktop**. It shows where employees agree or disagree, how results differ by department and role, and what an employer could do next.

## Data source

- **Source:** [Maven Analytics Data Playground](https://mavenanalytics.io/data-playground/employee-survey-responses)
- **Dataset name:** Employee Survey Responses
- **Content:** Responses to an employee engagement survey of government employees in Pierce County, Washington (USA)
- **Size:** 14,725 rows and 10 columns; each row is one answer to one question

## Business questions

1. Which survey questions did respondents agree or disagree with most?
2. Are there patterns or trends by department or role?
3. As an employer, what steps could improve employee satisfaction?

## Dashboard

### Page 1: Overview

![Overview page](H1.png)

### Page 2: Department and Role

![Department and Role page](H2.png)

### Page 3: Actions

![Actions page](H3.png)

## Key findings

| Measure | Result |
|---|---|
| Valid responses | 14,181 |
| Agree % | 77.3% |
| Disagree % | 22.7% |
| Average score (1 to 4) | 3.07 |

**Question 1: Agreement and disagreement**

- Highest agreement: knowing what is expected (92.6%), someone cares (86.4%) and inclusion (83.3%).
- Highest disagreement: best friend at work (47.6%) and recent recognition (34.8%).

**Question 2: Department and role**

- The Sheriff's Department agrees far less (51.5%) than all other departments together (80.9%).
- Its lowest results are recognition (27.3%), job satisfaction (36.3%) and learning and growth (39.3%).
- By role: Director 86.6%, Manager 83.1%, Supervisor 82.9%, Not specified 76.1%, Staff 73.9%.

**Question 3: Recommended actions**

| Priority | Finding | Action | Measure of success |
|---|---|---|---|
| 1 | Sheriff's Department is far below the rest | Listening sessions and a written plan | Sheriff's Agree % |
| 2 | Recognition is low (65.2%) | Regular praise and peer recognition | Q03 Agree % |
| 3 | Accountability (75.0%) | Clear goals and regular one-to-ones | Q08 Agree % |
| 4 | Growth is weak for Sheriff's Department employees | Training, mentoring, development plans | Q07 Agree % |
| 5 | Staff score below leaders | Involve staff in decisions | Staff vs Manager gap |

## Workflow

1. **Excel:** checked the data and saved it as CSV UTF-8.
2. **SQL Server:** imported the CSV into the `HRSurvey` database as `dbo.SurveyRaw`.
3. **Cleaning in SQL:** created the view `dbo.vw_Survey`:
   - removed 15 exact duplicate rows
   - combined two spellings of Question 7 ("and" / "&")
   - removed extra spaces from question text
   - turned four role columns into one `Role` column
   - stored blank scores as NULL
   - added short question labels
4. **SQL analysis:** summarised results by question, department and role.
5. **Power BI:** imported the view and built the DAX measures and three report pages.

## DAX measures

**Valid Responses**

```DAX
Valid Responses = CALCULATE(COUNTROWS(vw_Survey), vw_Survey[Score] IN {1, 2, 3, 4})
```

**Agree %**

```DAX
Agree % = DIVIDE(CALCULATE(COUNTROWS(vw_Survey), vw_Survey[Score] IN {3, 4}), [Valid Responses])
```

**Disagree %**

```DAX
Disagree % = DIVIDE(CALCULATE(COUNTROWS(vw_Survey), vw_Survey[Score] IN {1, 2}), [Valid Responses])
```

**Avg Score**

```DAX
Avg Score = CALCULATE(AVERAGE(vw_Survey[Score]), vw_Survey[Score] IN {1, 2, 3, 4})
```

**Company Agree %**

```DAX
Company Agree % = CALCULATE([Agree %], REMOVEFILTERS(vw_Survey[Department]))
```

**Gap vs Company**

```DAX
Gap vs Company = [Agree %] - [Company Agree %]
```

## Report features

- Left sidebar with a vertical page navigator
- Department and Role slicers on the Overview page
- Colour-formatted matrices (red for low, green for high agreement)
- A one-sentence answer and a note on every page

## Limitations

- Agree % counts scores 3 and 4 out of scores 1 to 4. Not Applicable and blank answers are excluded.
- About 72% of answers have no role recorded.
- Some departments have very few answers, so read their results with care.
- Results count answers, not employees.
- The survey shows where people are unhappy, not why.

## Files

| File | Description |
|---|---|
| `HR_Employee_Survey.pbix` | Power BI report |
| `HR_Survey.sql` | Cleaning view and analysis queries |
| `H1.png`, `H2.png`, `H3.png` | Dashboard screenshots |

## How to run

1. Download the dataset from the data source above and save the data sheet as CSV UTF-8.
2. In SQL Server, create a database named `HRSurvey`.
3. Import the CSV as `SurveyRaw`, with every column as `nvarchar(MAX)` and nulls allowed.
4. Run `HR_Survey.sql`.
5. Open the `.pbix` file, set your SQL Server name in the data source settings, and click **Refresh**.

## Author

**Mohammad Asrafuzzaman Yazdani Razu**
