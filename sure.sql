Select *
From portfolioproject..deathed
Where continent is not null
order by 3,4

Select *
From portfolioproject..vaccinations
order by 3,4

 --Select Data that we are going to be using

Select Location, date, total_cases, new_cases, total_deaths
From portfolioproject..deathed
Where continent is not null
order by 1,2

 --Looking at Total Cases vs Total Deaths 
 --shows likelihood of dying if yo contract covid in your country
Select Location, date, total_cases,total_deaths, (total_cases/population) * 100 as Death_percentage
From portfolioproject..deathed
Where continent is not null
--Where location like '%states%'
order by 1,2

-- looking at Total cases vs Population

SELECT location, population, MAX(total_cases) as Highest_infection_count, MAX(total_cases /population)* 100  as percentage_population_infections
From portfolioproject..deathed
--Where location like '%states%'
Group by location, population
order by percentage_population_infections DESC


-- LET'S BREAK THINGS DOWN BY CONTINENT
SELECT location, MAX(cast(total_deaths as int)) as Total_Death_Counts
From portfolioproject..deathed
--Where location like '%states%'
Where continent is null
Group by location
order by Total_Death_Counts DESC



-- Showing the countries with highest death count per population
SELECT location, MAX(cast(total_deaths as int)) as Total_Death_Counts
From portfolioproject..deathed
--Where location like '%states%'
Where continent is not null
Group by location
order by Total_Death_Counts DESC



-- GLOBAL NUMBERS

WITH Daily AS (
  SELECT
    SUM(new_cases) AS SumCases,
    SUM(CAST(new_deaths AS int)) AS SumDeaths
  FROM portfolioproject..deathed
  WHERE continent IS NOT NULL
  -- GROUP BY [date]
)
SELECT
  SumCases,
  SumDeaths,
  CASE WHEN SumCases = 0 THEN 0
       ELSE SumDeaths * 100.0 / SumCases END AS Death_Percentage
FROM Daily
ORDER BY 1, 2


-- USE CTE 
With PopvsVac (Continent, Location, date, population, new_vaccinations, People_vaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as bigint)) OVER (partition by dea.location Order by dea.location, dea.date) People_Vaccinated
From portfolioproject..deathed dea
join  portfolioproject..vaccinations vac
    on dea.location = vac.location
    and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
Select *, (People_vaccinated/population) * 100 AS percentage_polvac
From PopvsVac




-- Temp Table
DROP Table if exists #Percentage_populationVacc

Create Table #Percentage_populationVacc
(
Continent nvarchar(255),
location nvarchar(255),
date datetime,
Population numeric,
new_vaccination numeric,
People_vaccinated numeric
)

Insert into #Percentage_populationVacc
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as bigint)) OVER (partition by dea.location Order by dea.location, dea.date) People_Vaccinated
From portfolioproject..deathed dea
join  portfolioproject..vaccinations vac
    on dea.location = vac.location
    and dea.date = vac.date
-- where dea.continent is not null
--order by 2,3

-- Looking at total Population vs Vaccinations

Select *, (People_vaccinated/population) * 100 AS percentage_polvac
From #Percentage_populationVacc




-- Creating view to store data for later visualization


Select * 
FROM #Percentage_populationVacc