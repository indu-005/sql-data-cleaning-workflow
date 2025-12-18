-- data cleaning
use world_layoffs;
select * from layoffs;
-- 1. removing duplicates
-- 2. standardize the data
-- 3. remove maximize of null's or blank spaces
-- 4. remove any columns if necessary  
                                      
-- 1. removing duplicates
create table layoff_stagging like layoffs;
select * from layoff_stagging;
insert layoff_stagging select * from layoffs;
select *,
row_number() over(partition by company,industry,total_laid_off,percentage_laid_off,`date`)as 
row_num
from layoff_stagging;

select *
from (select *,row_number() over(partition by company,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)as 
row_num
from layoff_stagging
)as subquery
where row_num > 1;

alter table layoff_stagging add column id 
int auto_increment primary key;

select * from layoff_stagging;

set sql_safe_updates = 0;

delete from layoff_stagging
where id  in(select id from (
select id,row_number() over(partition by 
company,location,industry,total_laid_off,
percentage_laid_off,`date`,stage,
country,funds_raised_millions
 order by id
 )as row_num from layoff_stagging
 )as subquery where row_num > 1
 );
 select *
from (select *,row_number() over(partition by company,location,
industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)as 
row_num
from layoff_stagging
)as subquery
where row_num > 1;

-- 2. standardize the data
select distinct(company)
from layoff_stagging order by company asc;
-- or --
select company,trim(company)
from layoff_stagging order by company asc;

-- white space removal --
update layoff_stagging
set company=trim(company);

select distinct(company)
from layoff_stagging order by company asc;

select distinct(industry)
from layoff_stagging order by industry asc;

select * from layoff_stagging
where industry like 'crypto%';

update layoff_stagging
set industry='crypto'
where industry like 'crypto%';

select distinct location 
from layoff_stagging order by location asc;

select distinct country
from layoff_stagging order by country asc;

select distinct country 
from layoff_stagging
where country like 'united states%';

select distinct country,trim(trailing '.' from country)
from layoff_stagging order by country asc;

update layoff_stagging
set country=trim(trailing '.' from country)
where country like 'united states%';

select distinct country,trim(trailing '.' from country)
from layoff_stagging order by country asc;

select `date`,str_to_date(`date`,'%m/%d/%y')
from layoff_stagging;

update layoff_stagging set `date` =
str_to_date(`date`,'%m/%d/%Y');

alter table layoff_stagging 
modify column `date` date;

select * from layoff_stagging
where total_laid_off is null and
percentage_laid_off is null;

select * from layoff_stagging
where industry is null or industry='';

select * from layoff_stagging
where company='airbnb';

select t1.industry,t2.industry
from layoff_stagging t1
join layoff_stagging t2
on t1.company=t2.company
where (t1.industry is null or t1.industry='')
and t2.industry is not null;