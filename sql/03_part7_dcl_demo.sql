-- =====================================================================
--  PART 7 - DCL demo (Data Control Language)
--  Needs an account that may create users (e.g. root in Workbench).
-- =====================================================================
USE library_db;

-- ##Q 7.2 | DCL - create a read-only user, grant, inspect, revoke, drop
CREATE USER IF NOT EXISTS 'library_reader'@'localhost' IDENTIFIED BY 'Reader#2026';
GRANT SELECT ON library_db.* TO 'library_reader'@'localhost';
SHOW GRANTS FOR 'library_reader'@'localhost';
REVOKE SELECT ON library_db.* FROM 'library_reader'@'localhost';
DROP USER 'library_reader'@'localhost';
