<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="main.java.com.pahanaedu.util.DatabaseUtil" %>
<%
    // Check if user is logged in
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Initialize or get cart from session
    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
    if (cart == null) {
        cart = new HashMap<Integer, Integer>();
        session.setAttribute("cart", cart);
    }

    // Handle add to cart
    String addItemId = request.getParameter("add");
    if (addItemId != null) {
        try {
            int itemId = Integer.parseInt(addItemId);
            cart.put(itemId, cart.getOrDefault(itemId, 0) + 1);
            session.setAttribute("cart", cart);
        } catch (NumberFormatException e) {
            // Invalid item ID
        }
    }

    // Handle remove from cart
    String removeItemId = request.getParameter("remove");
    if (removeItemId != null) {
        try {
            int itemId = Integer.parseInt(removeItemId);
            cart.remove(itemId);
            session.setAttribute("cart", cart);
        } catch (NumberFormatException e) {
            // Invalid item ID
        }
    }

    // Handle quantity update
    String updateItemId = request.getParameter("update");
    String newQuantity = request.getParameter("quantity");
    if (updateItemId != null && newQuantity != null) {
        try {
            int itemId = Integer.parseInt(updateItemId);
            int quantity = Integer.parseInt(newQuantity);
            if (quantity > 0) {
                cart.put(itemId, quantity);
            } else {
                cart.remove(itemId);
            }
            session.setAttribute("cart", cart);
        } catch (NumberFormatException e) {
            // Invalid numbers
        }
    }

    // Calculate cart totals
    double subtotal = 0.0;
    int totalItems = 0;
    Map<Integer, Map<String, Object>> cartItems = new HashMap<>();

    if (!cart.isEmpty()) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();

            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                int itemId = entry.getKey();
                int quantity = entry.getValue();

                pstmt = conn.prepareStatement("SELECT * FROM items WHERE item_id = ?");
                pstmt.setInt(1, itemId);
                rs = pstmt.executeQuery();

                if (rs.next()) {
                    Map<String, Object> itemData = new HashMap<>();
                    itemData.put("name", rs.getString("item_name"));
                    itemData.put("author", rs.getString("author"));
                    itemData.put("price", rs.getDouble("price"));
                    itemData.put("stock", rs.getInt("stock_quantity"));
                    itemData.put("quantity", quantity);

                    double itemTotal = rs.getDouble("price") * quantity;
                    itemData.put("total", itemTotal);

                    cartItems.put(itemId, itemData);
                    subtotal += itemTotal;
                    totalItems += quantity;
                }
                rs.close();
                pstmt.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) {}
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    // Calculate taxes and discounts
    double taxRate = 0.10; // 10% tax
    double discountRate = 0.0; // No discount by default

    // Apply discounts based on total
    if (subtotal >= 100.0) {
        discountRate = 0.05; // 5% discount for orders over $100
    }
    if (subtotal >= 200.0) {
        discountRate = 0.10; // 10% discount for orders over $200
    }

    double discountAmount = subtotal * discountRate;
    double taxableAmount = subtotal - discountAmount;
    double taxAmount = taxableAmount * taxRate;
    double grandTotal = taxableAmount + taxAmount;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Billing System - Pahana Edu Bookshop</title>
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
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
        }

        .nav-buttons {
            display: flex;
            gap: 15px;
            margin-bottom: 30px;
            flex-wrap: wrap;
        }

        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            text-decoration: none;
            font-weight: bold;
            transition: all 0.3s ease;
            display: inline-block;
        }

        .btn-secondary {
            background: #6c757d;
            color: white;
        }

        .btn-primary {
            background: #e91e63;
            color: white;
        }

        .btn-success {
            background: #28a745;
            color: white;
        }

        .btn-warning {
            background: #ffc107;
            color: #212529;
        }

        .btn-danger {
            background: #dc3545;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .billing-layout {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 30px;
        }

        .cart-section, .summary-section {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.2);
            overflow: hidden;
        }

        .section-header {
            background: linear-gradient(135deg, #e91e63 0%, #ad1457 100%);
            color: white;
            padding: 20px;
            text-align: center;
        }

        .section-content {
            padding: 30px;
        }

        .cart-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 20px;
        }

        .cart-table th,
        .cart-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #f8d7da;
        }

        .cart-table th {
            background: #f8f9fa;
            font-weight: bold;
            color: #ad1457;
        }

        .quantity-input {
            width: 60px;
            padding: 5px;
            border: 1px solid #ddd;
            border-radius: 4px;
            text-align: center;
        }

        .item-actions {
            display: flex;
            gap: 5px;
        }

        .btn-sm {
            padding: 5px 10px;
            font-size: 12px;
            border-radius: 4px;
        }

        .empty-cart {
            text-align: center;
            padding: 50px;
            color: #666;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            padding: 10px 0;
            border-bottom: 1px solid #f8d7da;
        }

        .summary-row.total {
            font-weight: bold;
            font-size: 1.2em;
            color: #e91e63;
            border-bottom: 2px solid #e91e63;
        }

        .customer-section {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
        }

        .form-group {
            margin-bottom: 15px;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            color: #ad1457;
            font-weight: bold;
        }

        .form-group input,
        .form-group select {
            width: 100%;
            padding: 10px;
            border: 2px solid #f8d7da;
            border-radius: 5px;
            font-size: 14px;
        }

        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #e91e63;
        }

        .quick-add {
            background: #e8f5e8;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            border-left: 4px solid #28a745;
        }

        .discount-info {
            background: #fff3cd;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #ffc107;
        }

        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 5px;
        }

        .alert-success {
            background: #d4edda;
            color: #155724;
            border-left: 4px solid #28a745;
        }

        .alert-warning {
            background: #fff3cd;
            color: #856404;
            border-left: 4px solid #ffc107;
        }

        .checkout-actions {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-top: 20px;
        }

        @media (max-width: 1024px) {
            .billing-layout {
                grid-template-columns: 1fr;
            }
        }

        .print-preview {
            display: none;
        }

        @media print {
            .no-print {
                display: none !important;
            }

            .print-preview {
                display: block !important;
            }

            body {
                background: white !important;
            }
        }
    </style>
</head>
<body>
    <div class="header no-print">
        <h1>🧾 Billing System</h1>
        <p>Shopping Cart & Checkout</p>
    </div>

    <div class="container">
        <!-- Navigation -->
        <div class="nav-buttons no-print">
            <a href="books.jsp" class="btn btn-secondary">← Back to Books</a>
            <a href="dashboard.jsp" class="btn btn-secondary">🏠 Dashboard</a>
            <a href="billing.jsp" class="btn btn-primary">🔄 Refresh Cart</a>
        </div>

        <!-- Display Messages -->
        <%
            String message = request.getParameter("message");
            String error = request.getParameter("error");
            if (message != null && !message.isEmpty()) {
        %>
            <div class="alert alert-success no-print">
                ✅ <%= message %>
            </div>
        <% } %>
        <%
            if (error != null && !error.isEmpty()) {
        %>
            <div class="alert alert-warning no-print">
                ⚠️ <%= error %>
            </div>
        <% } %>

        <div class="billing-layout">
            <!-- Cart Section -->
            <div class="cart-section">
                <div class="section-header">
                    <h2>🛒 Shopping Cart</h2>
                    <p><%= totalItems %> items • $<%= String.format("%.2f", subtotal) %></p>
                </div>

                <div class="section-content">
                    <% if (cart.isEmpty()) { %>
                        <div class="empty-cart">
                            <h3>🛒 Your cart is empty</h3>
                            <p>Browse our <a href="books.jsp">book collection</a> and add items to your cart.</p>
                        </div>
                    <% } else { %>
                        <table class="cart-table">
                            <thead>
                                <tr>
                                    <th>Book Details</th>
                                    <th>Price</th>
                                    <th>Quantity</th>
                                    <th>Total</th>
                                    <th class="no-print">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map.Entry<Integer, Map<String, Object>> entry : cartItems.entrySet()) {
                                    int itemId = entry.getKey();
                                    Map<String, Object> item = entry.getValue();
                                %>
                                <tr>
                                    <td>
                                        <strong><%= item.get("name") %></strong><br>
                                        <small>by <%= item.get("author") %></small><br>
                                        <small style="color: #666;">Stock: <%= item.get("stock") %></small>
                                    </td>
                                    <td>$<%= String.format("%.2f", (Double)item.get("price")) %></td>
                                    <td>
                                        <form method="GET" style="display: inline;" class="no-print">
                                            <input type="hidden" name="update" value="<%= itemId %>">
                                            <input type="number" name="quantity" value="<%= item.get("quantity") %>"
                                                   min="1" max="<%= item.get("stock") %>" class="quantity-input"
                                                   onchange="this.form.submit()">
                                        </form>
                                        <span class="print-preview"><%= item.get("quantity") %></span>
                                    </td>
                                    <td><strong>$<%= String.format("%.2f", (Double)item.get("total")) %></strong></td>
                                    <td class="no-print">
                                        <div class="item-actions">
                                            <a href="billing.jsp?remove=<%= itemId %>"
                                               class="btn btn-danger btn-sm"
                                               onclick="return confirm('Remove this item from cart?')">Remove</a>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>

                        <div class="no-print">
                            <div class="quick-add">
                                <h4>🚀 Quick Add More Books</h4>
                                <p><a href="books.jsp" class="btn btn-success btn-sm">Browse Books</a></p>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>

            <!-- Summary Section -->
            <div class="summary-section">
                <div class="section-header">
                    <h2>📋 Order Summary</h2>
                </div>

                <div class="section-content">
                    <!-- Customer Information -->
                    <div class="customer-section">
                        <h4>👤 Customer Information</h4>
                        <form method="POST" action="BillingServlet">
                            <div class="form-group">
                                <label for="customer_id">Select Customer:</label>
                                <select id="customer_id" name="customer_id" required>
                                    <option value="">Choose Customer</option>
                                    <%
                                        // Load customers from database - FIXED: Using correct column names
                                        Connection conn = null;
                                        PreparedStatement pstmt = null;
                                        ResultSet rs = null;
                                        try {
                                            conn = DatabaseUtil.getConnection();
                                            pstmt = conn.prepareStatement("SELECT * FROM customers ORDER BY customer_name");
                                            rs = pstmt.executeQuery();
                                            while (rs.next()) {
                                    %>
                                    <option value="<%= rs.getInt("customer_id") %>">
                                        <%= rs.getString("customer_name") %> - <%= rs.getString("email") %>
                                    </option>
                                    <%
                                            }
                                        } catch (SQLException e) {
                                            e.printStackTrace();
                                        } finally {
                                            if (rs != null) try { rs.close(); } catch (SQLException e) {}
                                            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
                                            if (conn != null) try { conn.close(); } catch (SQLException e) {}
                                        }
                                    %>
                                </select>
                            </div>

                            <div class="form-group">
                                <label for="payment_method">Payment Method:</label>
                                <select id="payment_method" name="payment_method" required>
                                    <option value="cash">Cash</option>
                                    <option value="card">Credit/Debit Card</option>
                                    <option value="bank_transfer">Bank Transfer</option>
                                </select>
                            </div>
                        </form>
                    </div>

                    <!-- Pricing Breakdown -->
                    <div class="summary-row">
                        <span>Subtotal (<%= totalItems %> items):</span>
                        <span>$<%= String.format("%.2f", subtotal) %></span>
                    </div>

                    <% if (discountRate > 0) { %>
                    <div class="summary-row" style="color: #28a745;">
                        <span>Discount (<%= String.format("%.0f", discountRate * 100) %>%):</span>
                        <span>-$<%= String.format("%.2f", discountAmount) %></span>
                    </div>
                    <% } %>

                    <div class="summary-row">
                        <span>Tax (<%= String.format("%.0f", taxRate * 100) %>%):</span>
                        <span>$<%= String.format("%.2f", taxAmount) %></span>
                    </div>

                    <div class="summary-row total">
                        <span>Grand Total:</span>
                        <span>$<%= String.format("%.2f", grandTotal) %></span>
                    </div>

                    <!-- Discount Information -->
                    <% if (subtotal > 0) { %>
                    <div class="discount-info">
                        <h5>💰 Discount Information</h5>
                        <% if (subtotal < 100) { %>
                            <p>Add $<%= String.format("%.2f", 100 - subtotal) %> more to get 5% discount!</p>
                        <% } else if (subtotal < 200) { %>
                            <p>✅ 5% discount applied! Add $<%= String.format("%.2f", 200 - subtotal) %> for 10% discount!</p>
                        <% } else { %>
                            <p>🎉 Maximum 10% discount applied!</p>
                        <% } %>
                    </div>
                    <% } %>

                    <!-- Checkout Actions -->
                    <% if (!cart.isEmpty()) { %>
                    <div class="checkout-actions no-print">
                        <button type="button" onclick="processBill()" class="btn btn-success">
                            💳 Process Bill
                        </button>
                        <button type="button" onclick="printBill()" class="btn btn-primary">
                            🖨️ Print Bill
                        </button>
                        <button type="button" onclick="clearCart()" class="btn btn-warning">
                            🗑️ Clear Cart
                        </button>
                        <button type="button" onclick="saveDraft()" class="btn btn-secondary">
                            💾 Save Draft
                        </button>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Billing system JavaScript
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Billing System loaded successfully!');
            console.log('Cart items: <%= totalItems %>');
            console.log('Cart total: $<%= String.format("%.2f", grandTotal) %>');

            // Auto-focus customer selection if cart has items
            <% if (!cart.isEmpty()) { %>
            const customerSelect = document.getElementById('customer_id');
            if (customerSelect && customerSelect.value === '') {
                customerSelect.focus();
            }
            <% } %>
        });

        function processBill() {
            const customerId = document.getElementById('customer_id').value;
            const paymentMethod = document.getElementById('payment_method').value;

            if (!customerId) {
                alert('Please select a customer before processing the bill.');
                document.getElementById('customer_id').focus();
                return;
            }

            if (!paymentMethod) {
                alert('Please select a payment method.');
                document.getElementById('payment_method').focus();
                return;
            }

            // Confirm bill processing
            if (confirm('Process bill for $<%= String.format("%.2f", grandTotal) %>?\n\nCustomer: ' +
                       document.getElementById('customer_id').selectedOptions[0].text +
                       '\nPayment: ' + paymentMethod)) {

                // Process the bill
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = 'BillingServlet';

                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'process_bill';
                form.appendChild(actionInput);

                const customerInput = document.createElement('input');
                customerInput.type = 'hidden';
                customerInput.name = 'customer_id';
                customerInput.value = customerId;
                form.appendChild(customerInput);

                const paymentInput = document.createElement('input');
                paymentInput.type = 'hidden';
                paymentInput.name = 'payment_method';
                paymentInput.value = paymentMethod;
                form.appendChild(paymentInput);

                document.body.appendChild(form);
                form.submit();
            }
        }

        function printBill() {
            const customerId = document.getElementById('customer_id').value;

            if (!customerId) {
                alert('Please select a customer before printing.');
                return;
            }

            // Open print dialog
            window.print();
        }

        function clearCart() {
            if (confirm('Are you sure you want to clear the entire cart?')) {
                window.location.href = 'BillingServlet?action=clear_cart';
            }
        }

        function saveDraft() {
            alert('Draft saved! (Feature can be implemented for future use)');
        }

        // Auto-save cart periodically (optional)
        setInterval(function() {
            console.log('Auto-save check - Cart has <%= totalItems %> items');
        }, 30000);

        // Prevent accidental page refresh when cart has items
        <% if (!cart.isEmpty()) { %>
        window.addEventListener('beforeunload', function(e) {
            e.preventDefault();
            e.returnValue = 'You have items in your cart. Are you sure you want to leave?';
        });
        <% } %>
    </script>
</body>
</html>