package com.campus.util;

import java.util.Set;

public final class GenderUtil {
    public static final String DEFAULT_GENDER = "PREFER_NOT_TO_SAY";
    private static final Set<String> ALLOWED = Set.of(
            "FEMALE", "MALE", "NON_BINARY", DEFAULT_GENDER
    );

    private GenderUtil() {
    }

    public static boolean isValid(String gender) {
        return gender != null && ALLOWED.contains(gender);
    }

    public static String normalize(String gender) {
        return isValid(gender) ? gender : DEFAULT_GENDER;
    }

    public static String label(String gender) {
        return switch (normalize(gender)) {
            case "FEMALE" -> "女";
            case "MALE" -> "男";
            case "NON_BINARY" -> "非二元";
            default -> "不愿透露";
        };
    }
}
