USE campus_psychology;

SET @follow_up_exists = (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'assessments'
      AND column_name = 'follow_up_status'
);

SET @follow_up_sql = IF(
    @follow_up_exists = 0,
    'ALTER TABLE assessments
        ADD COLUMN follow_up_status VARCHAR(20) NOT NULL DEFAULT ''PENDING'' AFTER needs_follow_up,
        ADD COLUMN follow_up_note VARCHAR(600) NULL AFTER follow_up_status,
        ADD COLUMN assigned_counselor_id BIGINT NULL AFTER follow_up_note,
        ADD COLUMN updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP AFTER created_at,
        ADD CONSTRAINT fk_assessment_counselor FOREIGN KEY (assigned_counselor_id) REFERENCES users(id),
        ADD INDEX idx_assessment_followup (follow_up_status, created_at)',
    'SELECT 1'
);

PREPARE follow_up_statement FROM @follow_up_sql;
EXECUTE follow_up_statement;
DEALLOCATE PREPARE follow_up_statement;
