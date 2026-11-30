-- SQL PROJECT - DATA CLEANING

-- all the stage of this data cleaning projects is:
-- 1. Import the dataset and create a staging table to work on
-- 2. Identify and remove the duplicates
-- 3. Standardize data
-- 4. Handle NULL and blank values
-- 5. Remove unnecessary rows and column



-- 1. Import the dataset (layoffs.cvs)
SELECT * FROM layoffs;

-- create a staging table to work on and clean the data, while keeping the raw data in the original layoffs table
CREATE TABLE layoffs_staging
LIKE layoffs;

-- copy the data into new table: layoffs_staging
INSERT layoffs_staging
SELECT * FROM layoffs;

SELECT * FROM layoffs_staging;



-- 2. Remove duplicates

-- identify duplicate rows
WITH duplicate_cte AS (
	SELECT *,
	ROW_NUMBER() OVER(PARTITION BY company, location, industry, 
		total_laid_off, percentage_laid_off, `date`, stage, country,
		funds_raised_millions) AS row_num
	FROM layoffs_staging
)
SELECT * FROM duplicate_cte
WHERE row_num > 1;
-- identified: 5 duplicate rows, with row_num = 2

-- create a new staging table with an additional row_num column
--  to identify and remove duplicate rows
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT		-- this is the new column
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, 
	total_laid_off, percentage_laid_off, `date`, stage, 
    country, funds_raised_millions) AS row_num
FROM layoffs_staging;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;



-- 3. Standardizing data

-- identify and remove unnecessary spaces
SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

-- identify different variations of the Crypto industry, such as 'CrypoCurrency' and 'Crypo Currency'
-- standardize them to 'Crypto'
SELECT * FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- check the location column
SELECT DISTINCT location
FROM layoffs_staging2
ORDER BY 1;

-- check the country column
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

-- found variations of country 'United States' and 'United States.', standardize them to 'United States'
SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
WHERE country LIKE 'United States%';

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


-- change the data type of the date column from TEXT to DATE
SELECT `date`,
STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;


-- 4. Null and blank data

-- found null and blank data in industry column
SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

-- convert blank values to NULL to make data processing easier
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- check whether companies with the same company name and location have non-NULL values
SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
    AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
    AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

-- after checking, one row still contains NULL values
-- keep this row for now because the percentage_laid_off value is still available
SELECT * FROM layoffs_staging2
WHERE industry IS NULL;

SELECT * FROM layoffs_staging2
WHERE company LIKE 'Bally%';



-- 5. remove unnecessary columns and rows

-- found records where both total laid off and percentage laif off are NULL
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- since this analysis focuses on layoff figures, these values are essential
--  if both values are NULL, the records cannot be used for analysis and
--  are therefore considered irrelevant
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;


-- finally, remove the row_num column since it's no longer needed
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;


SELECT * FROM layoffs_staging2;