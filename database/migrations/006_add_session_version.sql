USE campus_psychology;

SET @session_version_exists = (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'users'
      AND column_name = 'session_version'
);

SET @session_version_sql = IF(
    @session_version_exists = 0,
    'ALTER TABLE users ADD COLUMN session_version INT NOT NULL DEFAULT 0 AFTER status',
    'SELECT 1'
);

PREPARE session_version_statement FROM @session_version_sql;
EXECUTE session_version_statement;
DEALLOCATE PREPARE session_version_statement;
