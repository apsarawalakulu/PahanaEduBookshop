package main.java.com.pahanaedu.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Database Utility Class for Pahana Edu Bookshop
 * Handles MySQL database connections using Laragon default settings
 * Simple but functional for assignment requirements
 */
public class DatabaseUtil {

    // Database connection parameters for Laragon setup
    private static final String DB_URL = "jdbc:mysql://localhost:3306/pahana_edu_bookshop";
    private static final String DB_USERNAME = "root";
    private static final String DB_PASSWORD = ""; // Empty password for Laragon default
    private static final String DB_DRIVER = "com.mysql.cj.jdbc.Driver";

    /**
     * Get database connection
     * @return Connection object or null if failed
     */
    public static Connection getConnection() {
        Connection connection = null;
        try {
            // Load MySQL JDBC driver
            Class.forName(DB_DRIVER);

            // Create connection
            connection = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD);

            System.out.println("Database connection successful!");

        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found!");
            System.err.println("Make sure mysql-connector-j-9.4.0.jar is in your classpath");
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Database connection failed!");
            System.err.println("Check if MySQL is running in Laragon");
            System.err.println("Check if database 'pahana_edu_bookshop' exists");
            e.printStackTrace();
        }

        return connection;
    }

    /**
     * Close database connection safely
     * @param connection Connection to close
     */
    public static void closeConnection(Connection connection) {
        if (connection != null) {
            try {
                connection.close();
                System.out.println("Database connection closed successfully!");
            } catch (SQLException e) {
                System.err.println("Error closing database connection!");
                e.printStackTrace();
            }
        }
    }

    /**
     * Test database connection
     * @return true if connection successful, false otherwise
     */
    public static boolean testConnection() {
        Connection connection = getConnection();
        if (connection != null) {
            closeConnection(connection);
            return true;
        }
        return false;
    }

    /**
     * Get database information
     * @return String with database details
     */
    public static String getDatabaseInfo() {
        return "Database: " + DB_URL + "\nUsername: " + DB_USERNAME + "\nPassword: " + (DB_PASSWORD.isEmpty() ? "[EMPTY]" : "[SET]");
    }
}