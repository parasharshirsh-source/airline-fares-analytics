--THE CASE OF US DOMESTIC AIRFARES: COST OR COMPETITION?--
--All queries run on one table: airline_fares (the original airline_fares_recent.csv)--

--Q1 (SELECT and LIMIT): What does the original data look like?--
select * from airline_fares_recent limit 5;

--Q2 (DISTINCT): Which years and quarters does the data cover?--
select distinct Year, quarter
from airline_fares_recent
order by Year, quarter;

--Q3 (Aliases, ORDER BY DESC, LIMIT): Which are the 10 longest routes?--
select distinct airport_1 as "ORIGIN", airport_2 as "DESTINATION", nsmiles as "DISTANCE_MILES"
from airline_fares_recent
order by nsmiles desc
limit 10;

--Q4 (ORDER BY DESC, LIMIT): Which 10 route-quarters had the highest average fare?--
select city1, city2, Year, quarter, fare, carrier_lg
from airline_fares_recent
order by fare desc
limit 10;

--Q5 (WHERE with AND): Which route-quarters cost more than $500 in 2023, and which airlines lead them?--
select carrier_lg, count(*) as routes_above_500
from airline_fares_recent
where Year = 2023 and fare > 500
group by carrier_lg
order by routes_above_500 desc;

--Q6 (WHERE with OR): How many route-quarters are led by Spirit (NK) or Frontier (F9)?--
select carrier_lg, count(*) as routes_led
from airline_fares_recent
where carrier_lg = 'NK' or carrier_lg = 'F9'
group by carrier_lg;

--Q7 (WHERE with IN): How many route-quarters do the legacy airlines lead, and at what fare?--
select carrier_lg, count(*) as routes_led, round(avg(fare), 2) as avg_fare
from airline_fares_recent
where carrier_lg in ('AA', 'DL', 'UA', 'AS')
group by carrier_lg
order by routes_led desc;

--Q8 (WHERE with NOT IN): How many route-quarters do the non-legacy (low-cost) airlines lead, and at what fare?--
select carrier_lg, count(*) as routes_led, round(avg(fare), 2) as avg_fare
from airline_fares_recent
where carrier_lg not in ('AA', 'DL', 'UA', 'AS')
group by carrier_lg
order by routes_led desc;

--Q9 (WHERE with BETWEEN): How many route-quarters are medium-haul (500 to 1,500 miles), and what do they cost?--
select count(*) as medium_route_quarters, round(avg(fare), 2) as avg_fare
from airline_fares_recent
where nsmiles between 500 and 1500;

--Q10 (WHERE with LIKE): Which routes start from the New York City area, and what do they cost?--
select airport_1, airport_2, city2, nsmiles, round(avg(fare), 2) as avg_fare
from airline_fares_recent
where city1 like '%New York%'
group by airport_1, airport_2, city2, nsmiles
order by avg_fare desc
limit 10;

--Q11 (IS NULL): Which records have no airline information?--
select city1, city2, Year, quarter, passengers, fare, carrier_lg, large_ms
from airline_fares_recent
where carrier_lg is null;

--Q12 (COALESCE): How do we show the missing airline as 'Unknown' instead of a blank?--
select city1, city2, fare,
       coalesce(carrier_lg, 'Unknown') as leading_airline,
       coalesce(large_ms, 0) as leader_share
from airline_fares_recent
where carrier_lg is null
limit 10;

--Q13 (CASE WHEN and ROUND): How many route-quarters fall in each fare band?--
select
    case
        when fare < 150 then '1. Budget (under $150)'
        when fare < 250 then '2. Standard ($150-249)'
        when fare < 400 then '3. Premium ($250-399)'
        else '4. Very high ($400+)'
    end as fare_band,
    count(*) as route_quarters,
    round(avg(fare), 2) as avg_fare
from airline_fares_recent
group by fare_band
order by fare_band;

--Q14 (Text functions (||, UPPER, LENGTH)): How do we build readable route labels for reports?--
select distinct
       airport_1 || ' - ' || airport_2 as route_code,
       upper(city1) || ' TO ' || upper(city2) as route_name,
       Year || ' Q' || quarter as period,
       length(airport_1 || airport_2) as code_length
from airline_fares_recent
limit 5;

--Q15 (COUNT, SUM, AVG, MIN, MAX): What does the overall fare picture look like?--
select count(*) as route_quarters,
       count(distinct airport_1 || airport_2) as unique_routes,
       round(avg(fare), 2) as avg_fare,
       min(fare) as lowest_fare,
       max(fare) as highest_fare,
       sum(passengers) as sum_of_daily_passengers
from airline_fares_recent

--Q16 (GROUP BY): Which quarter of the year has the highest average fare? (seasonality)--
select quarter,
       count(*) as route_quarters,
       round(avg(fare), 2) as avg_fare
from airline_fares_recent
group by quarter
order by avg_fare desc;

--Q17 (GROUP BY and HAVING): Which airlines lead more than 500 route-quarters, and at what average fare?--
select carrier_lg,
       count(*) as routes_led,
       round(avg(fare), 2) as avg_fare,
       round(avg(large_ms), 3) as avg_market_share
from airline_fares_recent
where carrier_lg is not null
group by carrier_lg
having count(*) > 500
order by routes_led desc;

--Q18 (INNER JOIN (self-join)): For routes flown in both 2022 Q1 and 2024 Q1, how did fares change by leader type?--
select
    case when a.carrier_lg in ('AA', 'DL', 'UA', 'AS') then 'Legacy' else 'Low-cost' end as leader_type_2022,
    count(*) as routes,
    round(avg(a.fare), 2) as avg_fare_2022_q1,
    round(avg(b.fare), 2) as avg_fare_2024_q1,
    round(avg(b.fare - a.fare), 2) as avg_change
from airline_fares_recent a
inner join airline_fares_recent b
        on a.airport_1 = b.airport_1 and a.airport_2 = b.airport_2
where a.Year = 2022 and a.quarter = 1
  and b.Year = 2024 and b.quarter = 1
  and a.carrier_lg is not null
group by leader_type_2022;

--Q19 (INNER JOIN (self-join)): On which routes did the leading airline change between 2022 Q1 and 2024 Q1, and what happened to the fare?--
select a.airport_1 || ' - ' || a.airport_2 as route,
       a.carrier_lg as leader_2022, b.carrier_lg as leader_2024,
       a.fare as fare_2022_q1, b.fare as fare_2024_q1,
       round(b.fare - a.fare, 2) as change
from airline_fares_recent a
inner join airline_fares_recent b
        on a.airport_1 = b.airport_1 and a.airport_2 = b.airport_2
where a.Year = 2022 and a.quarter = 1
  and b.Year = 2024 and b.quarter = 1
  and a.carrier_lg <> b.carrier_lg
order by change desc
limit 10;

--Q20 (LEFT JOIN (self-join)): How many routes flown in 2022 Q1 were no longer in the data in 2024 Q1?--
select
    case when b.fare is null then 'Not in 2024 Q1' else 'Still in 2024 Q1' end as status,
    count(*) as routes,
    round(avg(a.fare), 2) as avg_fare_2022_q1,
    round(avg(a.passengers), 0) as avg_passengers_2022_q1
from airline_fares_recent a
left join airline_fares_recent b
       on a.airport_1 = b.airport_1 and a.airport_2 = b.airport_2
      and b.Year = 2024 and b.quarter = 1
where a.Year = 2022 and a.quarter = 1
group by status;

--Q21 (INNER JOIN vs LEFT JOIN): Does an INNER JOIN lose routes that a LEFT JOIN keeps?--
select 'INNER JOIN' as join_type, count(*) as routes_kept
from airline_fares_recent a
inner join airline_fares_recent b
        on a.airport_1 = b.airport_1 and a.airport_2 = b.airport_2
       and b.Year = 2024 and b.quarter = 1
where a.Year = 2022 and a.quarter = 1
union all
select 'LEFT JOIN', count(*)
from airline_fares_recent a
left join airline_fares_recent b
       on a.airport_1 = b.airport_1 and a.airport_2 = b.airport_2
      and b.Year = 2024 and b.quarter = 1
where a.Year = 2022 and a.quarter = 1;

--Q22 (CASE WHEN, GROUP BY): Do routes led by legacy airlines cost more than routes led by low-cost airlines?--
select
    case when carrier_lg in ('AA', 'DL', 'UA', 'AS') then 'Legacy' else 'Low-cost' end as leader_type,
    count(*) as route_quarters,
    round(avg(fare), 2) as avg_fare,
    round(avg(nsmiles), 0) as avg_distance,
    round(avg(large_ms), 3) as avg_leader_share
from airline_fares_recent
where carrier_lg is not null
group by leader_type;

--Q23 (CASE WHEN, GROUP BY): Is the legacy premium there for short, medium and long routes? (cost vs competition)--
select
    case
        when nsmiles < 500 then '1. Short (<500 mi)'
        when nsmiles <= 1500 then '2. Medium (500-1500 mi)'
        else '3. Long (1500+ mi)'
    end as distance_band,
    case when carrier_lg in ('AA', 'DL', 'UA', 'AS') then 'Legacy' else 'Low-cost' end as leader_type,
    count(*) as route_quarters,
    round(avg(fare), 2) as avg_fare,
    round(avg(fare / nsmiles), 3) as avg_fare_per_mile
from airline_fares_recent
where carrier_lg is not null
group by distance_band, leader_type
order by distance_band, leader_type;

--Q24 (CASE WHEN, GROUP BY): Does market dominance mean higher fares for both airline types?--
select
    case
        when large_ms < 0.5 then '1. Competitive (<50%)'
        when large_ms < 0.9 then '2. Dominant (50-90%)'
        else '3. Near-monopoly (90%+)'
    end as market_structure,
    case when carrier_lg in ('AA', 'DL', 'UA', 'AS') then 'Legacy' else 'Low-cost' end as leader_type,
    count(*) as route_quarters,
    round(avg(fare), 2) as avg_fare,
    round(avg(nsmiles), 0) as avg_distance
from airline_fares_recent
where carrier_lg is not null
group by market_structure, leader_type
order by market_structure, leader_type;