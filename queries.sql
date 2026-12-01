-- Query 1: Movies with a budget over $10000
START TRANSACTION;

SELECT title
FROM Movie
WHERE budget > 10000;

COMMIT;

-- Query 2: Studios with more than one movie
START TRANSACTION;

SELECT s.studio_id, s.studio_name, COUNT(*) AS movie_count
FROM Movie m
INNER JOIN Studio s ON m.studio_id = s.studio_id
GROUP BY s.studio_id, s.studio_name
HAVING movie_count > 1
ORDER BY movie_count DESC;

COMMIT;

-- Query 3: Each movie with the name of the studio that owns it

START TRANSACTION;

SELECT m.title, s.studio_name
FROM Movie m
INNER JOIN Studio s ON m.studio_id = s.studio_id;

COMMIT;

-- Query 4: Movies that earned more than the average movie.

START TRANSACTION;

SELECT title, revenue
FROM Movie
WHERE revenue > (
SELECT AVG(revenue)
FROM Movie
);

COMMIT;

-- Query 5: The studio with the highest total revenue

START TRANSACTION;

SELECT s.studio_id, s.studio_name, SUM(m.revenue) AS total_revenue
FROM Studio s 
INNER JOIN Movie m ON s.studio_id = m.studio_id 
GROUP BY s.studio_id, s.studio_name 
ORDER BY total_revenue DESC 
LIMIT 1; 

COMMIT;

-- Query 6: workers with names >= length 15 who worked on the lowest rated movie.

START TRANSACTION;

SELECT DISTINCT w.worker_id, w.worker_name, m.title
FROM Workers w
INNER JOIN WorksOn wo ON w.worker_id = wo.worker_id
INNER JOIN Movie m ON wo.movie_id = m.movie_id
WHERE CHAR_LENGTH(w.worker_name) >= 15
  AND m.movie_id = (
      SELECT movie_id 
      FROM Rates 
      GROUP BY movie_id 
      ORDER BY AVG(rating) ASC 
      LIMIT 1
  );

COMMIT;

-- Query 7: Actors who act in multiple movies

START TRANSACTION;
  
SELECT w.worker_id, w.worker_name, COUNT(DISTINCT r.movie_id) AS movie_count
FROM Workers w
INNER JOIN CastMember c ON w.worker_id = c.worker_id
INNER JOIN Role r ON w.worker_id = r.worker_id
GROUP BY w.worker_id, w.worker_name
HAVING movie_count > 1
ORDER BY movie_count DESC;

COMMIT;
