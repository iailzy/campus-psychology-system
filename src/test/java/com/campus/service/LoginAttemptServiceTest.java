package com.campus.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class LoginAttemptServiceTest {
    @Test
    void blocksAfterFiveFailuresAndResets() {
        LoginAttemptService service = new LoginAttemptService();
        String key = "unit-test-user|127.0.0.1";

        for (int index = 0; index < 5; index++) {
            service.recordFailure(key);
        }
        assertTrue(service.isBlocked(key));

        service.reset(key);
        assertFalse(service.isBlocked(key));
    }
}
