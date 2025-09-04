use CovidAnalysis;

select * from CovidDeaths;

select * from CovidVaccinations;

/*
Covid 19 Data Exploration 

Skills used: Joins, CTE's, Temp Tables, Windows Functions, Aggregate Functions, Creating Views, Converting Data Types

*/
select * 
from CovidDeaths
where continent is not null
order by 3,4;

-- select data that we are going to starting with
select location, date, total_cases, new_cases, total_deaths, population
from CovidDeaths
order by 1,2;

-- Total Cases vs Total Deaths
-- likelihood of dying if we contract covid in India
select location, date, total_cases, total_deaths, 
(total_deaths/total_cases)*100 as DeathPercentage
from CovidDeaths
where location = 'India'
order by 1,2;

-- Total Cases vs Population
-- What percentage of population infected with Covid

select location, date, total_cases, population, 
(total_deaths/population)*100 as PercentPopolationInfected
from CovidDeaths
where location = 'India'
order by 1,2;

-- Countries with Highest Infection Rate compared to Population

select location, population,
Max(total_cases) as HighestInfectionCount,
Max((total_cases/population)*100) as PercentPopulationInfected
From CovidDeaths
group by location, population
order by PercentPopulationInfected desc;

-- Countries with Highest Death Count per Population

Select Location, Max(cast(Total_deaths as int)) as TotalDeathCount
From CovidDeaths
where continent is not null
Group By Location
order by TotalDeathCount desc;

-- BREAKING THINGS DOWN BY CONTINENT

-- Showing continents with the highest death count per population

Select continent, Max(cast(total_deaths as int)) as TotalDeathCount
from CovidDeaths
where continent is not null
group by continent
order by TotalDeathCount desc

-- GLOBAL NUMBERS

select sum(new_cases) as total_cases,
sum(cast(new_deaths as int)) as total_deaths,
(sum(cast(new_deaths as int))/sum(new_cases)) * 100 as DeathPercentage
from CovidDeaths
where continent is not null;

-- Total Population vs Vaccinations
-- Shows Percentage of Population that has received atleast one Covid vaccine

select d.continent, d.location, d.date, d.population, v.new_vaccinations,
sum(convert(int, v.new_vaccinations)) over (partition by d.location order by d.location, d.date) as RollingPeopleVaccinated
from CovidDeaths d
join CovidVaccinations v
on d.location = v.location
and d.date = v.date
where d.continent is not null
order by 2,3;

-- Using CTE to perform Calculation on Partition by in previous query

with popvsvacc (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
select d.continent, d.location, d.date, d.population, v.new_vaccinations,
sum(convert(int, v.new_vaccinations)) over (partition by d.location order by d.location, d.date) as RollingPeopleVaccinated
from CovidDeaths d
join CovidVaccinations v
on d.location = v.location
and d.date = v.date
where d.continent is not null
)
select *, (RollingPeopleVaccinated/population)*100 as RollingPeopleVaccinatedPercent
from popvsvacc;

-- Using Temp Table to perform Calculation on Partition By in previous query

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select d.continent, d.location, d.date, d.population, v.new_vaccinations
, SUM(CONVERT(int,v.new_vaccinations)) OVER (Partition by d.Location Order by d.location, d.Date) as RollingPeopleVaccinated
From CovidDeaths d
Join CovidVaccinations v
On d.location = v.location
and d.date = v.date

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated;

-- Creating View to store data for later visualizations

Create View PercentPopulationVaccinated as
Select d.continent, d.location, d.date, d.population, v.new_vaccinations
, SUM(CONVERT(int,v.new_vaccinations)) OVER (Partition by d.Location Order by d.location, d.Date) as RollingPeopleVaccinated
From CovidDeaths d
Join CovidVaccinations v
	On d.location = v.location
	and d.date = v.date
where d.continent is not null 
