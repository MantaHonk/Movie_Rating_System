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

-- Queries 8 to 12 write data. Run them in order: Query 12 removes everything
-- that Queries 8, 9 and 11 add or change, so the sample data ends up unchanged.

-- Query 8: Add a new movie with its studio and lead actor.

START TRANSACTION;

INSERT INTO Studio (studio_id, studio_name, studio_location)
VALUES (9001, 'Island Films', 'Victoria, BC');

INSERT INTO Movie (movie_id, title, budget, revenue, studio_id)
VALUES (999001, 'Harbour Lights', 5000000, 999999999, 9001);

INSERT INTO Workers (worker_id, worker_name)
VALUES (99990001, 'Alex Rivers');

INSERT INTO CastMember (worker_id)
VALUES (99990001);

INSERT INTO Role (character_played, cast_order, worker_id, movie_id)
VALUES ('Captain Lee', 0, 99990001, 999001);

COMMIT;

-- Query 9: A new user signs up and rates that movie.

START TRANSACTION;

INSERT INTO User (profile_id, profile_name)
VALUES (99990001, 'test_user');

INSERT INTO Rates (profile_id, movie_id, rating, rates_timestamp)
VALUES (99990001, 999001, 8, UTC_TIMESTAMP());

COMMIT;

-- Query 10: Move Toy Story to the new studio, then undo it with ROLLBACK.

START TRANSACTION;

UPDATE Movie
SET studio_id = 9001
WHERE movie_id = 862;

SELECT title, studio_id AS studio_before_rollback
FROM Movie
WHERE movie_id = 862;

ROLLBACK;

SELECT title, studio_id AS studio_after_rollback
FROM Movie
WHERE movie_id = 862;

-- Query 11: The user from Query 9 changes their rating to 10.
-- FOR UPDATE locks the row, so no one else can change it between the read and the update.

START TRANSACTION;

SELECT rating INTO @r
FROM Rates
WHERE profile_id = 99990001 AND movie_id = 999001
FOR UPDATE;

UPDATE Rates
SET rating = 10
WHERE profile_id = 99990001 AND movie_id = 999001 AND rating = @r;

SELECT @r AS old_rating, rating AS new_rating
FROM Rates
WHERE profile_id = 99990001 AND movie_id = 999001;

COMMIT;

-- Query 12: Remove the new movie and everything that references it.
-- Rows that hold a foreign key must be deleted before the rows they point to.

START TRANSACTION;

DELETE FROM Rates WHERE movie_id = 999001;
DELETE FROM User WHERE profile_id = 99990001;
DELETE FROM Role WHERE movie_id = 999001;
DELETE FROM CastMember WHERE worker_id = 99990001;
DELETE FROM Workers WHERE worker_id = 99990001;
DELETE FROM Movie WHERE movie_id = 999001;
DELETE FROM Studio WHERE studio_id = 9001;

COMMIT;
