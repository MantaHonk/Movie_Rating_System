--Here, user_id is a placeholder for a database user account or role (for example, app_user or 'app_user'@'localhost'), distinct from profile_id in the User table. 

--Users also cannot select the users table
GRANT SELECT ON Studio, Movie, Workers, CastMember, Role, WorksOn TO user_id;
GRANT SELECT, INSERT, UPDATE ON Rates TO user_id;

GRANT UPDATE (budget, revenue, imdb_rating) ON Movie TO user_id WITH GRANT OPTION;
GRANT INSERT, UPDATE, DELETE ON Rates TO user_id WITH GRANT OPTION;

--EXAMPLES 

-- allowed, user may search for movies
SELECT movie_id, title, imdb_rating
FROM Movie
LIMIT 5;

SELECT *
FROM User;

-- allowed, may update the imdb rating on a movie
UPDATE Movie
SET imdb_rating = 8.4
WHERE movie_id = 1;

-- Blocked example, cannot change the title of the movie
UPDATE Movie
SET title = 'Changed Title'
WHERE movie_id = 1;


--suppose that we had extended permissions. in case where user can only dfelete their own rating
-- Updates or deletes ONLY if review belongs to profile_id = 1
DELETE FROM Rates
WHERE review_id = 10 AND profile_id = 1;

