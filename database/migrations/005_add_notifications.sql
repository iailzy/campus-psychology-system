USE campus_psychology;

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
