"Query 1: Movies with a budget over $10000"

SELECT title
FROM Movie
WHERE budget > 10000;

"Query 2: Studios in a given city with the most movies"
SELECT s.studio_id, s.studio_name, COUNT(*) AS movie_count
FROM Movie m
INNER JOIN studio s ON m.studio_id = s.studio_id
GROUP BY s.studio_id, s.studio_name
HAVING movie_count > 1
ORDER BY movie_count DESC;

"Query 3: Each movie with the name of the studio that owns it "
SELECT m.movie, s.studio_name
FROM Movie m
INNER JOIN studio s ON m.studio_id = s.studio_id

"Query 4: Movies that earned more than the average movie. "

SELECT title, revenue
FROM Movie
WHERE revenue > (
SELECT AVG(revenue)
FROM Movie
);

"Query 5: The studio with the highest total revenue "

SELECT s.studio_id, s.studio_name, SUM(m.revenue) AS total_revenue
FROM studio s 
INNER JOIN Movie m ON s.studio_id = m.studio_id 
GROUP BY s.studio_id, s.studio_name 
ORDER BY total_revenue DESC 
LIMIT 1; 

"Query 6: workers with names >= length 15 who worked on the lowest rated movie."

SELECT DISTINCT w.worker_id, w.worker_name, m.title
FROM workers w
INNER JOIN WorksOn wo ON w.worker_id = wo.worker_id
INNER JOIN movie m ON wo.movie_id = m.movie_id
WHERE CHAR_LENGTH(w.worker_name) >= 15
  AND m.movie_id = (
      SELECT movie_id 
      FROM rates 
      GROUP BY movie_id 
      ORDER BY AVG(rating) ASC 
      LIMIT 1
  );

"Query 7: Actors who act in multiple movies"
  
SELECT w.worker_id, w.worker_name, COUNT(DISTINCT r.movie_id) AS movie_count
FROM workers w
INNER JOIN castmember c ON w.worker_id = c.worker_id
INNER JOIN role r ON w.worker_id = r.worker_id
GROUP BY w.worker_id, w.worker_name
HAVING movie_count > 1
ORDER BY movie_count DESC;
