package com.campus.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

class GenderUtilTest {
    @Test
    void normalizesUnknownGenderToPrivate() {
        assertEquals("PREFER_NOT_TO_SAY", GenderUtil.normalize(null));
        assertEquals("PREFER_NOT_TO_SAY", GenderUtil.normalize("unknown"));
        assertEquals("不愿透露", GenderUtil.label(null));
        assertFalse(GenderUtil.isValid("unknown"));
    }

    @Test
    void returnsReadableLabels() {
        assertEquals("女", GenderUtil.label("FEMALE"));
        assertEquals("男", GenderUtil.label("MALE"));
        assertEquals("非二元", GenderUtil.label("NON_BINARY"));
    }
}
