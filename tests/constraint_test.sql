-- ============================================================
-- Tests for the new constraints:
--   User:  profile_name_not_empty, profile_password_not_empty
--   Rates: rating (0 to 10)
--
-- Run AFTER init.sql (the -f flag keeps going after expected errors):
--   sudo mysql -t -f movie_db < constraint_tests_new.sql
--
-- Test rows use ids 6000+ and are removed at the start and end.
-- ============================================================
USE movie_db;

-- Pre-clean in case an earlier run was interrupted
DELETE FROM Rates  WHERE profile_id = 6005 OR movie_id BETWEEN 6000 AND 6999;
DELETE FROM Movie  WHERE movie_id BETWEEN 6000 AND 6999;
DELETE FROM User   WHERE profile_id BETWEEN 6000 AND 6999;
DELETE FROM Studio WHERE studio_id = 6000;

-- Setup: one studio, six movies, one user to rate with
INSERT INTO Studio VALUES (6000, 'Test Studio', 'LA');
INSERT INTO Movie VALUES
    (6001, 'M1', 1000, 5000, 7.0, 6000),
    (6002, 'M2', 1000, 5000, 7.0, 6000),
    (6003, 'M3', 1000, 5000, 7.0, 6000),
    (6004, 'M4', 1000, 5000, 7.0, 6000),
    (6005, 'M5', 1000, 5000, 7.0, 6000),
    (6006, 'M6', 1000, 5000, 7.0, 6000);
INSERT INTO User VALUES (6005, 'rater', 'hashed_pw');

-- ============================================================
-- USER TABLE
-- ============================================================
SELECT '=== USER TESTS ===' AS section;

SELECT 'U1: valid name and password (should succeed)' AS test;
INSERT INTO User VALUES (6101, 'alice', 'hashed_pw');

SELECT 'U2: empty profile_name (should ERROR)' AS test;
INSERT INTO User VALUES (6102, '', 'hashed_pw');

SELECT 'U3: empty profile_password (should ERROR)' AS test;
INSERT INTO User VALUES (6103, 'bob', '');

SELECT 'U4: both empty (should ERROR)' AS test;
INSERT INTO User VALUES (6106, '', '');

SELECT 'U5: whitespace-only name (accepted: it is not an empty string)' AS test;
INSERT INTO User VALUES (6104, ' ', 'hashed_pw');

SELECT 'U6: NULL name (accepted: CHECK passes on NULL)' AS test;
INSERT INTO User VALUES (6105, NULL, 'hashed_pw');

-- ============================================================
-- RATES TABLE
-- ============================================================
SELECT '=== RATES TESTS ===' AS section;

SELECT 'R1: rating 5 (should succeed)' AS test;
INSERT INTO Rates VALUES (6005, 6001, 5, NOW());

SELECT 'R2: rating 0, lower boundary (should succeed)' AS test;
INSERT INTO Rates VALUES (6005, 6002, 0, NOW());

SELECT 'R3: rating 10, upper boundary (should succeed)' AS test;
INSERT INTO Rates VALUES (6005, 6003, 10, NOW());

SELECT 'R4: rating -1 (should ERROR)' AS test;
INSERT INTO Rates VALUES (6005, 6004, -1, NOW());

SELECT 'R5: rating 11 (should ERROR)' AS test;
INSERT INTO Rates VALUES (6005, 6005, 11, NOW());

SELECT 'R6: NULL rating (accepted: CHECK passes on NULL)' AS test;
INSERT INTO Rates VALUES (6005, 6006, NULL, NOW());

SELECT 'R7: same user rates same movie twice (should ERROR, primary key)' AS test;
INSERT INTO Rates VALUES (6005, 6001, 7, NOW());

-- ============================================================
-- RESULTS
-- ============================================================
SELECT 'EXPECTED users: 6005, 6101, 6104, 6105' AS check_users;
SELECT profile_id, profile_name, profile_password
FROM User WHERE profile_id BETWEEN 6000 AND 6999 ORDER BY profile_id;

SELECT 'EXPECTED rates: movies 6001 (5), 6002 (0), 6003 (10), 6006 (NULL)' AS check_rates;
SELECT profile_id, movie_id, rating
FROM Rates WHERE profile_id = 6005 ORDER BY movie_id;

-- ============================================================
-- CLEANUP
-- ============================================================
DELETE FROM Rates  WHERE profile_id = 6005;
DELETE FROM Movie  WHERE movie_id BETWEEN 6000 AND 6999;
DELETE FROM User   WHERE profile_id BETWEEN 6000 AND 6999;
DELETE FROM Studio WHERE studio_id = 6000;