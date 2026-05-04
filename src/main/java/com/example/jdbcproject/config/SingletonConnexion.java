package com.example.jdbcproject.config;

import com.mysql.cj.jdbc.Driver;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Loads JDBC settings once and obtains a new Connection per call (thread-safe usage).
 */
public final class SingletonConnexion {

    private static final Properties props = new Properties();

    static {
        try (InputStream is = SingletonConnexion.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is == null) {
                throw new IllegalStateException("db.properties not found on classpath");
            }
            props.load(is);
            DriverManager.registerDriver(new Driver());
        } catch (Exception e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private SingletonConnexion() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(
                props.getProperty("jdbc.url"),
                props.getProperty("jdbc.username"),
                props.getProperty("jdbc.password"));
    }
}
