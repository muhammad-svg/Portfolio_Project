Select * 
From PortfolioProject..CovidDeaths
Order by 3,4

Select * 
From PortfolioProject..covid19vacc
ORDER BY 3,4

--Using Create View to get the Cumulative PopluationEstimated
--Reusable(to calculate the estimated population of each country)

CREATE VIEW PopulationClean AS
Select Country, date, total_cases_per_million, 
total_cases, new_cases, new_deaths, total_deaths,
Try_Convert(float,total_cases) totalCases,
Try_Convert(float,total_cases)*1000000/ 
NULLIF(Try_Convert(float,total_cases_per_million)*10,0) 
PopuplationEstimated
From PortfolioProject..CovidDeaths

Select *
From PopulationClean



-- Select the data that I'm going to  be using

Select Country, date, total_cases, new_cases, total_deaths
From PortfolioProject..CovidDeaths
Where country like '%states%'
Order by 1,2


-- Looking at total cases vs total deaths
-- Shows likelihood of dying if you contract covid in your
--country

Select Country, date, total_cases, new_cases, total_deaths,
total_cases_per_million,
Try_Convert(float,total_cases) total_cases,
Try_Convert(float,total_deaths) total_deaths,
Try_convert(float, total_deaths) / 
NULLIF(try_convert(float,total_cases), 0)*100 As DeathPercentage
From PortfolioProject..CovidDeaths
Where Country like '%states%'
Order by 1,2

--Cumulative Population derived from total_cases_per_million
--Using PopCTE
WITH PopCTE AS(
Select Country, date, total_cases_per_million, 
total_cases, new_cases,
Try_Convert(float,total_cases) totalCases,
Try_Convert(float,total_cases)*1000000/ 
NULLIF(Try_Convert(float,total_cases_per_million)/10,0) 
PopuplationEstimated
From PortfolioProject..CovidDeaths
)

--Looking at Total Cases vs Population
-- Shows what percentage of population got covid
--(From PopCTE)

Select Country, date, total_cases, PopuplationEstimated,
Try_convert(float,total_cases ) / PopuplationEstimated *100
PercentPopInfected
From PopCTE
Where country like '%states%'


-- Looking at countries with highest infection rate compared
--to the cumulative population(From PopulationClean)

Select Country, PopuplationEstimated As PopuplationEstimated, 
MAX(total_cases) HighestInfectionCount,
Try_Convert(float,total_cases) totalCases,
 MAX(PopuplationEstimated /
NULLIF(try_convert(float,total_cases), 0))As 
PopulationPercentageInfected
From PopulationClean
Group by Country, total_cases, PopuplationEstimated
Order by PopulationPercentageInfected Desc

-- Shwoing Countries with highest death count per population
-- Using population from PopulationClean

Select Country, MAX(cast(total_deaths as int) ) TotalDeathCount
From PopulationClean
--Where country = 'Ghana'
Group by Country
Order by TotalDeathCount Desc


-- Global numbers

Select date, Sum(try_convert(float, new_cases)) TotalCases,
Sum(try_convert(float, new_deaths)) TotalDeaths,
Sum(try_convert(float, new_deaths)) /
NULLIF(Sum(try_convert(float, new_cases)),0)*100
GlobalDeathPercentage
From PopulationClean
--Where Country like '%states%'
Group by date
Order by 1,2



-- Created a view to save Entity and day as country and date
-- to match country and date from populationClean

Create View CovidVaccination As
Select Entity country, Day date, 
People_vaccinated_cumulative_per_hundred PeopleVaccinated
From PortfolioProject..covid19Vacc

Select *
From CovidVaccination 


-- Looking at total population vs vaccinations

Select pop.country, pop.date, Pop.PopuplationEstimated, 
PeopleVaccinated As PeopleVaccinatedPercentage, 
Sum(PeopleVaccinated) Over(Partition by pop.
country order by pop.country, pop.date) as 
rollingPeopleVaccinated
From PopulationClean Pop
Join CovidVaccination Vac
	On pop.country = Vac.country
	and try_convert(date,pop.date) = Vac.date
	order by 2,3

-- Using CTE

With PopVac (country, date, PopuplationEstimated, 
rollingPeopleVaccinated, PeopleVaccinated)
As
(Select pop.country, pop.date, Pop.PopuplationEstimated, 
PeopleVaccinated As PeopleVaccinatedPercentage, 
Sum(PeopleVaccinated) Over(Partition by pop.
country order by pop.country, pop.date) as 
rollingPeopleVaccinated --(rollingPeopleVaccinated/
--PopuplationEstimated)*100
From PopulationClean Pop
Join CovidVaccination Vac
	On pop.country = Vac.country
	and try_convert(date,pop.date) = Vac.date
	--order by 2,3
)

Select *, (rollingPeopleVaccinated/PopuplationEstimated)*100
From PopVac


-- temp_table
Drop Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Country nvarchar(255),
date datetime,
PopuplationEstimated numeric,
PeopleVaccinated numeric,
rollingPeopleVaccinated numeric
)

insert into #PercentPopulationVaccinated
Select pop.country, pop.date, Pop.PopuplationEstimated, 
PeopleVaccinated As PeopleVaccinatedPercentage, 
Sum(PeopleVaccinated) Over(Partition by pop.
country order by pop.country, pop.date) as 
rollingPeopleVaccinated --(rollingPeopleVaccinated/
--PopuplationEstimated)*100
From PopulationClean Pop
Join CovidVaccination Vac
	On pop.country = Vac.country
	and try_convert(date,pop.date) = Vac.date
	--order by 2,3

Select *, (rollingPeopleVaccinated/PopuplationEstimated)*100
From #PercentPopulationVaccinated


Create view PercentPopulationVaccinated_vw as
Select pop.country, pop.date, Pop.PopuplationEstimated, 
PeopleVaccinated As PeopleVaccinatedPercentage, 
Sum(PeopleVaccinated) Over(Partition by pop.
country order by pop.country, pop.date) as 
rollingPeopleVaccinated --(rollingPeopleVaccinated/
--PopuplationEstimated)*100
From PopulationClean Pop
Join CovidVaccination Vac
	On pop.country = Vac.country
	and try_convert(date,pop.date) = Vac.date
	--order by 2,3

Select *
From PercentPopulationVaccinated_vw















--Select Data_Type
--From INFORMATION_SCHEMA.COLUMNS
--Where TABLE_NAME = 'PopulationClean' And COLUMN_NAME = 'date'

--Select Data_Type
--From INFORMATION_SCHEMA.COLUMNS
--Where TABLE_NAME = 'CovidVaccination' And COLUMN_NAME = 'date'

