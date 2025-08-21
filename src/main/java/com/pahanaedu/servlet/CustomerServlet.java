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
 * CustomerServlet handles all customer management operations (CRUD)
 * - Add new customers
 * - Edit existing customers
 * - Delete customers
 * - View customer details
 */
@WebServlet("/CustomerServlet")
public class CustomerServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if user is logged in
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");

        if (username == null) {
            response.sendRedirect("login.jsp?error=Please login first");
            return;
        }

        String action = request.getParameter("action");

        try {
            switch (action) {
                case "add":
                    addCustomer(request, response);
                    break;
                case "edit":
                    editCustomer(request, response);
                    break;
                default:
                    response.sendRedirect("customers.jsp?error=Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("customers.jsp?error=Operation failed: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if user is logged in
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");

        if (username == null) {
            response.sendRedirect("login.jsp?error=Please login first");
            return;
        }

        String action = request.getParameter("action");

        try {
            switch (action) {
                case "delete":
                    deleteCustomer(request, response);
                    break;
                case "view":
                    viewCustomer(request, response);
                    break;
                default:
                    response.sendRedirect("customers.jsp?error=Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("customers.jsp?error=Operation failed: " + e.getMessage());
        }
    }

    /**
     * Add a new customer
     */
    private void addCustomer(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        // Get form parameters
        String customerName = request.getParameter("customer_name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // Server-side validation
        if (customerName == null || customerName.trim().isEmpty() || customerName.trim().length() < 2) {
            response.sendRedirect("add-customer.jsp?error=Customer name must be at least 2 characters long");
            return;
        }

        // Clean fields
        customerName = customerName.trim();
        email = (email != null && !email.trim().isEmpty()) ? email.trim() : null;
        phone = (phone != null && !phone.trim().isEmpty()) ? phone.trim() : null;
        address = (address != null && !address.trim().isEmpty()) ? address.trim() : null;

        // Validate email format if provided
        if (email != null && !email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            response.sendRedirect("add-customer.jsp?error=Invalid email format");
            return;
        }

        // Validate phone format if provided
        if (phone != null && !phone.matches("^[0-9+\\-\\s()]{7,15}$")) {
            response.sendRedirect("add-customer.jsp?error=Invalid phone number format");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseUtil.getConnection();

            // Check if customer with same name already exists
            pstmt = conn.prepareStatement("SELECT COUNT(*) FROM customers WHERE customer_name = ?");
            pstmt.setString(1, customerName);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next() && rs.getInt(1) > 0) {
                rs.close();
                pstmt.close();
                response.sendRedirect("add-customer.jsp?error=Customer with this name already exists");
                return;
            }
            rs.close();
            pstmt.close();

            // Insert new customer
            String sql = "INSERT INTO customers (customer_name, email, phone, address) VALUES (?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, customerName);
            pstmt.setString(2, email);
            pstmt.setString(3, phone);
            pstmt.setString(4, address);

            int rowsAffected = pstmt.executeUpdate();

            if (rowsAffected > 0) {
                System.out.println("Customer added successfully: " + customerName);
                response.sendRedirect("customers.jsp?message=Customer '" + customerName + "' added successfully!");
            } else {
                response.sendRedirect("add-customer.jsp?error=Failed to add customer. Please try again.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Database error adding customer: " + e.getMessage());
            response.sendRedirect("add-customer.jsp?error=Database error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    /**
     * Edit an existing customer
     */
    private void editCustomer(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        String idStr = request.getParameter("id");

        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("customers.jsp?error=Customer ID is required");
            return;
        }

        int customerId;
        try {
            customerId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("customers.jsp?error=Invalid customer ID");
            return;
        }

        // Get form parameters
        String customerName = request.getParameter("customer_name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // Server-side validation
        if (customerName == null || customerName.trim().isEmpty() || customerName.trim().length() < 2) {
            response.sendRedirect("edit-customer.jsp?id=" + customerId + "&error=Customer name must be at least 2 characters long");
            return;
        }

        // Clean fields
        customerName = customerName.trim();
        email = (email != null && !email.trim().isEmpty()) ? email.trim() : null;
        phone = (phone != null && !phone.trim().isEmpty()) ? phone.trim() : null;
        address = (address != null && !address.trim().isEmpty()) ? address.trim() : null;

        // Validate email format if provided
        if (email != null && !email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            response.sendRedirect("edit-customer.jsp?id=" + customerId + "&error=Invalid email format");
            return;
        }

        // Validate phone format if provided
        if (phone != null && !phone.matches("^[0-9+\\-\\s()]{7,15}$")) {
            response.sendRedirect("edit-customer.jsp?id=" + customerId + "&error=Invalid phone number format");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseUtil.getConnection();

            // Check if customer exists
            pstmt = conn.prepareStatement("SELECT COUNT(*) FROM customers WHERE customer_id = ?");
            pstmt.setInt(1, customerId);
            ResultSet rs = pstmt.executeQuery();

            if (!rs.next() || rs.getInt(1) == 0) {
                rs.close();
                pstmt.close();
                response.sendRedirect("customers.jsp?error=Customer not found");
                return;
            }
            rs.close();
            pstmt.close();

            // Update customer
            String sql = "UPDATE customers SET customer_name = ?, email = ?, phone = ?, address = ? WHERE customer_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, customerName);
            pstmt.setString(2, email);
            pstmt.setString(3, phone);
            pstmt.setString(4, address);
            pstmt.setInt(5, customerId);

            int rowsAffected = pstmt.executeUpdate();

            if (rowsAffected > 0) {
                System.out.println("Customer updated successfully: " + customerName);
                response.sendRedirect("customers.jsp?message=Customer '" + customerName + "' updated successfully!");
            } else {
                response.sendRedirect("edit-customer.jsp?id=" + customerId + "&error=Failed to update customer. Please try again.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Database error updating customer: " + e.getMessage());
            response.sendRedirect("edit-customer.jsp?id=" + customerId + "&error=Database error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    /**
     * Delete a customer
     */
    private void deleteCustomer(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        String idStr = request.getParameter("id");

        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("customers.jsp?error=Customer ID is required");
            return;
        }

        int customerId;
        try {
            customerId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("customers.jsp?error=Invalid customer ID");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseUtil.getConnection();

            // Get customer name before deletion for message
            pstmt = conn.prepareStatement("SELECT customer_name FROM customers WHERE customer_id = ?");
            pstmt.setInt(1, customerId);
            ResultSet rs = pstmt.executeQuery();

            String customerName = "Unknown";
            if (rs.next()) {
                customerName = rs.getString("customer_name");
            } else {
                rs.close();
                pstmt.close();
                response.sendRedirect("customers.jsp?error=Customer not found");
                return;
            }
            rs.close();
            pstmt.close();

            // Check if customer has any bills (optional safety check)
            pstmt = conn.prepareStatement("SELECT COUNT(*) FROM bills WHERE customer_id = ?");
            pstmt.setInt(1, customerId);
            rs = pstmt.executeQuery();

            int billCount = 0;
            if (rs.next()) {
                billCount = rs.getInt(1);
            }
            rs.close();
            pstmt.close();

            if (billCount > 0) {
                response.sendRedirect("customers.jsp?error=Cannot delete customer '" + customerName + "' because they have " + billCount + " bill(s) in the system");
                return;
            }

            // Delete customer
            pstmt = conn.prepareStatement("DELETE FROM customers WHERE customer_id = ?");
            pstmt.setInt(1, customerId);

            int rowsAffected = pstmt.executeUpdate();

            if (rowsAffected > 0) {
                System.out.println("Customer deleted successfully: " + customerName + " (ID: " + customerId + ")");
                response.sendRedirect("customers.jsp?message=Customer '" + customerName + "' deleted successfully!");
            } else {
                response.sendRedirect("customers.jsp?error=Failed to delete customer. Please try again.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Database error deleting customer: " + e.getMessage());
            response.sendRedirect("customers.jsp?error=Database error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    /**
     * View customer details
     */
    private void viewCustomer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String idStr = request.getParameter("id");

        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("customers.jsp?error=Customer ID is required");
            return;
        }

        try {
            int customerId = Integer.parseInt(idStr);
            response.sendRedirect("view-customer.jsp?id=" + customerId);
        } catch (NumberFormatException e) {
            response.sendRedirect("customers.jsp?error=Invalid customer ID");
        }
    }
}