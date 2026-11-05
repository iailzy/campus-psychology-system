package com.campus.util;

import java.io.InputStream;
import java.io.StringReader;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public final class DBUtil {
    private static final String DRIVER;
    private static final String URL;
    private static final String USER;
    private static final String PASSWORD;

    static {
        Properties properties = new Properties();
        try (InputStream input = DBUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (input == null) {
                throw new IllegalStateException("db.properties not found");
            }
            properties.load(input);
            loadLocalOverride(properties);

            DRIVER = properties.getProperty("jdbc.driver", "com.mysql.cj.jdbc.Driver");
            URL = readOverride("DB_URL", properties.getProperty("jdbc.url"));
            USER = readOverride("DB_USER", properties.getProperty("jdbc.username"));
            PASSWORD = readOverride("DB_PASSWORD", properties.getProperty("jdbc.password"));
            Class.forName(DRIVER);
        } catch (Exception exception) {
            throw new ExceptionInInitializerError("Failed to initialize database: " + exception.getMessage());
        }
    }

    private DBUtil() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    private static String readOverride(String environmentName, String fallback) {
        String value = System.getenv(environmentName);
        return value == null || value.isBlank() ? fallback : value;
    }

    private static void loadLocalOverride(Properties properties) throws Exception {
        String configuredPath = System.getenv("APP_DB_CONFIG");
        Path path = configuredPath == null || configuredPath.isBlank()
                ? Path.of(System.getProperty("user.home"), ".campus-psychology", "db.properties")
                : Path.of(configuredPath);
        if (Files.isRegularFile(path)) {
            String content = Files.readString(path, StandardCharsets.UTF_8);
            if (!content.isEmpty() && content.charAt(0) == '\uFEFF') {
                content = content.substring(1);
            }
            properties.load(new StringReader(content));
        }
    }
}
