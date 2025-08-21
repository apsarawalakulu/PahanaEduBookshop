<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="main.java.com.pahanaedu.util.DatabaseUtil" %>
<%
    // Check if user is logged in
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Get bill details from parameters
    String billIdStr = request.getParameter("bill_id");
    String totalStr = request.getParameter("total");
    String message = request.getParameter("message");

    if (billIdStr == null || billIdStr.trim().isEmpty()) {
        response.sendRedirect("billing.jsp?error=Invalid bill ID");
        return;
    }

    int billId;
    try {
        billId = Integer.parseInt(billIdStr);
    } catch (NumberFormatException e) {
        response.sendRedirect("billing.jsp?error=Invalid bill ID format");
        return;
    }

    // Fetch bill details from database
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    String customerName = "";
    String customerEmail = "";
    String customerPhone = "";
    double totalAmount = 0.0;
    double taxAmount = 0.0;
    double discountAmount = 0.0;
    String paymentMethod = "";
    Timestamp billDate = null;
    String createdBy = "";
    int totalItems = 0;

    try {
        conn = DatabaseUtil.getConnection();

        // Get bill and customer details - CORRECTED FIELD NAMES
        String billQuery = "SELECT b.*, c.customer_name, c.email, c.phone " +
                          "FROM bills b LEFT JOIN customers c ON b.customer_id = c.customer_id " +
                          "WHERE b.bill_id = ?";
        pstmt = conn.prepareStatement(billQuery);
        pstmt.setInt(1, billId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            customerName = rs.getString("customer_name");
            if (customerName == null) customerName = "Walk-in Customer";

            customerEmail = rs.getString("email");
            if (customerEmail == null) customerEmail = "";

            customerPhone = rs.getString("phone");
            if (customerPhone == null) customerPhone = "";

            totalAmount = rs.getDouble("total_amount");
            taxAmount = rs.getDouble("tax_amount");
            discountAmount = rs.getDouble("discount_amount");
            paymentMethod = rs.getString("payment_method");
            billDate = rs.getTimestamp("bill_date");
            createdBy = rs.getString("created_by");
        } else {
            response.sendRedirect("billing.jsp?error=Bill not found");
            return;
        }
        rs.close();
        pstmt.close();

        // Get total items count
        pstmt = conn.prepareStatement("SELECT SUM(quantity) as total_items FROM bill_items WHERE bill_id = ?");
        pstmt.setInt(1, billId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            totalItems = rs.getInt("total_items");
        }
        rs.close();
        pstmt.close();

    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Confirmation - Pahana Edu Bookshop</title>
    <style>
        /* Pink theme styles */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #ffeef8 0%, #f8d7da 100%);
            min-height: 100vh;
            color: #333;
        }

        .header {
            background: linear-gradient(135deg, #e91e63 0%, #ad1457 100%);
            color: white;
            padding: 20px 0;
            text-align: center;
            box-shadow: 0 2px 10px rgba(233, 30, 99, 0.3);
        }

        .container {
            max-width: 800px;
            margin: 0 auto;
            padding: 40px 20px;
        }

        .success-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.2);
            overflow: hidden;
            margin-bottom: 30px;
        }

        .success-header {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }

        .success-header h1 {
            font-size: 2.5em;
            margin-bottom: 10px;
        }

        .success-content {
            padding: 40px;
        }

        .bill-summary {
            background: #f8f9fa;
            padding: 25px;
            border-radius: 10px;
            margin-bottom: 30px;
            border-left: 4px solid #28a745;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            padding: 8px 0;
            border-bottom: 1px solid #e9ecef;
        }

        .summary-row:last-child {
            border-bottom: none;
        }

        .summary-row.highlight {
            font-weight: bold;
            font-size: 1.1em;
            color: #e91e63;
            border-bottom: 2px solid #e91e63;
        }

        .customer-info {
            background: #e7f3ff;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
            border-left: 4px solid #007bff;
        }

        .nav-buttons {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-top: 30px;
        }

        .btn {
            padding: 15px 25px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            text-decoration: none;
            font-weight: bold;
            transition: all 0.3s ease;
            display: inline-block;
            text-align: center;
        }

        .btn-primary {
            background: #e91e63;
            color: white;
        }

        .btn-success {
            background: #28a745;
            color: white;
        }

        .btn-secondary {
            background: #6c757d;
            color: white;
        }

        .btn-info {
            background: #17a2b8;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
            text-decoration: none;
            color: white;
        }

        .order-details {
            background: #fff3cd;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            border-left: 4px solid #ffc107;
        }

        .success-animation {
            text-align: center;
            margin: 20px 0;
        }

        .checkmark {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            display: inline-block;
            stroke-width: 2;
            stroke: #28a745;
            stroke-miterlimit: 10;
            box-shadow: inset 0px 0px 0px #28a745;
            animation: fill .4s ease-in-out .4s forwards, scale .3s ease-in-out .9s both;
            position: relative;
            margin: 20px auto;
        }

        .checkmark__circle {
            stroke-dasharray: 166;
            stroke-dashoffset: 166;
            stroke-width: 2;
            stroke-miterlimit: 10;
            stroke: #28a745;
            fill: none;
            animation: stroke 0.6s cubic-bezier(0.65, 0, 0.45, 1) forwards;
        }

        .checkmark__check {
            transform-origin: 50% 50%;
            stroke-dasharray: 48;
            stroke-dashoffset: 48;
            animation: stroke 0.3s cubic-bezier(0.65, 0, 0.45, 1) 0.8s forwards;
        }

        @keyframes stroke {
            100% {
                stroke-dashoffset: 0;
            }
        }

        @keyframes scale {
            0%, 100% {
                transform: none;
            }
            50% {
                transform: scale3d(1.1, 1.1, 1);
            }
        }

        @keyframes fill {
            100% {
                box-shadow: inset 0px 0px 0px 30px #28a745;
            }
        }

        .next-steps {
            background: #d1ecf1;
            padding: 20px;
            border-radius: 10px;
            border-left: 4px solid #17a2b8;
        }

        .next-steps h4 {
            color: #0c5460;
            margin-bottom: 15px;
        }

        .next-steps ul {
            color: #0c5460;
            margin-left: 20px;
        }

        .next-steps li {
            margin-bottom: 8px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>✅ Order Confirmation</h1>
        <p>Your order has been successfully processed!</p>
    </div>

    <div class="container">
        <div class="success-card">
            <div class="success-header">
                <div class="success-animation">
                    <svg class="checkmark" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 52 52">
                        <circle class="checkmark__circle" fill="none" cx="26" cy="26" r="25"/>
                        <path class="checkmark__check" fill="none" d="m14.1 27.2l7.1 7.2 16.7-16.8"/>
                    </svg>
                </div>
                <h1>🎉 Order Successful!</h1>
                <p>Thank you for your purchase</p>
            </div>

            <div class="success-content">
                <!-- Success Message -->
                <% if (message != null && !message.isEmpty()) { %>
                <div class="order-details">
                    <h4>📋 Status</h4>
                    <p><%= message %></p>
                </div>
                <% } %>

                <!-- Bill Summary -->
                <div class="bill-summary">
                    <h4>🧾 Bill Summary</h4>
                    <div class="summary-row">
                        <span>Bill ID:</span>
                        <span><strong>#<%= billId %></strong></span>
                    </div>
                    <div class="summary-row">
                        <span>Total Items:</span>
                        <span><%= totalItems %> items</span>
                    </div>
                    <div class="summary-row">
                        <span>Subtotal:</span>
                        <span>$<%= String.format("%.2f", totalAmount - taxAmount + discountAmount) %></span>
                    </div>
                    <% if (discountAmount > 0) { %>
                    <div class="summary-row" style="color: #28a745;">
                        <span>Discount:</span>
                        <span>-$<%= String.format("%.2f", discountAmount) %></span>
                    </div>
                    <% } %>
                    <div class="summary-row">
                        <span>Tax (10%):</span>
                        <span>$<%= String.format("%.2f", taxAmount) %></span>
                    </div>
                    <div class="summary-row highlight">
                        <span>Total Amount:</span>
                        <span>$<%= String.format("%.2f", totalAmount) %></span>
                    </div>
                    <div class="summary-row">
                        <span>Payment Method:</span>
                        <span><%= paymentMethod.toUpperCase() %></span>
                    </div>
                    <div class="summary-row">
                        <span>Order Date:</span>
                        <span><%= billDate %></span>
                    </div>
                </div>

                <!-- Customer Information -->
                <div class="customer-info">
                    <h4>👤 Customer Details</h4>
                    <p><strong>Name:</strong> <%= customerName %></p>
                    <% if (!customerEmail.isEmpty()) { %>
                    <p><strong>Email:</strong> <%= customerEmail %></p>
                    <% } %>
                    <% if (!customerPhone.isEmpty()) { %>
                    <p><strong>Phone:</strong> <%= customerPhone %></p>
                    <% } %>
                </div>

                <!-- Next Steps -->
                <div class="next-steps">
                    <h4>📝 What's Next?</h4>
                    <ul>
                        <li>Your order has been confirmed and payment processed</li>
                        <li>Order details have been saved to the system</li>
                        <li>You can print your receipt using the button below</li>
                        <li>Stock levels have been automatically updated</li>
                        <li>Thank you for shopping with Pahana Edu Bookshop!</li>
                    </ul>
                </div>

                <!-- Action Buttons -->
                <div class="nav-buttons">
                    <a href="print-bill.jsp?bill_id=<%= billId %>" class="btn btn-primary" target="_blank">
                        🖨️ Print Receipt
                    </a>
                    <a href="billing.jsp" class="btn btn-success">
                        🛒 New Order
                    </a>
                    <a href="books.jsp" class="btn btn-info">
                        📚 Browse Books
                    </a>
                    <a href="dashboard.jsp" class="btn btn-secondary">
                        🏠 Dashboard
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Order confirmation loaded successfully!');
            console.log('Bill ID: <%= billId %>');
            console.log('Total Amount: $<%= String.format("%.2f", totalAmount) %>');
            console.log('Customer: <%= customerName %>');

            // Auto-focus on print button after animation
            setTimeout(function() {
                const printBtn = document.querySelector('a[href*="print-bill"]');
                if (printBtn) {
                    printBtn.focus();
                }
            }, 2000);

            // Celebration effect
            setTimeout(function() {
                console.log('🎉 Order processing completed successfully!');
            }, 1000);
        });
    </script>
</body>
</html>