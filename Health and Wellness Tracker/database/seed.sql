USE health_wellness_tracker_db;

INSERT INTO indicators (indicator_name, domain, unit, target, direction, frequency, description, active)
SELECT 'Mood Score', 'Mood', 'score', 7.00, 'Above', 'Daily', 'Daily mood rating on a scale from 1 to 10.', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM indicators WHERE indicator_name = 'Mood Score' AND domain = 'Mood');

INSERT INTO indicators (indicator_name, domain, unit, target, direction, frequency, description, active)
SELECT 'Daily Steps', 'Fitness', 'steps', 8000.00, 'Above', 'Daily', 'Total steps taken during the day.', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM indicators WHERE indicator_name = 'Daily Steps' AND domain = 'Fitness');

INSERT INTO indicators (indicator_name, domain, unit, target, direction, frequency, description, active)
SELECT 'Active Minutes', 'Fitness', 'minutes', 30.00, 'Above', 'Daily', 'Minutes of intentional physical activity.', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM indicators WHERE indicator_name = 'Active Minutes' AND domain = 'Fitness');

INSERT INTO indicators (indicator_name, domain, unit, target, direction, frequency, description, active)
SELECT 'Sleep Duration', 'Sleep', 'hours', 8.00, 'Above', 'Daily', 'Hours of sleep during the previous night.', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM indicators WHERE indicator_name = 'Sleep Duration' AND domain = 'Sleep');

INSERT INTO indicators (indicator_name, domain, unit, target, direction, frequency, description, active)
SELECT 'Water Intake', 'Nutrition', 'glasses', 8.00, 'Above', 'Daily', 'Glasses of water consumed during the day.', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM indicators WHERE indicator_name = 'Water Intake' AND domain = 'Nutrition');

INSERT INTO indicators (indicator_name, domain, unit, target, direction, frequency, description, active)
SELECT 'Stress Score', 'Stress', 'score', 4.00, 'Below', 'Daily', 'Daily stress rating on a scale from 1 to 10.', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM indicators WHERE indicator_name = 'Stress Score' AND domain = 'Stress');
