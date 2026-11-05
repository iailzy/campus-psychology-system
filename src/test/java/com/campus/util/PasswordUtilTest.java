package com.campus.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PasswordUtilTest {
    @Test
    void hashesAndVerifiesPassword() {
        String hash = PasswordUtil.hash("Campus@123");

        assertTrue(PasswordUtil.matches("Campus@123", hash));
        assertFalse(PasswordUtil.matches("wrong-password", hash));
        assertFalse(PasswordUtil.matches("Campus@123", "invalid-hash"));
    }
}
