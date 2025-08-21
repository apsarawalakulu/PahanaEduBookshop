<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="main.java.com.pahanaedu.util.DatabaseUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.DecimalFormat" %>
<%
    // Check if user is logged in
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp?error=Please login first");
        return;
    }

    // Get bill ID
    String billIdStr = request.getParameter("bill_id");
    if (billIdStr == null || billIdStr.trim().isEmpty()) {
        out.println("<script>alert('Bill ID is required'); window.close();</script>");
        return;
    }

    int billId = 0;
    try {
        billId = Integer.parseInt(billIdStr);
    } catch (NumberFormatException e) {
        out.println("<script>alert('Invalid bill ID'); window.close();</script>");
        return;
    }

    // Get bill details from database
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    // Bill variables
    boolean billFound = false;
    Timestamp billDate = null;
    double totalAmount = 0.0;
    double taxAmount = 0.0;
    double discountAmount = 0.0;
    String paymentMethod = "";
    String customerName = "Walk-in Customer";
    String customerEmail = "";
    String customerPhone = "";
    String customerAddress = "";
    String createdBy = "";

    try {
        conn = DatabaseUtil.getConnection();

        // Get bill details with customer information
        String billSql = "SELECT b.*, c.customer_name, c.email, c.phone, c.address " +
                        "FROM bills b " +
                        "LEFT JOIN customers c ON b.customer_id = c.customer_id " +
                        "WHERE b.bill_id = ?";

        pstmt = conn.prepareStatement(billSql);
        pstmt.setInt(1, billId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            billFound = true;
            billDate = rs.getTimestamp("bill_date");
            totalAmount = rs.getDouble("total_amount");
            taxAmount = rs.getDouble("tax_amount");
            discountAmount = rs.getDouble("discount_amount");
            paymentMethod = rs.getString("payment_method");
            createdBy = rs.getString("created_by");

            String custName = rs.getString("customer_name");
            if (custName != null) customerName = custName;

            String custEmail = rs.getString("email");
            if (custEmail != null) customerEmail = custEmail;

            String custPhone = rs.getString("phone");
            if (custPhone != null) customerPhone = custPhone;

            String custAddress = rs.getString("address");
            if (custAddress != null) customerAddress = custAddress;
        }

        rs.close();
        pstmt.close();

    } catch (SQLException e) {
        e.printStackTrace();
    }

    if (!billFound) {
        out.println("<script>alert('Bill not found'); window.close();</script>");
        return;
    }

    DecimalFormat df = new DecimalFormat("#,##0.00");
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy 'at' hh:mm a");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bill #<%= billId %> - Pahana Edu Bookshop</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Courier New', monospace;
            font-size: 12px;
            line-height: 1.4;
            color: #333;
            background: white;
            padding: 20px;
            max-width: 800px;
            margin: 0 auto;
        }

        .bill-container {
            border: 2px solid #333;
            padding: 20px;
            background: white;
        }

        .header {
            text-align: center;
            border-bottom: 2px solid #333;
            padding-bottom: 15px;
            margin-bottom: 20px;
        }

        .company-name {
            font-size: 24px;
            font-weight: bold;
            margin-bottom: 5px;
        }

        .company-info {
            font-size: 11px;
            margin-bottom: 10px;
        }

        .bill-title {
            font-size: 18px;
            font-weight: bold;
            text-decoration: underline;
        }

        .bill-info {
            display: flex;
            justify-content: space-between;
            margin-bottom: 20px;
        }

        .bill-left, .bill-right {
            width: 48%;
        }

        .info-row {
            margin-bottom: 5px;
        }

        .label {
            font-weight: bold;
            display: inline-block;
            width: 100px;
        }

        .items-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 20px;
        }

        .items-table th,
        .items-table td {
            border: 1px solid #333;
            padding: 8px;
            text-align: left;
        }

        .items-table th {
            background-color: #f0f0f0;
            font-weight: bold;
            text-align: center;
        }

        .text-center { text-align: center; }
        .text-right { text-align: right; }

        .totals-section {
            float: right;
            width: 300px;
            margin-bottom: 20px;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            padding: 5px 10px;
            border-bottom: 1px solid #ddd;
        }

        .grand-total {
            border: 2px solid #333;
            font-weight: bold;
            font-size: 14px;
        }

        .footer {
            clear: both;
            text-align: center;
            border-top: 2px solid #333;
            padding-top: 15px;
            margin-top: 30px;
            font-size: 11px;
        }

        .print-button {
            position: fixed;
            top: 10px;
            right: 10px;
            background: #007bff;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
        }

        .close-button {
            position: fixed;
            top: 10px;
            left: 10px;
            background: #6c757d;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
        }

        @media print {
            .print-button, .close-button {
                display: none;
            }
            body {
                padding: 0;
            }
            .bill-container {
                border: none;
                padding: 0;
            }
        }

        .clearfix {
            clear: both;
        }
    </style>
</head>
<body>
    <!-- Control Buttons -->
    <button class="print-button" onclick="window.print()">🖨️ Print</button>
    <button class="close-button" onclick="window.close()">✖️ Close</button>

    <div class="bill-container">
        <!-- Header -->
        <div class="header">
            <div class="company-name">📚 PAHANA EDU BOOKSHOP</div>
            <div class="company-info">
                Educational Books & Supplies<br>
                123 Education Street, Knowledge City<br>
                Phone: (555) 123-4567 | Email: info@pahanaedu.com
            </div>
            <div class="bill-title">SALES RECEIPT</div>
        </div>

        <!-- Bill Information -->
        <div class="bill-info">
            <div class="bill-left">
                <div class="info-row">
                    <span class="label">Bill No:</span> #<%= billId %>
                </div>
                <div class="info-row">
                    <span class="label">Date:</span> <%= dateFormat.format(billDate) %>
                </div>
                <div class="info-row">
                    <span class="label">Cashier:</span> <%= createdBy %>
                </div>
                <div class="info-row">
                    <span class="label">Payment:</span> <%= paymentMethod.toUpperCase() %>
                </div>
            </div>
            <div class="bill-right">
                <div class="info-row">
                    <span class="label">Customer:</span> <%= customerName %>
                </div>
                <% if (!customerEmail.isEmpty()) { %>
                <div class="info-row">
                    <span class="label">Email:</span> <%= customerEmail %>
                </div>
                <% } %>
                <% if (!customerPhone.isEmpty()) { %>
                <div class="info-row">
                    <span class="label">Phone:</span> <%= customerPhone %>
                </div>
                <% } %>
                <% if (!customerAddress.isEmpty()) { %>
                <div class="info-row">
                    <span class="label">Address:</span> <%= customerAddress %>
                </div>
                <% } %>
            </div>
        </div>

        <!-- Items Table -->
        <table class="items-table">
            <thead>
                <tr>
                    <th>S.No</th>
                    <th>Item Description</th>
                    <th>Qty</th>
                    <th>Unit Price</th>
                    <th>Total</th>
                </tr>
            </thead>
            <tbody>
                <%
                    // Get bill items
                    try {
                        String itemsSql = "SELECT bi.*, i.item_name, i.author " +
                                        "FROM bill_items bi " +
                                        "JOIN items i ON bi.item_id = i.item_id " +
                                        "WHERE bi.bill_id = ? " +
                                        "ORDER BY bi.item_id";

                        pstmt = conn.prepareStatement(itemsSql);
                        pstmt.setInt(1, billId);
                        rs = pstmt.executeQuery();

                        int serialNo = 1;
                        int totalItems = 0;
                        double subtotal = 0.0;

                        while (rs.next()) {
                            String itemName = rs.getString("item_name");
                            String author = rs.getString("author");
                            int quantity = rs.getInt("quantity");
                            double unitPrice = rs.getDouble("unit_price");
                            double itemTotal = rs.getDouble("total_price");

                            totalItems += quantity;
                            subtotal += itemTotal;
                %>
                <tr>
                    <td class="text-center"><%= serialNo++ %></td>
                    <td>
                        <strong><%= itemName %></strong><br>
                        <small>by <%= author %></small>
                    </td>
                    <td class="text-center"><%= quantity %></td>
                    <td class="text-right">$<%= df.format(unitPrice) %></td>
                    <td class="text-right">$<%= df.format(itemTotal) %></td>
                </tr>
                <%
                        }

                        rs.close();
                        pstmt.close();
                %>

                <!-- Summary Row -->
                <tr>
                    <td colspan="2" class="text-center"><strong>TOTAL ITEMS: <%= totalItems %></strong></td>
                    <td class="text-center"><strong><%= totalItems %></strong></td>
                    <td class="text-right"><strong>SUBTOTAL:</strong></td>
                    <td class="text-right"><strong>$<%= df.format(subtotal) %></strong></td>
                </tr>

                <%
                    } catch (SQLException e) {
                        e.printStackTrace();
                    } finally {
                        if (rs != null) try { rs.close(); } catch (SQLException e) {}
                        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
                        if (conn != null) try { conn.close(); } catch (SQLException e) {}
                    }
                %>
            </tbody>
        </table>

        <!-- Totals Section -->
        <div class="totals-section">
            <div class="total-row">
                <span>Subtotal:</span>
                <span>$<%= df.format(totalAmount + discountAmount - taxAmount) %></span>
            </div>
            <% if (discountAmount > 0) { %>
            <div class="total-row">
                <span>Discount:</span>
                <span>-$<%= df.format(discountAmount) %></span>
            </div>
            <% } %>
            <div class="total-row">
                <span>Tax (10%):</span>
                <span>$<%= df.format(taxAmount) %></span>
            </div>
            <div class="total-row grand-total">
                <span>GRAND TOTAL:</span>
                <span>$<%= df.format(totalAmount) %></span>
            </div>
        </div>

        <div class="clearfix"></div>

        <!-- Footer -->
        <div class="footer">
            <p><strong>Thank you for shopping with Pahana Edu Bookshop!</strong></p>
            <p>Visit us again for all your educational needs.</p>
            <p style="margin-top: 10px;">
                <strong>Return Policy:</strong> Items can be returned within 7 days with original receipt.<br>
                <strong>Warranty:</strong> Books are covered for printing defects only.<br>
                <strong>Customer Service:</strong> Call (555) 123-4567 for any queries.
            </p>
            <p style="margin-top: 15px; font-size: 10px;">
                This is a computer-generated receipt. No signature required.<br>
                Generated on <%= new java.util.Date() %> | System User: <%= username %>
            </p>
        </div>
    </div>

    <script>
        // Auto-print when page loads (optional)
        // window.onload = function() {
        //     setTimeout(function() {
        //         window.print();
        //     }, 1000);
        // };

        // Print function
        function printBill() {
            window.print();
        }

        // Close function
        function closeBill() {
            window.close();
        }

        // Keyboard shortcuts
        document.addEventListener('keydown', function(e) {
            if (e.ctrlKey && e.key === 'p') {
                e.preventDefault();
                window.print();
            }
            if (e.key === 'Escape') {
                window.close();
            }
        });

        console.log('Bill #<%= billId %> loaded for printing');
        console.log('Total Amount: $<%= df.format(totalAmount) %>');
        console.log('Customer: <%= customerName %>');
    </script>
</body>
</html>