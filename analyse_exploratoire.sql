SELECT *
FROM PortfolioProject..CovidDeaths$
WHERE continent IS NOT NULL
ORDER BY 3,4;

-- SELECT
-- 	*
-- FROM PortfolioProject..CovidVaccinations$
-- ORDER BY 3,4;

-- Select Data that we are going to be using
SELECT 
	location,
	date,
	total_cases,
	new_cases,
	total_deaths,
	population
FROM PortfolioProject..CovidDeaths$
WHERE continent IS NOT NULL
ORDER BY 1,2;

-- Looking at Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in your country
SELECT 
	location,
	date,
	total_cases,
	total_deaths,
	(total_deaths/total_cases) * 100 AS deaths_percentage
FROM PortfolioProject..CovidDeaths$
WHERE location like '%france%'
ORDER BY 1,2;

-- looking at Total Cases vs Population
-- Shows what percentage of population got Covid
SELECT 
	location,
	date,
	population,
	total_cases,
	(total_cases/population) * 100 AS percentage_population_infected
FROM PortfolioProject..CovidDeaths$
WHERE continent IS NOT NULL
--WHERE location like '%france%'
ORDER BY 1,2;

-- Looking at Countries with Highest Infection Rate compared to Population
SELECT 
	location,
	population,
	MAX(total_cases) AS highest_infection_count,
	MAX((total_cases/population)) * 100 AS percentage_population_infected
FROM PortfolioProject..CovidDeaths$
--WHERE location like '%france%'
GROUP BY location,population
ORDER BY percentage_population_infected DESC;

-- Showing Countries with Highest Death Count per Population
SELECT 
	location,
	MAX(CAST(total_deaths AS INTEGER)) AS highest_death_count
FROM PortfolioProject..CovidDeaths$
--WHERE location like '%france%'
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY highest_death_count DESC;


-- LET'S BREAK THINGS DOWN BY CONTINENT

-- Showing Continents with the Highest Death Count per population
SELECT 
	continent,
	MAX(CAST(total_deaths AS INTEGER)) AS highest_death_count
FROM PortfolioProject..CovidDeaths$
--WHERE location like '%france%'
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY highest_death_count DESC;


-- GLOBAL NUMBERS

SELECT *,
       (total_new_deaths / total_new_cases) * 100 AS death_percentage
FROM
(
    SELECT 
        date,
        SUM(new_cases) AS total_new_cases,
        SUM(CAST(new_deaths AS FLOAT)) AS total_new_deaths
    FROM PortfolioProject..CovidDeaths$
    WHERE continent IS NOT NULL
    GROUP BY date
) AS t
ORDER BY date;

SELECT 
    date,
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS INT)) AS total_deaths,
    SUM(CAST(new_deaths AS FLOAT)) / SUM(new_cases) * 100 AS death_percentage
FROM PortfolioProject..CovidDeaths$
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY 1,2;

SELECT 
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS INT)) AS total_deaths,
    SUM(CAST(new_deaths AS FLOAT)) / SUM(new_cases) * 100 AS death_percentage
FROM PortfolioProject..CovidDeaths$
WHERE continent IS NOT NULL;


-- Looking at Total Population vs Vaccinations
SELECT 
	dea.continent, 
	dea.location, 
	dea.date, 
	dea.population, 
	vac.new_vaccinations, 
	SUM(CONVERT(INT, vac.new_vaccinations)) 
		OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS rolling_people_vaccinated
FROM PortfolioProject..CovidDeaths$ dea
JOIN PortfolioProject..CovidVaccinations$ vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2,3;

-- USE CTE
WITH Popu_vs_Vacci (
	continent, 
	location,
	date,
	population,
	new_vaccinations,
	rolling_people_vaccinated
)
AS (
	SELECT 
		dea.continent, 
		dea.location, 
		dea.date, 
		dea.population, 
		vac.new_vaccinations, 
		SUM(CONVERT(INT, vac.new_vaccinations)) 
			OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS rolling_people_vaccinated
	FROM PortfolioProject..CovidDeaths$ dea
	JOIN PortfolioProject..CovidVaccinations$ vac
	ON dea.location = vac.location
	AND dea.date = vac.date
	WHERE dea.continent IS NOT NULL
	ORDER BY 2,3
)

SELECT * 
FROM Popu_vs_Vacci;