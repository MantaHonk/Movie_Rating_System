--Here, user_id is a placeholder for a database user account or role (for example, app_user or 'app_user'@'localhost'), distinct from profile_id in the User table. 

--Users also cannot select the users table
GRANT SELECT ON Studio, Movie, Workers, CastMember, Role, WorksOn TO user_id;
GRANT SELECT, INSERT, UPDATE ON Rates TO user_id;

GRANT UPDATE (budget, revenue, imdb_rating) ON Movie TO user_id WITH GRANT OPTION;
GRANT INSERT, UPDATE, DELETE ON Rates TO user_id WITH GRANT OPTION;

