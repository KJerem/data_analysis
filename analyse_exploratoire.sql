-- SELECT *
-- FROM PortfolioProject..CovidDeaths$;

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
	MAX(total_deaths) AS highest_death_count
FROM PortfolioProject..CovidDeaths$
--WHERE location like '%france%'
GROUP BY location
ORDER BY highest_death_count DESC;