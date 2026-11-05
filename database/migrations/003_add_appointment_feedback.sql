USE campus_psychology;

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
