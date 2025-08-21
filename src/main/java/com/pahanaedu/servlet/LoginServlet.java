package main.java.com.pahanaedu.servlet;

import main.java.com.pahanaedu.util.DatabaseUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * LoginServlet handles user authentication for Pahana Edu Bookshop
 * Simple but functional implementation for assignment requirementso88mmnkk
 */
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /**
     * Handle GET requests - redirect to login page
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect GET requests to login page
        response.sendRedirect("login.jsp");
    }

    /**
     * Handle POST requests - process login form submission
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Get form parameters
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // Basic validation
        if (username == null || password == null ||
                username.trim().isEmpty() || password.trim().isEmpty()) {

            // Set error message and forward back to login page
            request.setAttribute("errorMessage", "Please enter both username and password!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // Trim whitespace
        username = username.trim();
        password = password.trim();

        // Authenticate user against database
        if (authenticateUser(username, password)) {
            // Login successful - create session and redirect to dashboard
            createUserSession(request, username);
            response.sendRedirect("dashboard.jsp");
        } else {
            // Login failed - show error message
            request.setAttribute("errorMessage", "Invalid username or password! Please try again.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    /**
     * Authenticate user against database
     * @param username User's username
     * @param password User's password
     * @return true if authentication successful, false otherwise
     */
    private boolean authenticateUser(String username, String password) {
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;

        try {
            // Get database connection
            connection = DatabaseUtil.getConnection();

            if (connection == null) {
                System.err.println("Failed to get database connection!");
                return false;
            }

            // Prepare SQL query to check user credentials
            String sql = "SELECT user_id, username, full_name, role FROM users WHERE username = ? AND password = ?";
            statement = connection.prepareStatement(sql);
            statement.setString(1, username);
            statement.setString(2, password);

            // Execute query
            resultSet = statement.executeQuery();

            // Check if user found
            if (resultSet.next()) {
                // User authenticated successfully
                String fullName = resultSet.getString("full_name");
                String role = resultSet.getString("role");

                System.out.println("User authenticated successfully:");
                System.out.println("Username: " + username);
                System.out.println("Full Name: " + fullName);
                System.out.println("Role: " + role);

                return true;
            } else {
                // No matching user found
                System.out.println("Authentication failed for username: " + username);
                return false;
            }

        } catch (SQLException e) {
            System.err.println("Database error during authentication:");
            e.printStackTrace();
            return false;
        } finally {
            // Close database resources
            try {
                if (resultSet != null) resultSet.close();
                if (statement != null) statement.close();
                if (connection != null) connection.close();
            } catch (SQLException e) {
                System.err.println("Error closing database resources:");
                e.printStackTrace();
            }
        }
    }

    /**
     * Create user session after successful login
     * @param request HTTP request
     * @param username Authenticated username
     */
    private void createUserSession(HttpServletRequest request, String username) {
        HttpSession session = request.getSession();

        // Set session attributes
        session.setAttribute("username", username);
        session.setAttribute("isLoggedIn", true);
        session.setAttribute("loginTime", System.currentTimeMillis());

        // Set session timeout (30 minutes)
        session.setMaxInactiveInterval(30 * 60);

        System.out.println("Session created for user: " + username);
    }

    /**
     * Get servlet information
     */
    @Override
    public String getServletInfo() {
        return "LoginServlet - Handles user authentication for Pahana Edu Bookshop";
    }
}