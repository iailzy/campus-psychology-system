USE campus_psychology;

SET @bio_column_exists = (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'users'
      AND column_name = 'bio'
);

SET @bio_migration_sql = IF(
    @bio_column_exists = 0,
    'ALTER TABLE users ADD COLUMN bio VARCHAR(500) NULL AFTER phone',
    'SELECT 1'
);

PREPARE bio_migration_statement FROM @bio_migration_sql;
EXECUTE bio_migration_statement;
DEALLOCATE PREPARE bio_migration_statement;

UPDATE users SET bio = '在忙碌的学习里，也在练习更温柔地理解自己。'
WHERE username = 'student' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '愿意陪你在情绪与关系里，慢慢找到属于自己的节奏。'
WHERE username = 'counselor' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '关注压力背后的需要，和你一起找到可持续的生活秩序。'
WHERE username = 'counselor2' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '以温和和尊重，陪你练习更自在的表达与边界。'
WHERE username = 'counselor3' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '守护校园心理服务的安全、隐私与可及性。'
WHERE username = 'admin' AND (bio IS NULL OR bio = '');
