USE campus_psychology;

SET @fk_exists = (
    SELECT COUNT(*)
    FROM information_schema.referential_constraints
    WHERE constraint_schema = DATABASE()
      AND table_name = 'assessments'
      AND constraint_name = 'fk_assessment_counselor'
);

SET @drop_sql = IF(
    @fk_exists > 0,
    'ALTER TABLE assessments DROP FOREIGN KEY fk_assessment_counselor',
    'SELECT 1'
);

PREPARE drop_statement FROM @drop_sql;
EXECUTE drop_statement;
DEALLOCATE PREPARE drop_statement;

ALTER TABLE assessments
    ADD CONSTRAINT fk_assessment_counselor
        FOREIGN KEY (assigned_counselor_id) REFERENCES users(id) ON DELETE SET NULL;
