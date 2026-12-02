-- SQL PROJECT - EXPLORATORY DATA ANALYSIS (EDA)


-- in this project, i just want to explore the data and identify trends, patterns, or other interesting
--  insights, such as outliers.

SELECT * FROM layoffs_staging2;


-- identify the highest total_laid_off and percentage_laid_off values
SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL;


-- identify companies that laid off 100% of their employees
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1;

-- take a closer look at the company stage
SELECT stage,
COUNT(stage) AS total_company
FROM layoffs_staging2
WHERE percentage_laid_off = 1 
GROUP BY stage
ORDER BY 2 DESC;
-- based on the results, most companies that laid off 100% of their employees
--  appear to be startups, particularly those in the Seed, Series B, 
--  Series A, and Acquired stages.


-- explore total number of employees laid off by each company and industry, and maybe country
SELECT company,
SUM(total_laid_off) AS total_by_company
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

SELECT industry,
SUM(total_laid_off) AS total_by_industry
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

SELECT country,
SUM(total_laid_off) AS total_by_country
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;


-- now, let's explore the data by `date`
SELECT `date`, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY `date`
ORDER BY 1 DESC;

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;

SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

SELECT SUBSTRING(`date`,1,7) AS `month`,  SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `month`
ORDER BY 1 ASC;
-- we can use this monthly layoff totals as a reference for calculating the rolling total


-- rolling total of layoffs per Month
WITH rolling_total AS (
	SELECT SUBSTRING(`date`,1,7) AS `month`,  SUM(total_laid_off) AS total_by_month
	FROM layoffs_staging2
	WHERE SUBSTRING(`date`,1,7) IS NOT NULL
	GROUP BY `month`
	ORDER BY 1 ASC
)
SELECT `month`, total_by_month, 
SUM(total_by_month) OVER(ORDER BY `month` ASC) AS rolling_total
FROM rolling_total;
-- the rolling total allows us to track the increase in layoffs months by months

-- after noticing some months with high number of layoffs, i became curious about the
--  the companies behind those numbers
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

WITH company_year (company, years, total_laid_off) AS 
(
	SELECT company, YEAR(`date`), SUM(total_laid_off)
	FROM layoffs_staging2
	GROUP BY company, YEAR(`date`)
), 
company_year_rank AS 
(
	SELECT *,
	DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
	FROM company_year
	WHERE years IS NOT NULL
)
SELECT *
FROM company_year_rank
WHERE ranking <= 5;
-- so i created a CTE to calculate the total number of layoffs for each company per year
-- then ranked companies based on their total layoffs for each year using DENSE_RANK()
-- and last, i filtered the result to show the top 5 companies with the highest layoffs each year.