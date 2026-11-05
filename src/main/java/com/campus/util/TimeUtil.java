package com.campus.util;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public final class TimeUtil {
    private static final DateTimeFormatter DATE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter DATE_TIME_FORMAT = DateTimeFormatter.ofPattern("MM月dd日 HH:mm");
    private static final DateTimeFormatter TIME_FORMAT = DateTimeFormatter.ofPattern("HH:mm");

    private TimeUtil() {
    }

    public static String date(ResultSet resultSet, String column) throws SQLException {
        LocalDate value = resultSet.getObject(column, LocalDate.class);
        return value == null ? "" : value.format(DATE_FORMAT);
    }

    public static String dateTime(ResultSet resultSet, String column) throws SQLException {
        LocalDateTime value = resultSet.getObject(column, LocalDateTime.class);
        return value == null ? "" : value.format(DATE_TIME_FORMAT);
    }

    public static String time(ResultSet resultSet, String column) throws SQLException {
        LocalDateTime value = resultSet.getObject(column, LocalDateTime.class);
        return value == null ? "" : value.format(TIME_FORMAT);
    }

    public static String date(LocalDate value) {
        return value == null ? "" : value.format(DATE_FORMAT);
    }
}
