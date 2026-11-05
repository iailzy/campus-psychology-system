package com.campus.util;

import jakarta.servlet.http.HttpServletRequest;

public final class WebUtil {
    private WebUtil() {
    }

    public static String trim(String value) {
        return value == null ? "" : value.trim();
    }

    public static long longParam(HttpServletRequest request, String name) {
        String raw = trim(request.getParameter(name));
        try {
            return Long.parseLong(raw);
        } catch (NumberFormatException exception) {
            return -1;
        }
    }

    public static String safeRedirect(String value, String fallback) {
        if (value == null || value.isBlank() || !value.startsWith("/") || value.startsWith("//")) {
            return fallback;
        }
        return value;
    }
}
