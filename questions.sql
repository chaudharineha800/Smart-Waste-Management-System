USE Project;

-- Display all records from Bins table
SELECT * FROM Bins;

-- Display all records from Collections table
SELECT * FROM Collections;

-- Display all records from Routes table
SELECT * FROM Routes;

-- Display all records from Workers table
SELECT * FROM Workers;


-- Total wastage collected from all bins
SELECT SUM(amount_collected) AS TOTAL_WASTAGE
FROM Collections;


-- Total wastage collected per bin type
SELECT bin_type, SUM(amount_collected) AS TOTAL_WASTAGE
FROM Bins
INNER JOIN Collections 
ON Bins.bin_id = Collections.bin_id
GROUP BY bin_type;


-- Bin type analysis: total and average waste per bin type
SELECT b.bin_type, SUM(c.amount_collected) AS total_waste,
       AVG(c.amount_collected) AS avg_waste
FROM Collections c
JOIN Bins b ON c.bin_id = b.bin_id
GROUP BY b.bin_type
ORDER BY total_waste DESC;


-- Bin-wise total and average waste collected
SELECT b.bin_id, b.location, b.bin_type, 
       SUM(c.amount_collected) AS total_waste,
       ROUND(AVG(c.amount_collected),2) AS avg_waste
FROM Collections c
JOIN Bins b ON c.bin_id = b.bin_id
GROUP BY b.bin_id, b.location, b.bin_type
ORDER BY total_waste DESC;


-- Identify overflowing bins (collected waste greater than bin capacity)
SELECT b.bin_id, b.location, b.capacity, SUM(c.amount_collected) AS total_collected
FROM Collections c
JOIN Bins b ON c.bin_id = b.bin_id
GROUP BY b.bin_id, b.location, b.capacity
HAVING SUM(c.amount_collected) > b.capacity
ORDER BY total_collected DESC;


-- Total wastage per bin location
SELECT location, SUM(amount_collected) AS TOTAL_WASTAGE
FROM Bins
INNER JOIN Collections
ON Bins.bin_id = Collections.bin_id
GROUP BY Collections.bin_id
ORDER BY SUM(amount_collected);


-- Locations with the lowest bin capacity
SELECT location, capacity
FROM Bins
WHERE capacity = (
    SELECT MIN(capacity) AS MINIMUM_CAPACITY
    FROM Bins
);


-- Total capacity of bins per bin type
SELECT bin_type, SUM(capacity) AS TOTAL_CAPACITY
FROM Bins
GROUP BY bin_type;


-- Total number of workers assigned per bin/location
SELECT assigned_bin_id, location, COUNT(*) AS TOTAL_WORKERS
FROM Workers
INNER JOIN Bins
ON Workers.assigned_bin_id = Bins.bin_id
GROUP BY assigned_bin_id
ORDER BY assigned_bin_id;


-- Monthly waste trends (total waste collected each month)
SELECT MONTH(c.date) AS month, SUM(c.amount_collected) AS total_waste
FROM Collections c
GROUP BY MONTH(c.date)
ORDER BY month;


-- Weekly waste trends (total waste collected per week)
SELECT YEAR(c.date) AS year, WEEK(c.date, 1) AS week_number, SUM(c.amount_collected) AS total_waste
FROM Collections c
GROUP BY YEAR(c.date), WEEK(c.date, 1)
ORDER BY year, week_number;


-- Workers assigned to the bin that collected the maximum waste
SELECT worker_id, name
FROM Workers
WHERE assigned_bin_id = (
    SELECT Collections.bin_id
    FROM Collections
    INNER JOIN Bins 
    ON Collections.bin_id = Bins.bin_id
    GROUP BY Collections.bin_id
    ORDER BY SUM(amount_collected) DESC
    LIMIT 1
);


-- Workers with more than one assigned bin and list of bins assigned
SELECT name, COUNT(assigned_bin_id) AS TOTAL_BINS,
       GROUP_CONCAT(assigned_bin_id ORDER BY assigned_bin_id) AS BINS_ASSIGNED
FROM Workers
GROUP BY name
HAVING COUNT(*) > 1;


-- Total waste collected by each worker across all routes
SELECT w.worker_id, w.name, SUM(r.total_waste_collected) AS total_waste
FROM Routes r
JOIN Workers w ON r.worker_id = w.worker_id
GROUP BY w.worker_id, w.name
ORDER BY total_waste DESC;


-- Top 10 performing workers and their routes based on waste collected
SELECT w.worker_id, w.name, r.route_id, r.date, r.total_waste_collected
FROM Routes r
JOIN Workers w ON r.worker_id = w.worker_id
ORDER BY r.total_waste_collected DESC
LIMIT 10;


-- Worker who has collected the maximum total waste
SELECT name, SUM(total_waste_collected) AS TOTAL_WASTE
FROM Workers
INNER JOIN Routes
ON Workers.worker_id = Routes.worker_id
GROUP BY Workers.worker_id
ORDER BY SUM(total_waste_collected) DESC
LIMIT 1;


-- Workers who are not assigned to any bin
SELECT name, assigned_bin_id
FROM Workers
WHERE assigned_bin_id IS NULL OR assigned_bin_id = 0;


-- Total number of bins serviced in March
SELECT COUNT(bin_id) AS TOTAL_BINS
FROM Bins
INNER JOIN Workers 
ON Bins.bin_id = Workers.assigned_bin_id
INNER JOIN Routes 
ON Routes.worker_id = Workers.worker_id
WHERE MONTH(Routes.date) = 3;


-- Total waste amount collected in May
SELECT SUM(total_waste_collected) AS TOTAL_Waste_Amount
FROM Bins
INNER JOIN Workers 
ON Bins.bin_id = Workers.assigned_bin_id
INNER JOIN Routes 
ON Routes.worker_id = Workers.worker_id
WHERE MONTH(Routes.date) = 5;


-- Total waste amount collected between March and May
SELECT SUM(total_waste_collected) AS TOTAL_Waste_Amount
FROM Bins
INNER JOIN Workers 
ON Bins.bin_id = Workers.assigned_bin_id
INNER JOIN Routes 
ON Routes.worker_id = Workers.worker_id
WHERE MONTH(Routes.date) BETWEEN 3 AND 5;


-- Names of workers whose names start with 'G'
SELECT name
FROM Workers 
WHERE name LIKE 'G%';
