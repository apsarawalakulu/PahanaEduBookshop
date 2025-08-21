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
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.Map;

/**
 * BillingServlet handles all billing operations
 */
@WebServlet("/BillingServlet")
public class BillingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");

        if (username == null) {
            response.sendRedirect("login.jsp?error=Please login first");
            return;
        }

        String action = request.getParameter("action");

        try {
            switch (action) {
                case "process_bill":
                    processBill(request, response);
                    break;
                default:
                    response.sendRedirect("billing.jsp?error=Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("billing.jsp?error=Operation failed: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");

        if (username == null) {
            response.sendRedirect("login.jsp?error=Please login first");
            return;
        }

        String action = request.getParameter("action");

        try {
            switch (action) {
                case "clear_cart":
                    clearCart(request, response);
                    break;
                case "print_bill":
                    printBill(request, response);
                    break;
                default:
                    response.sendRedirect("billing.jsp?error=Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("billing.jsp?error=Operation failed: " + e.getMessage());
        }
    }

    private void processBill(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        HttpSession session = request.getSession();

        // Get parameters
        String customerIdStr = request.getParameter("customer_id");
        String paymentMethod = request.getParameter("payment_method");

        // Validation
        if (customerIdStr == null || customerIdStr.trim().isEmpty()) {
            response.sendRedirect("billing.jsp?error=Please select a customer");
            return;
        }

        if (paymentMethod == null || paymentMethod.trim().isEmpty()) {
            response.sendRedirect("billing.jsp?error=Please select a payment method");
            return;
        }

        int customerId;
        try {
            customerId = Integer.parseInt(customerIdStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("billing.jsp?error=Invalid customer ID");
            return;
        }

        // Get cart
        @SuppressWarnings("unchecked")
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");

        if (cart == null || cart.isEmpty()) {
            response.sendRedirect("billing.jsp?error=Cart is empty");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false);

            // Calculate totals
            double subtotal = 0.0;
            Map<Integer, Map<String, Object>> cartItems = new HashMap<>();

            // Process cart items
            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                int itemId = entry.getKey();
                int quantity = entry.getValue();

                pstmt = conn.prepareStatement("SELECT item_name, price, stock_quantity FROM items WHERE item_id = ?");
                pstmt.setInt(1, itemId);
                rs = pstmt.executeQuery();

                if (rs.next()) {
                    int availableStock = rs.getInt("stock_quantity");
                    if (quantity > availableStock) {
                        conn.rollback();
                        response.sendRedirect("billing.jsp?error=Insufficient stock for " + rs.getString("item_name"));
                        return;
                    }

                    Map<String, Object> itemData = new HashMap<>();
                    itemData.put("name", rs.getString("item_name"));
                    itemData.put("price", rs.getDouble("price"));
                    itemData.put("quantity", quantity);

                    double itemTotal = rs.getDouble("price") * quantity;
                    itemData.put("total", itemTotal);
                    cartItems.put(itemId, itemData);
                    subtotal += itemTotal;
                }
                rs.close();
                pstmt.close();
            }

            // Calculate taxes and discounts
            double discountRate = subtotal >= 200.0 ? 0.10 : (subtotal >= 100.0 ? 0.05 : 0.0);
            double discountAmount = subtotal * discountRate;
            double taxableAmount = subtotal - discountAmount;
            double taxAmount = taxableAmount * 0.10; // 10% tax
            double grandTotal = taxableAmount + taxAmount;

            // Insert bill - SIMPLIFIED SQL
            String billSql = "INSERT INTO bills (customer_id, subtotal, total_amount, tax_amount, discount_amount, payment_method, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)";

            pstmt = conn.prepareStatement(billSql, PreparedStatement.RETURN_GENERATED_KEYS);
            pstmt.setInt(1, customerId);
            pstmt.setDouble(2, subtotal);
            pstmt.setDouble(3, grandTotal);
            pstmt.setDouble(4, taxAmount);
            pstmt.setDouble(5, discountAmount);
            pstmt.setString(6, paymentMethod);
            pstmt.setString(7, (String) session.getAttribute("username"));

            pstmt.executeUpdate();

            // Get bill ID
            rs = pstmt.getGeneratedKeys();
            int billId = 0;
            if (rs.next()) {
                billId = rs.getInt(1);
            }
            rs.close();
            pstmt.close();

            // Insert bill items and update stock
            String billItemSql = "INSERT INTO bill_items (bill_id, item_id, quantity, unit_price, total_price) VALUES (?, ?, ?, ?, ?)";
            String updateStockSql = "UPDATE items SET stock_quantity = stock_quantity - ? WHERE item_id = ?";

            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                int itemId = entry.getKey();
                int quantity = entry.getValue();
                Map<String, Object> itemData = cartItems.get(itemId);

                // Insert bill item
                pstmt = conn.prepareStatement(billItemSql);
                pstmt.setInt(1, billId);
                pstmt.setInt(2, itemId);
                pstmt.setInt(3, quantity);
                pstmt.setDouble(4, (Double) itemData.get("price"));
                pstmt.setDouble(5, (Double) itemData.get("total"));
                pstmt.executeUpdate();
                pstmt.close();

                // Update stock
                pstmt = conn.prepareStatement(updateStockSql);
                pstmt.setInt(1, quantity);
                pstmt.setInt(2, itemId);
                pstmt.executeUpdate();
                pstmt.close();
            }

            // Commit and clear cart
            conn.commit();
            session.removeAttribute("cart");

            // Success redirect
            response.sendRedirect("bill-success.jsp?bill_id=" + billId +
                    "&total=" + String.format("%.2f", grandTotal) +
                    "&message=Bill processed successfully!");

        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) {}
            }
            e.printStackTrace();
            response.sendRedirect("billing.jsp?error=Database error: " + e.getMessage());
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) {}
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {}
            }
        }
    }

    private void clearCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        session.removeAttribute("cart");
        response.sendRedirect("billing.jsp?message=Cart cleared successfully");
    }

    private void printBill(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String billIdStr = request.getParameter("bill_id");
        if (billIdStr == null || billIdStr.trim().isEmpty()) {
            response.sendRedirect("billing.jsp?error=Bill ID is required for printing");
            return;
        }

        try {
            int billId = Integer.parseInt(billIdStr);
            response.sendRedirect("print-bill.jsp?bill_id=" + billId);
        } catch (NumberFormatException e) {
            response.sendRedirect("billing.jsp?error=Invalid bill ID");
        }
    }
}