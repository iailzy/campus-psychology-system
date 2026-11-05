CREATE DATABASE IF NOT EXISTS campus_psychology
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE campus_psychology;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    real_name VARCHAR(50) NOT NULL,
    role ENUM('STUDENT', 'COUNSELOR', 'ADMIN') NOT NULL,
    student_no VARCHAR(30) NULL UNIQUE,
    college VARCHAR(100) NULL,
    phone VARCHAR(30) NULL,
    gender VARCHAR(20) NOT NULL DEFAULT 'PREFER_NOT_TO_SAY',
    bio VARCHAR(500) NULL,
    status ENUM('ACTIVE', 'DISABLED') NOT NULL DEFAULT 'ACTIVE',
    session_version INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS counselor_profiles (
    user_id BIGINT PRIMARY KEY,
    title VARCHAR(80) NOT NULL,
    specialties VARCHAR(255) NOT NULL,
    introduction VARCHAR(600) NOT NULL,
    office VARCHAR(120) NOT NULL,
    experience_years INT NOT NULL DEFAULT 1,
    avatar_tone VARCHAR(20) NOT NULL DEFAULT 'sage',
    available_weekdays VARCHAR(50) NOT NULL DEFAULT '周一至周五',
    CONSTRAINT fk_profile_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    student_id BIGINT NOT NULL,
    counselor_id BIGINT NOT NULL,
    appointment_date DATE NOT NULL,
    time_slot VARCHAR(20) NOT NULL,
    reason VARCHAR(600) NOT NULL,
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    review_note VARCHAR(500) NULL,
    reviewed_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_appointment_student FOREIGN KEY (student_id) REFERENCES users(id),
    CONSTRAINT fk_appointment_counselor FOREIGN KEY (counselor_id) REFERENCES users(id),
    INDEX idx_appointment_counselor_date (counselor_id, appointment_date, time_slot),
    INDEX idx_appointment_student (student_id, status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS counseling_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    appointment_id BIGINT NOT NULL UNIQUE,
    student_id BIGINT NOT NULL,
    counselor_id BIGINT NOT NULL,
    summary VARCHAR(1200) NOT NULL,
    assessment VARCHAR(1200) NULL,
    suggestion VARCHAR(1200) NULL,
    follow_up VARCHAR(600) NULL,
    visible_to_student TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_record_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    CONSTRAINT fk_record_student FOREIGN KEY (student_id) REFERENCES users(id),
    CONSTRAINT fk_record_counselor FOREIGN KEY (counselor_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointment_feedback (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    appointment_id BIGINT NOT NULL UNIQUE,
    student_id BIGINT NOT NULL,
    counselor_id BIGINT NOT NULL,
    rating TINYINT NOT NULL,
    comment VARCHAR(1000) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_feedback_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    CONSTRAINT fk_feedback_student FOREIGN KEY (student_id) REFERENCES users(id),
    CONSTRAINT fk_feedback_counselor FOREIGN KEY (counselor_id) REFERENCES users(id),
    CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5),
    INDEX idx_feedback_counselor (counselor_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notifications (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    type VARCHAR(30) NOT NULL,
    title VARCHAR(120) NOT NULL,
    content VARCHAR(400) NOT NULL,
    link VARCHAR(255) NULL,
    read_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_notification_user_read (user_id, read_at, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS assessments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    student_id BIGINT NOT NULL,
    type VARCHAR(20) NOT NULL,
    score INT NOT NULL,
    risk_level VARCHAR(20) NOT NULL,
    needs_follow_up TINYINT(1) NOT NULL DEFAULT 0,
    follow_up_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    follow_up_note VARCHAR(600) NULL,
    assigned_counselor_id BIGINT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_assessment_student FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_assessment_counselor FOREIGN KEY (assigned_counselor_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_assessment_student (student_id, created_at),
    INDEX idx_assessment_risk (risk_level, follow_up_status, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS assessment_answers (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    assessment_id BIGINT NOT NULL,
    question_no INT NOT NULL,
    score TINYINT NOT NULL,
    CONSTRAINT fk_answer_assessment FOREIGN KEY (assessment_id) REFERENCES assessments(id) ON DELETE CASCADE,
    UNIQUE KEY uk_assessment_question (assessment_id, question_no)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tree_hole_posts (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    content VARCHAR(1500) NOT NULL,
    mood VARCHAR(20) NOT NULL DEFAULT '平静',
    status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    support_count INT NOT NULL DEFAULT 0,
    moderated_by BIGINT NULL,
    moderated_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_post_moderator FOREIGN KEY (moderated_by) REFERENCES users(id),
    INDEX idx_post_status_created (status, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tree_hole_replies (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    post_id BIGINT NOT NULL,
    counselor_id BIGINT NOT NULL,
    content VARCHAR(1000) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reply_post FOREIGN KEY (post_id) REFERENCES tree_hole_posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_reply_counselor FOREIGN KEY (counselor_id) REFERENCES users(id)
) ENGINE=InnoDB;

INSERT IGNORE INTO users (username, password_hash, real_name, role, student_no, college, phone)
VALUES
    ('student', '$2a$10$.cYiM/3zjfUEqDLGqMDL1uRZQDqqFW0PimabXJkNf4Et3F6.LZBby', '李雨桐', 'STUDENT', '2026001001', '信息工程学院', '13800000001'),
    ('student2', '$2a$10$.cYiM/3zjfUEqDLGqMDL1uRZQDqqFW0PimabXJkNf4Et3F6.LZBby', '王浩然', 'STUDENT', '2026001002', '人文与传播学院', '13800000002'),
    ('counselor', '$2a$10$TxalmL80ORNhZZp7.qbqs.qSTlaRpDUNP5PqDugtaVDPooqTRBJHq', '林知夏', 'COUNSELOR', NULL, '学生心理健康中心', '0571-88010001'),
    ('counselor2', '$2a$10$TxalmL80ORNhZZp7.qbqs.qSTlaRpDUNP5PqDugtaVDPooqTRBJHq', '陈屿', 'COUNSELOR', NULL, '学生心理健康中心', '0571-88010002'),
    ('counselor3', '$2a$10$TxalmL80ORNhZZp7.qbqs.qSTlaRpDUNP5PqDugtaVDPooqTRBJHq', '苏禾', 'COUNSELOR', NULL, '学生心理健康中心', '0571-88010003'),
    ('admin', '$2a$10$P5/iTczTsWx4uai7jH6DeuzPV6Li/5nIUISWPbItueCzY6fSkvJs2', '系统管理员', 'ADMIN', NULL, '党委学生工作部', '0571-88010000');

UPDATE users SET bio = '在忙碌的学习里，也在练习更温柔地理解自己。'
WHERE username = 'student' AND (bio IS NULL OR bio = '');

UPDATE users SET gender = 'FEMALE' WHERE username = 'student';
UPDATE users SET gender = 'MALE' WHERE username = 'student2';
UPDATE users SET gender = 'FEMALE' WHERE username = 'counselor';
UPDATE users SET gender = 'MALE' WHERE username = 'counselor2';
UPDATE users SET gender = 'FEMALE' WHERE username = 'counselor3';
UPDATE users SET gender = 'PREFER_NOT_TO_SAY' WHERE username = 'admin';

UPDATE users SET bio = '愿意陪你在情绪与关系里，慢慢找到属于自己的节奏。'
WHERE username = 'counselor' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '关注压力背后的需要，和你一起找到可持续的生活秩序。'
WHERE username = 'counselor2' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '以温和和尊重，陪你练习更自在的表达与边界。'
WHERE username = 'counselor3' AND (bio IS NULL OR bio = '');

UPDATE users SET bio = '守护校园心理服务的安全、隐私与可及性。'
WHERE username = 'admin' AND (bio IS NULL OR bio = '');

INSERT IGNORE INTO counselor_profiles
    (user_id, title, specialties, introduction, office, experience_years, avatar_tone, available_weekdays)
SELECT id, '国家二级心理咨询师', '情绪压力 · 人际关系 · 自我成长',
       '相信每一次认真倾听，都能让人更靠近真实的自己。擅长陪伴来访者梳理情绪、关系与成长议题。',
       '心理健康中心 302', 9, 'sage', '周一 / 周三 / 周五'
FROM users WHERE username = 'counselor';

INSERT IGNORE INTO counselor_profiles
    (user_id, title, specialties, introduction, office, experience_years, avatar_tone, available_weekdays)
SELECT id, '心理健康中心咨询师', '学业压力 · 睡眠困扰 · 生涯发展',
       '关注压力背后的需要，和你一起找到可持续的学习节奏与生活秩序。',
       '心理健康中心 305', 7, 'apricot', '周二 / 周四 / 周五'
FROM users WHERE username = 'counselor2';

INSERT IGNORE INTO counselor_profiles
    (user_id, title, specialties, introduction, office, experience_years, avatar_tone, available_weekdays)
SELECT id, '心理健康中心咨询师', '亲密关系 · 家庭沟通 · 情绪调节',
       '以温和、尊重的方式陪你看见关系中的感受，练习更自在的表达与边界。',
       '心理健康中心 308', 5, 'sky', '周一 / 周二 / 周四'
FROM users WHERE username = 'counselor3';

INSERT INTO appointments (student_id, counselor_id, appointment_date, time_slot, reason, status, review_note, reviewed_at)
SELECT s.id, c.id, CURDATE() + INTERVAL 2 DAY, '14:00', '最近课程任务比较集中，晚上容易反复思考白天的事情，希望学习一些调节焦虑的方法。',
       'APPROVED', '已为你预留时间，请提前五分钟到达。', NOW()
FROM users s, users c
WHERE s.username = 'student' AND c.username = 'counselor'
  AND NOT EXISTS (
      SELECT 1 FROM appointments a
      WHERE a.student_id = s.id AND a.counselor_id = c.id AND a.appointment_date = CURDATE() + INTERVAL 2 DAY AND a.time_slot = '14:00'
  );

INSERT INTO appointments (student_id, counselor_id, appointment_date, time_slot, reason, status)
SELECT s.id, c.id, CURDATE() + INTERVAL 4 DAY, '10:30', '最近准备竞赛时很难集中注意力，也常常担心自己做得不够好。',
       'PENDING'
FROM users s, users c
WHERE s.username = 'student' AND c.username = 'counselor2'
  AND NOT EXISTS (
      SELECT 1 FROM appointments a
      WHERE a.student_id = s.id AND a.counselor_id = c.id AND a.appointment_date = CURDATE() + INTERVAL 4 DAY AND a.time_slot = '10:30'
  );

INSERT INTO appointments (student_id, counselor_id, appointment_date, time_slot, reason, status, review_note, reviewed_at)
SELECT s.id, c.id, CURDATE() - INTERVAL 7 DAY, '15:30', '想聊聊与室友相处中的一些困扰，以及如何表达自己的需要。',
       'COMPLETED', '首次访谈已完成，后续可按需继续预约。', NOW()
FROM users s, users c
WHERE s.username = 'student' AND c.username = 'counselor3'
  AND NOT EXISTS (
      SELECT 1 FROM appointments a
      WHERE a.student_id = s.id AND a.counselor_id = c.id AND a.appointment_date = CURDATE() - INTERVAL 7 DAY AND a.time_slot = '15:30'
  );

INSERT INTO appointments (student_id, counselor_id, appointment_date, time_slot, reason, status)
SELECT s.id, c.id, CURDATE() + INTERVAL 1 DAY, '09:00', '最近睡眠不太规律，希望了解一些调整作息的方法。',
       'PENDING'
FROM users s, users c
WHERE s.username = 'student2' AND c.username = 'counselor'
  AND NOT EXISTS (
      SELECT 1 FROM appointments a
      WHERE a.student_id = s.id AND a.counselor_id = c.id AND a.appointment_date = CURDATE() + INTERVAL 1 DAY AND a.time_slot = '09:00'
  );

INSERT INTO counseling_records (appointment_id, student_id, counselor_id, summary, assessment, suggestion, follow_up, visible_to_student)
SELECT a.id, a.student_id, a.counselor_id,
       '来访者围绕宿舍关系与自我表达展开叙述。能够清晰觉察自己在冲突中的紧张与回避，并主动寻求新的沟通方式。',
       '当前情绪状态总体稳定，主要表现为人际沟通中的表达困难与轻度压力反应。',
       '尝试使用“我感受到……我需要……”的表达方式；在情绪升高时先进行三次缓慢呼吸，再决定是否继续沟通。',
       '两周后可回访一次，观察新的沟通方式带来的变化。',
       1
FROM appointments a
JOIN users s ON s.id = a.student_id
JOIN users c ON c.id = a.counselor_id
WHERE s.username = 'student' AND c.username = 'counselor3' AND a.status = 'COMPLETED'
  AND NOT EXISTS (SELECT 1 FROM counseling_records r WHERE r.appointment_id = a.id)
LIMIT 1;

INSERT INTO tree_hole_posts (content, mood, status, support_count, moderated_by, moderated_at)
SELECT '最近总觉得大家都在向前跑，只有我停在原地。明明知道比较没有意义，却还是会因为别人的进度感到慌。',
       '焦虑', 'APPROVED', 28, u.id, NOW()
FROM users u WHERE u.username = 'admin'
  AND NOT EXISTS (SELECT 1 FROM tree_hole_posts WHERE content LIKE '最近总觉得大家都在向前跑%');

INSERT INTO tree_hole_posts (content, mood, status, support_count, moderated_by, moderated_at)
SELECT '今天一个人去食堂吃了饭，回来时看见操场边的晚霞，忽然觉得一个人也没有那么糟。想把这一点点轻松分享给看到的你。',
       '平静', 'APPROVED', 41, u.id, NOW()
FROM users u WHERE u.username = 'admin'
  AND NOT EXISTS (SELECT 1 FROM tree_hole_posts WHERE content LIKE '今天一个人去食堂吃了饭%');

INSERT INTO tree_hole_posts (content, mood, status, support_count, moderated_by, moderated_at)
SELECT '很想念高中的朋友。到了大学认识了很多新同学，但好像还没有真正能说心里话的人。',
       '孤单', 'APPROVED', 17, u.id, NOW()
FROM users u WHERE u.username = 'admin'
  AND NOT EXISTS (SELECT 1 FROM tree_hole_posts WHERE content LIKE '很想念高中的朋友%');

INSERT INTO tree_hole_posts (content, mood, status)
SELECT '最近状态还可以，只是偶尔会在深夜想起一些以前的事情。想找个地方轻轻放下。',
       '低落', 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM tree_hole_posts WHERE content LIKE '最近状态还可以%');

INSERT INTO tree_hole_replies (post_id, counselor_id, content)
SELECT p.id, c.id, '看见你愿意把这些感受写下来，本身就很勇敢。比较带来的慌张并不说明你不够好，试着把目光收回一点，关注今天可以完成的一件小事。'
FROM tree_hole_posts p, users c
WHERE p.content LIKE '最近总觉得大家都在向前跑%' AND c.username = 'counselor'
  AND NOT EXISTS (SELECT 1 FROM tree_hole_replies r WHERE r.post_id = p.id AND r.counselor_id = c.id);

INSERT INTO tree_hole_replies (post_id, counselor_id, content)
SELECT p.id, c.id, '谢谢你分享这份轻松。晚霞和你认真生活的样子，都值得被好好记住。'
FROM tree_hole_posts p, users c
WHERE p.content LIKE '今天一个人去食堂吃了饭%' AND c.username = 'counselor3'
  AND NOT EXISTS (SELECT 1 FROM tree_hole_replies r WHERE r.post_id = p.id AND r.counselor_id = c.id);

INSERT INTO notifications (user_id, type, title, content, link)
SELECT id, 'APPOINTMENT', '新的预约申请', '有一条预约正在等待你的审核。', '/counselor/appointments'
FROM users WHERE username = 'counselor'
  AND NOT EXISTS (
      SELECT 1 FROM notifications n WHERE n.user_id = users.id AND n.type = 'APPOINTMENT'
  );

INSERT INTO notifications (user_id, type, title, content, link)
SELECT id, 'REVIEW', '预约已确认', '你近期的咨询预约已由咨询师确认，请提前安排时间。', '/student/appointments'
FROM users WHERE username = 'student'
  AND NOT EXISTS (
      SELECT 1 FROM notifications n WHERE n.user_id = users.id AND n.type = 'REVIEW'
  );

INSERT INTO notifications (user_id, type, title, content, link)
SELECT id, 'TREEHOLE', '新的树洞内容待审核', '匿名树洞中有一条新内容等待安全审核。', '/admin/treehole'
FROM users WHERE username = 'admin'
  AND NOT EXISTS (
      SELECT 1 FROM notifications n WHERE n.user_id = users.id AND n.type = 'TREEHOLE'
  );
