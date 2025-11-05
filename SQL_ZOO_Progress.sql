#############  SQL Basics  ###############
-- 1). Introducing the world table of countries
SELECT population FROM world WHERE name = 'Germany';

-- 2). Scandinavia
SELECT name, population FROM world WHERE name IN ('Sweden', 'Norway', 'Denmark');

-- 3). Just the right size
SELECT name, area FROM world WHERE area BETWEEN 200000 AND 250000;











############# SELECT names #############
-- 1). Pattern Matching Strings
SELECT name FROM world WHERE name LIKE 'Y%';

-- 2). Find the countries that end with y
SELECT name FROM world WHERE name LIKE '%y';

-- 3). Find the countries that contain the letter x
SELECT name FROM world WHERE name LIKE '%x%';

-- 4). Find the countries that end with land
SELECT name FROM world WHERE name LIKE '%land';

-- 5). Find the countries that start with C and end with ia
SELECT name FROM world WHERE name LIKE 'C%ia';

-- 6). Find the country that has oo in the name
SELECT name FROM world WHERE name LIKE '%oo%';

-- 7). Find the countries that have three or more a in the name
SELECT name FROM world WHERE name LIKE '%a%a%a%';

-- 8). Find the countries that have "t" as the second character.
SELECT name FROM world WHERE name LIKE '_t%' ORDER BY name;

-- 9). Find the countries that have two "o" characters separated by two others.
SELECT name FROM world WHERE name LIKE '%o__o%';

-- 10). Find the countries that have exactly four characters.
SELECT name FROM world WHERE name LIKE '____';

-- 11). Find the country where the name is the capital city.
SELECT name FROM world WHERE name LIKE capital;

-- 12). Find the country where the capital is the country plus "City".
SELECT name FROM world WHERE capital LIKE concat(name,' City');

-- 13). Find the capital and the name where the capital includes the name of the country.
SELECT capital, name FROM world WHERE capital LIKE concat('%',name,'%');

-- 14). Find the capital and the name where the capital is an extension of name of the country.
SELECT capital, name FROM world WHERE capital LIKE concat(name,'_%');

-- 15). Show the name and the extension where the capital is a proper (non-empty) extension of name of the country.
SELECT name, replace(capital,name,'') FROM world WHERE capital LIKE concat(name,'_%');













################  SELECT from WORLD Tutorial  #############
-- 1). Simple Select
SELECT name, continent, population 
FROM world;

-- 2). Large Countries
SELECT name 
FROM world 
WHERE population >= 200000000;

-- 3). Per capita GDP
select name, gdp/population 
from world 
where population>200000000;

-- 4). South America In millions
select name, population/1000000
from world 
where continent = 'South America';

-- 5). France, Germany, Italy
select name, population 
from world 
where name in ('France','Germany','Italy');

-- 6). United
select name 
from world 
where name like '%United%';

-- 7). Two ways to be big
select name, population, area 
from world 
where area > 3000000 or population > 250000000;

-- 8). One or the other (but not both)
SELECT name, population, area
FROM world
WHERE (area > 3000000 XOR population > 250000000);

-- 9). Rounding
select name, Round(population/1000000,2), Round(gdp/1000000000,2)
from world
where continent = 'South America';

-- 10). Trillion dollar economies
select name, Round(gdp/population,-3)
from world 
where gdp > 1000000000000;

-- 11). Name and capital have the same length
SELECT name, capital
FROM world
 WHERE LENGTH(name) = LENGTH(capital);

-- 12). Matching name and capital
SELECT name, capital
FROM world
WHERE LEFT(name, 1) = LEFT(capital, 1)
AND name != capital;

-- 13). All the vowels
SELECT name
FROM world
WHERE name LIKE '%a%' AND name LIKE '%e%' AND name LIKE '%i%' 
AND name LIKE '%o%' AND name LIKE '%u%' AND name NOT LIKE '% %';











################  SELECT from Nobel Tutorial  #############
-- 1). Winners from 1950
SELECT yr, subject, winner
FROM nobel
WHERE yr = 1950;

-- 2). 1962 Literature
SELECT winner
FROM nobel
WHERE yr = 1962 AND subject = 'literature';

-- 3). Albert Einstein
SELECT yr, subject
FROM nobel
WHERE winner = 'Albert Einstein';

-- 4). Recent Peace Prizes
SELECT winner 
FROM nobel
WHERE subject= 'peace' and yr>=2000;

-- 5). Literature in the 1980's
select * 
from nobel 
where subject = 'literature' and yr between 1980 and 1989;

-- 6). Only Presidents
SELECT *
FROM nobel
WHERE winner IN ('Theodore Roosevelt','Thomas Woodrow Wilson','Jimmy Carter','Barack Obama');

-- 7). John
select winner from nobel where winner like 'John%';

-- 8). Chemistry and Physics from different years
select *
from nobel
where (subject = 'physics' and yr = 1980) or (subject = 'chemistry' and yr = 1984);

-- 9). Exclude Chemists and Medics
select *
from nobel
where yr = 1980 and subject not in ('chemistry','medicine');

-- 10). Early Medicine, Late Literature
select *
from nobel
where (subject = 'Medicine' and yr < 1910) or (subject = 'Literature' and yr >= 2004);

-- 11). Umlaut
select *
from nobel
where winner = 'PETER GRÜNBERG';

-- 12). Apostrophe
select *
from nobel
where winner = "EUGENE O'NEILL";

-- 13). Knights of the realm
select winner, yr, subject
from nobel
where winner like 'Sir%'
order by yr desc, winner;

-- 14). Chemistry and Physics last
SELECT winner, subject
FROM nobel
WHERE yr=1984
ORDER BY CASE WHEN subject IN ('physics','chemistry') THEN 1 ELSE 0 END, subject, winner;











################  SELECT within SELECT Tutorial  #############
-- 1). List each country name where the population is larger than that of 'Russia'.
SELECT name
FROM world
WHERE population > (
   SELECT population
   FROM world
   WHERE name='Russia'
);

-- 2). Richer than UK
SELECT name
FROM world
WHERE continent = 'Europe' and GDP/population > (
   SELECT GDP/population FROM world
   WHERE name='United Kingdom'
);

-- 3). Neighbours of Argentina and Australia
SELECT name, continent
FROM world
WHERE continent = any(
   SELECT continent 
   FROM world
   WHERE name = 'Argentina' or name = 'Australia'
)
order by name;

-- 4). Between Canada and Poland
SELECT name, population
FROM world
WHERE population > (
    SELECT population 
	FROM world 
    WHERE name = 'United Kingdom'
    ) 
and population < (
	SELECT population
	FROM world 
	WHERE name = 'Germany'
);

-- 5). Percentages of Germany
select name, 
concat(Round(population*100/(select population from world where name = 'Germany')),'%') as percentage
from world
where continent = 'Europe';

-- 6). Bigger than every country in Europe
select name 
from world 
where gdp > all(
   select gdp
   from world
   where continent='Europe' and gdp IS NOT NULL
);

-- 7). Largest in each continent
SELECT x.continent, x.name, x.area
FROM world x
WHERE x.area >= ALL(
   SELECT area 
   FROM world y
   WHERE y.continent = x.continent AND y.area IS NOT NULL
);

-- 8). First country of each continent (alphabetically)
SELECT c1.continent, c1.name
FROM world c1
WHERE c1.name = (
    SELECT MIN(c2.name)
    FROM world c2
    WHERE c2.continent = c1.continent
);

-- 9). Difficult Questions That Utilize Techniques Not Covered In Prior Sections
SELECT name, continent, population
FROM world
WHERE continent IN (
    SELECT continent
    FROM world
    GROUP BY continent
    HAVING MAX(population) <= 25000000
); 

-- 10). Three time bigger
SELECT c1.name, c1.continent
FROM world c1
WHERE c1.population > ALL (
SELECT 3*c2.population
    FROM world c2
    WHERE c2.continent=c1.continent AND c2.name != c1.name AND c2.population IS NOT NULL
);












################  SUM and COUNT  #############
-- 1). Total world population
SELECT SUM(population) FROM world;

-- 2). List of continents
SELECT distinct continent from world;

-- 3). GDP of Africa
select sum(gdp) from world where continent = 'Africa';

-- 4). Count the big countries
select count(distinct name) from world where area>1000000; 

-- 5). Baltic states population
select sum(population)
from world 
where name in ('Estonia', 'Latvia', 'Lithuania');

-- 6). Counting the countries of each continent
select continent, count(name)
from world 
group by continent;

-- 7). Counting big countries in each continent
select continent, count(name)
from world 
where population >= 10000000 
group by continent;

-- 8). Counting big continents
select continent 
from world 
group by continent 
having sum(population)>= 100000000;













################  The JOIN operation  #############
-- 1). Modify it to show the matchid and player name for
-- all goals scored by Germany. To identify German players, check for: teamid = 'GER'
select matchid, player from goal where teamid = 'GER';

-- 2). Show id, stadium, team1, team2 for just game 1012
SELECT id,stadium,team1,team2 FROM game where id = 1012;

-- 3). Modify it to show the player, teamid, stadium and mdate for every German goal.
SELECT b.player, b.teamid, a.stadium, a.mdate
FROM game as a 
JOIN goal as b on a.id = b.matchid
where b.teamid = 'GER';

-- 4). Show the team1, team2 and player for every goal scored by a player called Mario player LIKE 'Mario%'
select b.team1, b.team2, a.player 
from goal as a
join game as b on a.matchid = b.id
where player like 'Mario%'; 

-- 5). Show player, teamid, coach, gtime for all goals scored in the first 10 minutes gtime<=10
SELECT g.player, g.teamid, e.coach, g.gtime
FROM goal as g
JOIN eteam as e on g.teamid = e.id
WHERE g.gtime <= 10;

-- 6). List the dates of the matches and the name of the team in which 'Fernando Santos' was the team1 coach
select g.mdate, e.teamname 
from game as g
join eteam as e on g.team1 = e.id
where e.coach = 'Fernando Santos';

-- 7). List the player for every goal scored in a game where the stadium was 'National Stadium, Warsaw
select a.player 
from goal as a
join game as b on a.matchid = b.id
where b.stadium = 'National Stadium, Warsaw';

-- 8). Instead show the name of all players who scored a goal against Germany.
SELECT distinct b.player
FROM game as a
JOIN goal as b on b.matchid = a.id 
WHERE b.teamid != 'GER' and (a.team1 = 'GER' or a.team2 = 'GER');

-- 9). Show teamname and the total number of goals scored.
SELECT teamname, count(player)
FROM eteam JOIN goal ON id=teamid
group by teamname
ORDER BY teamname;

-- 10). Show the stadium and the number of goals scored in each stadium.
SELECT stadium , count(player)
FROM game JOIN goal ON id=matchid
group by stadium
ORDER BY stadium;

-- 11). For every match involving 'POL', show the matchid, date and the number of goals scored.
SELECT b.matchid, a.mdate, count(b.player)
FROM game as a
JOIN goal as b ON b.matchid = a.id
WHERE (a.team1 = 'POL' OR a.team2 = 'POL')
group by b.matchid, a.mdate;

-- 12). For every match where 'GER' scored, show matchid, match date and the number of goals scored by 'GER'
SELECT b.matchid, a.mdate, count(b.teamid)
FROM game as a
JOIN goal as b ON b.matchid = a.id
WHERE (b.teamid = 'GER')
group by b.matchid, a.mdate;

-- 13). List every match with the goals scored by each team as shown. 
-- This will use "CASE WHEN" which has not been explained in any previous exercises.
SELECT mdate, 
team1, SUM(CASE WHEN teamid = team1 THEN 1 ELSE 0 END) AS score1,
team2, SUM(CASE WHEN teamid = team2 THEN 1 ELSE 0 END) AS score2
FROM game
LEFT JOIN goal ON game.id = goal.matchid
GROUP BY game.id, game.mdate, team1, team2 
ORDER BY mdate, game.id, team1, team2;












################   More JOIN operations   #############
-- 1). 1962 movies
SELECT id, title FROM movie WHERE yr=1962 and budget > 2000000;

-- 2). When was Citizen Kane released?
select yr from movie where title = 'Citizen Kane';

-- 3). Star Trek movies
select id, title, yr from movie where title like 'Star Trek%' order by yr;

-- 4). id for actor Glenn Close
select id from actor where name = 'Glenn Close';

-- 5). id for Casablanca
select id from movie where title = 'Casablanca' and yr = 1942;

-- 6). Cast list for Casablanca
SELECT actor.name
FROM actor
JOIN casting ON actor.id = casting.actorid
WHERE casting.movieid = 132689;

-- 7). Alien cast list
SELECT actor.name
FROM actor
JOIN casting ON actor.id = casting.actorid
JOIN movie ON casting.movieid = movie.id
WHERE movie.title = 'Alien';

-- 8). Harrison Ford movies
SELECT movie.title
FROM movie
JOIN casting ON movie.id = casting.movieid
JOIN actor ON casting.actorid = actor.id
WHERE actor.name = 'Harrison Ford';

-- 9). Harrison Ford as a supporting actor
SELECT movie.title
FROM movie
JOIN casting ON movie.id = casting.movieid
JOIN actor ON casting.actorid = actor.id
WHERE actor.name = 'Harrison Ford' and casting.ord != 1;

-- 10). Lead actors in 1962 movies
select m.title, a.name from movie as m
join casting as c on c.movieid = m.id
join actor as a on a.id = c.actorid
where m.yr = 1962 and c.ord = 1;

-- 11). Busy years for Rock Hudson
SELECT m.title, a.name 
FROM movie as m
JOIN casting as c on c.movieid = m.id
JOIN actor as a on c.actorid = a.id
WHERE m.id IN (
  SELECT c.movieid FROM casting as c
  JOIN actor as a on c.actorid = a.id
  WHERE a.name='Julie Andrews')
and c.ord = 1;


-- 12). Lead actor in Julie Andrews movies
SELECT b.matchid, a.mdate, count(b.teamid)
FROM game as a
JOIN goal as b ON b.matchid = a.id
WHERE (b.teamid = 'GER')
group by b.matchid, a.mdate;

-- 13). Actors with 15 leading roles
SELECT a.name
FROM actor as a
JOIN casting as c ON a.id = c.actorid
WHERE c.ord = 1
GROUP BY a.name
HAVING COUNT(*) >= 15
ORDER BY a.name;

-- 14). released in the year 1978
SELECT m.title, count(c.actorid) as totalActors
FROM movie as m
JOIN casting as c ON m.id = c.movieid
WHERE m.yr = 1978
GROUP BY m.title
ORDER BY totalActors DESC, m.title;

-- 15). with 'Art Garfunkel'
select distinct a.name 
from actor as a
join casting as c on c.actorid = a.id
where c.movieid in (
select movieid from casting as c
join actor as a on c.actorid = a.id
where a.name = 'Art Garfunkel')
and a.name != 'Art Garfunkel';