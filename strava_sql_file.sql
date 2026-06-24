-- PHASE 1 — DATA OVERVIEW

-- 1. Total users
SELECT COUNT(DISTINCT Id) AS total_users
FROM dailyactivity_merged;

-- 2. Total records summary
SELECT 
    (SELECT COUNT(*) FROM dailyactivity_merged) AS daily_activity_records,
    (SELECT COUNT(*) FROM heartrate_seconds_merged) AS heartrate_records,
    (SELECT COUNT(*) FROM minutestepsnarrow_merged) AS minute_steps_records,
    (SELECT COUNT(*) FROM sleepday_merged) AS sleep_records,
    (SELECT COUNT(*) FROM weightloginfo_merged) AS weight_records;

-- 3. Dataset date range
SELECT 
    MIN(ActivityDate) AS start_date,
    MAX(ActivityDate) AS end_date
FROM dailyactivity_merged;


-- PHASE 2 — ACTIVITY ANALYSIS

-- 1. Average daily steps per user
SELECT 
    Id,
    ROUND(AVG(TotalSteps), 0) AS avg_daily_steps
FROM dailyactivity_merged
GROUP BY Id
ORDER BY avg_daily_steps DESC;

-- 2. Most active user based on total steps
SELECT 
    Id,
    SUM(TotalSteps) AS total_steps
FROM dailyactivity_merged
GROUP BY Id
ORDER BY total_steps DESC
LIMIT 1;

-- 3. Average calories burned per user
SELECT 
    Id,
    ROUND(AVG(Calories), 0) AS avg_calories
FROM dailyactivity_merged
GROUP BY Id
ORDER BY avg_calories DESC;


-- PHASE 3 — ACTIVITY LEVEL DISTRIBUTION

-- 1. Average minutes by activity type
SELECT 
    ROUND(AVG(VeryActiveMinutes), 1) AS very_active_minutes,
    ROUND(AVG(FairlyActiveMinutes), 1) AS fairly_active_minutes,
    ROUND(AVG(LightlyActiveMinutes), 1) AS lightly_active_minutes,
    ROUND(AVG(SedentaryMinutes), 1) AS sedentary_minutes
FROM dailyactivity_merged;

-- PHASE 4 — SLEEP ANALYSIS

-- 1. Average sleep per user
SELECT 
    Id,
    ROUND(AVG(TotalMinutesAsleep), 0) AS avg_sleep_minutes,
    ROUND(AVG(TotalMinutesAsleep) / 60, 2) AS avg_sleep_hours
FROM sleepday_merged
GROUP BY Id
ORDER BY avg_sleep_minutes DESC;

-- 2. Average time in bed per user
SELECT 
    Id,
    ROUND(AVG(TotalTimeInBed), 0) AS avg_time_in_bed_minutes,
    ROUND(AVG(TotalTimeInBed) / 60, 2) AS avg_time_in_bed_hours
FROM sleepday_merged
GROUP BY Id
ORDER BY avg_time_in_bed_minutes DESC;

-- 3. Sleep efficiency
SELECT 
    Id,
    ROUND(AVG(TotalMinutesAsleep / TotalTimeInBed) * 100, 2) AS sleep_efficiency_percentage
FROM sleepday_merged
WHERE TotalTimeInBed > 0
GROUP BY Id
ORDER BY sleep_efficiency_percentage DESC;

-- 4. Sleep vs steps relationship
SELECT 
    da.Id,
    ROUND(AVG(da.TotalSteps), 0) AS avg_steps,
    ROUND(AVG(sd.TotalMinutesAsleep), 0) AS avg_sleep_minutes,
    ROUND(AVG(sd.TotalMinutesAsleep) / 60, 2) AS avg_sleep_hours
FROM dailyactivity_merged da
JOIN sleepday_merged sd
    ON da.Id = sd.Id
GROUP BY da.Id
ORDER BY avg_steps DESC;

-- 5. Sleep category
SELECT
    Id,
    ROUND(AVG(TotalMinutesAsleep) / 60, 2) AS avg_sleep_hours,
    CASE
        WHEN AVG(TotalMinutesAsleep) < 360 THEN 'Low Sleep'
        WHEN AVG(TotalMinutesAsleep) BETWEEN 360 AND 480 THEN 'Normal Sleep'
        ELSE 'High Sleep'
    END AS sleep_category
FROM sleepday_merged
GROUP BY Id;


-- PHASE 5 — HOURLY BEHAVIOR ANALYSIS

-- 1. Most active hour of the day
SELECT 
    HOUR(STR_TO_DATE(ActivityHour, '%m/%d/%Y %h:%i:%s %p')) AS hour_of_day,
    ROUND(AVG(TotalIntensity), 2) AS avg_intensity
FROM hourlyintensities_merged
GROUP BY hour_of_day
ORDER BY avg_intensity DESC;

-- 2. Average steps per hour
SELECT 
    HOUR(STR_TO_DATE(ActivityHour, '%m/%d/%Y %h:%i:%s %p')) AS hour_of_day,
    ROUND(AVG(StepTotal), 0) AS avg_hourly_steps
FROM hourlysteps_merged
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- 3. Average calories per hour
SELECT 
    HOUR(STR_TO_DATE(ActivityHour, '%m/%d/%Y %h:%i:%s %p')) AS hour_of_day,
    ROUND(AVG(Calories), 0) AS avg_hourly_calories
FROM hourlycalories_merged
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- 4. Peak calorie-burning hour
SELECT 
    HOUR(STR_TO_DATE(ActivityHour, '%m/%d/%Y %h:%i:%s %p')) AS hour_of_day,
    ROUND(AVG(Calories), 0) AS avg_calories
FROM hourlycalories_merged
GROUP BY hour_of_day
ORDER BY avg_calories DESC
LIMIT 1;


-- PHASE 6 — HEART RATE ANALYSIS

-- 1. Average heart rate per user
SELECT 
    Id,
    ROUND(AVG(Value), 0) AS avg_heart_rate
FROM heartrate_seconds_merged
GROUP BY Id
ORDER BY avg_heart_rate DESC;

-- 2. Minimum and maximum heart rate per user
SELECT 
    Id,
    MIN(Value) AS min_heart_rate,
    MAX(Value) AS max_heart_rate,
    ROUND(AVG(Value), 0) AS avg_heart_rate
FROM heartrate_seconds_merged
GROUP BY Id
ORDER BY avg_heart_rate DESC;

-- 3. Heart rate by hour
SELECT 
    Id,
    DATE(STR_TO_DATE(Time, '%m/%d/%Y %h:%i:%s %p')) AS heart_date,
    HOUR(STR_TO_DATE(Time, '%m/%d/%Y %h:%i:%s %p')) AS heart_hour,
    ROUND(AVG(Value), 0) AS avg_heart_rate
FROM heartrate_seconds_merged
GROUP BY Id, heart_date, heart_hour
ORDER BY Id, heart_date, heart_hour;

-- 4. Heart rate vs intensity
SELECT 
    h.Id,
    ROUND(AVG(h.Value), 0) AS avg_heart_rate,
    ROUND(AVG(i.TotalIntensity), 2) AS avg_intensity
FROM heartrate_seconds_merged h
JOIN hourlyintensities_merged i
    ON h.Id = i.Id
GROUP BY h.Id
ORDER BY avg_heart_rate DESC;


-- PHASE 7 — USER SEGMENTATION

-- 1. Classify users by activity level
SELECT 
    Id,
    ROUND(AVG(TotalSteps), 0) AS avg_steps,
    CASE 
        WHEN AVG(TotalSteps) < 5000 THEN 'Sedentary'
        WHEN AVG(TotalSteps) BETWEEN 5000 AND 10000 THEN 'Moderately Active'
        ELSE 'Highly Active'
    END AS activity_category
FROM dailyactivity_merged
GROUP BY Id
ORDER BY avg_steps DESC;

-- 2. Count users in each activity category
SELECT 
    activity_category,
    COUNT(*) AS user_count
FROM (
    SELECT 
        Id,
        CASE 
            WHEN AVG(TotalSteps) < 5000 THEN 'Sedentary'
            WHEN AVG(TotalSteps) BETWEEN 5000 AND 10000 THEN 'Moderately Active'
            ELSE 'Highly Active'
        END AS activity_category
    FROM dailyactivity_merged
    GROUP BY Id
) AS user_segments
GROUP BY activity_category;


-- PHASE 8 — CALORIE EFFICIENCY

-- 1. Calories burned per step ratio
SELECT 
    Id,
    SUM(Calories) AS total_calories,
    SUM(TotalSteps) AS total_steps,
    ROUND(SUM(Calories) / NULLIF(SUM(TotalSteps), 0), 4) AS calories_per_step
FROM dailyactivity_merged
GROUP BY Id
ORDER BY calories_per_step DESC;

-- 2. Calories burned per distance
SELECT 
    Id,
    SUM(Calories) AS total_calories,
    ROUND(SUM(TotalDistance), 2) AS total_distance,
    ROUND(SUM(Calories) / NULLIF(SUM(TotalDistance), 0), 2) AS calories_per_distance
FROM dailyactivity_merged
GROUP BY Id
ORDER BY calories_per_distance DESC;


-- PHASE 9 — WEEKDAY ANALYSIS

-- 1. Average steps by weekday
SELECT 
    DAYNAME(STR_TO_DATE(ActivityDate, '%m/%d/%Y')) AS weekday_name,
    ROUND(AVG(TotalSteps), 0) AS avg_steps
FROM dailyactivity_merged
GROUP BY weekday_name
ORDER BY avg_steps DESC;

-- 2. Average calories by weekday
SELECT 
    DAYNAME(STR_TO_DATE(ActivityDate, '%m/%d/%Y')) AS weekday_name,
    ROUND(AVG(Calories), 0) AS avg_calories
FROM dailyactivity_merged
GROUP BY weekday_name
ORDER BY avg_calories DESC;

-- 3. Average sedentary minutes by weekday
SELECT 
    DAYNAME(STR_TO_DATE(ActivityDate, '%m/%d/%Y')) AS weekday_name,
    ROUND(AVG(SedentaryMinutes), 0) AS avg_sedentary_minutes
FROM dailyactivity_merged
GROUP BY weekday_name
ORDER BY avg_sedentary_minutes DESC;


-- PHASE 10 — WEIGHT ANALYSIS

-- 1. Average BMI per user
SELECT 
    Id,
    ROUND(AVG(BMI), 2) AS avg_bmi
FROM weightloginfo_merged
GROUP BY Id
ORDER BY avg_bmi DESC;

-- 2. BMI category
SELECT
    Id,
    ROUND(AVG(BMI), 2) AS avg_bmi,
    CASE
        WHEN AVG(BMI) < 18.5 THEN 'Underweight'
        WHEN AVG(BMI) BETWEEN 18.5 AND 24.9 THEN 'Normal'
        WHEN AVG(BMI) BETWEEN 25 AND 29.9 THEN 'Overweight'
        ELSE 'Obese'
    END AS bmi_category
FROM weightloginfo_merged
GROUP BY Id;


-- PHASE 11 — FINAL SUMMARY VIEWS

-- 1. User activity summary view
CREATE OR REPLACE VIEW user_activity_summary AS
SELECT
    Id,
    ROUND(AVG(TotalSteps), 0) AS avg_steps,
    ROUND(AVG(Calories), 0) AS avg_calories,
    ROUND(AVG(TotalDistance), 2) AS avg_distance,
    ROUND(AVG(VeryActiveMinutes), 1) AS avg_very_active_minutes,
    ROUND(AVG(FairlyActiveMinutes), 1) AS avg_fairly_active_minutes,
    ROUND(AVG(LightlyActiveMinutes), 1) AS avg_lightly_active_minutes,
    ROUND(AVG(SedentaryMinutes), 1) AS avg_sedentary_minutes
FROM dailyactivity_merged
GROUP BY Id;

-- 2. View result
SELECT *
FROM user_activity_summary
ORDER BY avg_steps DESC;