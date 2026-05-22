-- Delete Data
create table layoffs_staging
like layoffs;



insert layoffs_staging
select * from layoffs;
select * from layoffs_staging;

with duplicate_cte as 
(select *, ROW_NUMBER() OVER ( 
Partition by company,location,industry,total_laid_off,percentage_laid_off,'date',stage,country,funds_raised_millions)
as row_num from layoffs_staging)
select * from duplicate_cte
where row_num>1;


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
  `row_num`  INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from layoffs_staging2;

insert into layoffs_staging2
select *, ROW_NUMBER() OVER ( 
Partition by company,location,industry,total_laid_off,percentage_laid_off,'date',stage,country,funds_raised_millions)
as row_num from layoffs_staging;
select * from layoffs_staging2;


-- Standardizing DATA
select company, trim(company)
from layoffs_staging2;


update layoffs_staging2
set company=trim(company);

select distinct industry
 from layoffs_staging2 order by 1;
 
 select * from layoffs_staging2
 where industry like 'crypto%';
 
update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';

select distinct country
 from layoffs_staging2 order by 1;
 
 select * from layoffs_staging2
 where country like 'United States%';
 
update layoffs_staging2
set country = trim(trailing '.' from country)
where country like 'United States%%';

select `date`
from layoffs_staging2;

update layoffs_staging2
set `dlayoffs_staging2ate` = str_to_date(`date`,'%m/%d/%Y');

select * from layoffs_staging2;
Alter table layoffs_staging2
modify column `date` DATE;

select * from layoffs_staging2
where total_laid_off is null AND 
percentage_laid_off is null;

update layoffs_staging2
set industry = null
where industry = '';

select distinct industry 
from layoffs_staging2;

select *
FROM layoffs_staging2
WHERE INDUSTRY IS null
or industry = ' ';

select * from layoffs_staging2
where company = 'Airbnb';

select t1.industry,t2.industry
From layoffs_staging2 t1
JOIN layoffs_staging2 t2
on t1.company=t2.company
where (t1.industry IS Null or t1.industry= '')
AND t2.industry IS not Null;

Update layoffs_staging2 t1 
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
where t1.industry is null 
AND t2.industry is not null;

select * from layoffs_staging2
where company = 'Airbnb';

select *
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete 
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select *
from layoffs_staging2;

Alter Table layoffs_staging2
Drop column row_num;


-- Exploratory Data Analysis

Select MAX(total_laid_off), MAX(percentage_laid_off)
from layoffs_staging2;
Select *
from layoffs_staging2
where percentage_laid_off=1;

Select *
from layoffs_staging2
where percentage_laid_off=1
order by funds_raised_millions DESC;

select company,Sum(total_laid_off)
from layoffs_staging2 group by company
order by 2 desc;

select MIN(`date`),MAX(`date`)
from layoffs_staging2
group by industry order by 2 desc;

select industry,SUM(total_laid_off)
from layoffs_staging2
group by industry order by 2 desc;

select year(`date`),SUM(total_laid_off)
from layoffs_staging2
group by YEAR(`date`)
ORDER BY 1 DESC;

select year(`date`), sum(total_laid_off)
from layoffs_staging2
group by year(`date`)
order by 1 desc;

select company, AVG(percentage_laid_off)
from layoffs_staging2 group by company order by 2 desc;

select SUBSTRING(`date`,6,2) AS `MONTH`, SUM(total_laid_off)
from layoffs_staging2
where substring(`date`,1,7) IS NOT NULL
group by `Month` order by 1 ASC;

with Rolling_Total AS 
(
select substring(`date`,1,7) AS `MONTH`, SUM(total_laid_off)
from layoffs_staging2
where SUBSTRING(`date`,1,7) IS NOT NULL
group by `MONTH` order by 1 asc)

select `Month`, total_off, sum(total_off)
over(order by `Month`) AS rolling_total FROM Rolling_Total;

select company, sum(total_laid_off)
from layoffs_staging2 group by company order by 2 desc;

SELECT company, YEAR(`date`), SUM(total_laid_off)
from layoffs_staging2
group by company, YEAR(`date`)
order by company asc;

with Company_Year (company,years,total_laid_off)as
(
select company, Year(`date`),sum(total_paid_off)
from layoffs_staging2
group by company, year(`date`)
), Company_Year_Rank AS
(select *,DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off desc)
as Ranking
from Company_Year
where years IS NOT NULL )
Select * from Company_year_Rank
where Ranking <=5;



