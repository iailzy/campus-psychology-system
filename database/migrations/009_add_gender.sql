USE campus_psychology;

SET @gender_exists = (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'users'
      AND column_name = 'gender'
);

SET @gender_sql = IF(
    @gender_exists = 0,
    'ALTER TABLE users ADD COLUMN gender VARCHAR(20) NOT NULL DEFAULT ''PREFER_NOT_TO_SAY'' AFTER phone',
    'SELECT 1'
);

PREPARE gender_statement FROM @gender_sql;
EXECUTE gender_statement;
DEALLOCATE PREPARE gender_statement;

UPDATE users SET gender = 'FEMALE' WHERE username = 'student';
UPDATE users SET gender = 'MALE' WHERE username = 'student2';
UPDATE users SET gender = 'FEMALE' WHERE username = 'counselor';
UPDATE users SET gender = 'MALE' WHERE username = 'counselor2';
UPDATE users SET gender = 'FEMALE' WHERE username = 'counselor3';
UPDATE users SET gender = 'PREFER_NOT_TO_SAY' WHERE username = 'admin';
