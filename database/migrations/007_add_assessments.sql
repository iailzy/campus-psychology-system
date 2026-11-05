USE campus_psychology;

CREATE TABLE IF NOT EXISTS assessments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    student_id BIGINT NOT NULL,
    type VARCHAR(20) NOT NULL,
    score INT NOT NULL,
    risk_level VARCHAR(20) NOT NULL,
    needs_follow_up TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_assessment_student FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_assessment_student (student_id, created_at),
    INDEX idx_assessment_risk (risk_level, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS assessment_answers (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    assessment_id BIGINT NOT NULL,
    question_no INT NOT NULL,
    score TINYINT NOT NULL,
    CONSTRAINT fk_answer_assessment FOREIGN KEY (assessment_id) REFERENCES assessments(id) ON DELETE CASCADE,
    UNIQUE KEY uk_assessment_question (assessment_id, question_no)
) ENGINE=InnoDB;
