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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Reports - Pahana Edu Bookshop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .header-section {
            background: linear-gradient(45deg, #e91e63, #ad1457);
            color: white;
            padding: 2rem 0;
            margin-bottom: 2rem;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        .report-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 8px 25px rgba(0,0,0,0.1);
            padding: 2rem;
            margin-bottom: 2rem;
        }
        .stats-card {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            border-radius: 15px;
            padding: 1.5rem;
            margin-bottom: 1rem;
            text-align: center;
        }
        .revenue-card {
            background: linear-gradient(45deg, #4CAF50, #45a049);
            color: white;
            border-radius: 15px;
            padding: 1.5rem;
            margin-bottom: 1rem;
            text-align: center;
        }
        .btn-custom {
            border-radius: 25px;
            padding: 8px 20px;
            font-weight: 500;
            margin: 2px;
        }
        .table-responsive {
            border-radius: 10px;
            overflow: hidden;
        }
        .chart-container {
            position: relative;
            height: 300px;
            margin: 2rem 0;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header-section">
        <div class="container">
            <h1 class="text-center mb-0">
                <i class="fas fa-chart-bar"></i> Sales Reports & Analytics
            </h1>
            <p class="text-center mb-0">Track your business performance and growth</p>
        </div>
    </div>

    <div class="container">
        <!-- Navigation Buttons -->
        <div class="row mb-4">
            <div class="col-md-12 text-center">
                <a href="dashboard.jsp" class="btn btn-secondary btn-custom">
                    <i class="fas fa-tachometer-alt"></i> Back to Dashboard
                </a>
                <a href="books.jsp" class="btn btn-primary btn-custom">
                    <i class="fas fa-book"></i> Book Management
                </a>
                <a href="customers.jsp" class="btn btn-info btn-custom">
                    <i class="fas fa-users"></i> Customer Management
                </a>
                <a href="billing.jsp" class="btn btn-success btn-custom">
                    <i class="fas fa-cash-register"></i> Create New Bill
                </a>
            </div>
        </div>

        <!-- Key Performance Indicators -->
        <div class="row mb-4">
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;

                double totalRevenue = 0.0;
                int totalBills = 0;
                int totalItemsSold = 0;
                double avgBillValue = 0.0;
                int totalBooks = 0;
                int lowStockBooks = 0;

                try {
                    conn = DatabaseUtil.getConnection();

                    // Get total revenue
                    pstmt = conn.prepareStatement("SELECT SUM(total_amount) as revenue FROM bills");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        totalRevenue = rs.getDouble("revenue");
                    }
                    rs.close();
                    pstmt.close();

                    // Get total bills
                    pstmt = conn.prepareStatement("SELECT COUNT(*) as total FROM bills");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        totalBills = rs.getInt("total");
                    }
                    rs.close();
                    pstmt.close();

                    // Get total items sold
                    pstmt = conn.prepareStatement("SELECT SUM(quantity) as total FROM bill_items");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        totalItemsSold = rs.getInt("total");
                    }
                    rs.close();
                    pstmt.close();

                    // Calculate average bill value
                    if (totalBills > 0) {
                        avgBillValue = totalRevenue / totalBills;
                    }

                    // Get total books in inventory
                    pstmt = conn.prepareStatement("SELECT COUNT(*) as total FROM items");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        totalBooks = rs.getInt("total");
                    }
                    rs.close();
                    pstmt.close();

                    // Get low stock books (less than 5)
                    pstmt = conn.prepareStatement("SELECT COUNT(*) as low_stock FROM items WHERE stock_quantity < 5");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        lowStockBooks = rs.getInt("low_stock");
                    }
                    rs.close();
                    pstmt.close();

                } catch (SQLException e) {
                    e.printStackTrace();
                }

                DecimalFormat df = new DecimalFormat("#,##0.00");
            %>

            <div class="col-md-3">
                <div class="revenue-card">
                    <h3>$<%= df.format(totalRevenue) %></h3>
                    <p><i class="fas fa-dollar-sign"></i> Total Revenue</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stats-card">
                    <h3><%= totalBills %></h3>
                    <p><i class="fas fa-receipt"></i> Total Bills</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stats-card">
                    <h3><%= totalItemsSold %></h3>
                    <p><i class="fas fa-shopping-cart"></i> Items Sold</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="revenue-card">
                    <h3>$<%= df.format(avgBillValue) %></h3>
                    <p><i class="fas fa-chart-line"></i> Avg Bill Value</p>
                </div>
            </div>
        </div>

        <!-- Inventory Status -->
        <div class="row mb-4">
            <div class="col-md-6">
                <div class="stats-card">
                    <h3><%= totalBooks %></h3>
                    <p><i class="fas fa-book"></i> Total Books in Stock</p>
                </div>
            </div>
            <div class="col-md-6">
                <div class="stats-card" style="background: <%= lowStockBooks > 0 ? "linear-gradient(45deg, #f44336, #d32f2f)" : "linear-gradient(45deg, #4CAF50, #45a049)" %>">
                    <h3><%= lowStockBooks %></h3>
                    <p><i class="fas fa-exclamation-triangle"></i> Low Stock Alert</p>
                </div>
            </div>
        </div>

        <!-- Recent Sales -->
        <div class="report-card">
            <h4 class="mb-4"><i class="fas fa-clock"></i> Recent Sales Activity</h4>
            <div class="table-responsive">
                <table class="table table-striped table-hover">
                    <thead class="table-dark">
                        <tr>
                            <th>Bill ID</th>
                            <th>Date</th>
                            <th>Customer</th>
                            <th>Items</th>
                            <th>Total Amount</th>
                            <th>Payment Method</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                if (conn == null) conn = DatabaseUtil.getConnection();

                                // Get recent bills with customer details
                                String sql = "SELECT b.bill_id, b.bill_date, b.total_amount, b.payment_method, " +
                                           "c.customer_name, " +
                                           "(SELECT SUM(bi.quantity) FROM bill_items bi WHERE bi.bill_id = b.bill_id) as item_count " +
                                           "FROM bills b " +
                                           "LEFT JOIN customers c ON b.customer_id = c.customer_id " +
                                           "ORDER BY b.bill_date DESC LIMIT 10";

                                pstmt = conn.prepareStatement(sql);
                                rs = pstmt.executeQuery();

                                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");

                                while (rs.next()) {
                                    int billId = rs.getInt("bill_id");
                                    Timestamp billDate = rs.getTimestamp("bill_date");
                                    double totalAmount = rs.getDouble("total_amount");
                                    String paymentMethod = rs.getString("payment_method");
                                    String customerName = rs.getString("customer_name");
                                    int itemCount = rs.getInt("item_count");
                        %>
                        <tr>
                            <td><strong>#<%= billId %></strong></td>
                            <td><%= dateFormat.format(billDate) %></td>
                            <td><%= customerName != null ? customerName : "Walk-in Customer" %></td>
                            <td><span class="badge bg-info"><%= itemCount %> items</span></td>
                            <td><strong>$<%= df.format(totalAmount) %></strong></td>
                            <td>
                                <span class="badge bg-<%= paymentMethod.equalsIgnoreCase("cash") ? "success" : "primary" %>">
                                    <%= paymentMethod %>
                                </span>
                            </td>
                            <td>
                                <a href="bill-details.jsp?id=<%= billId %>" class="btn btn-info btn-sm" title="View Details">
                                    <i class="fas fa-eye"></i>
                                </a>
                                <button onclick="printBill(<%= billId %>)" class="btn btn-secondary btn-sm" title="Print">
                                    <i class="fas fa-print"></i>
                                </button>
                            </td>
                        </tr>
                        <%
                                }
                            } catch (SQLException e) {
                                e.printStackTrace();
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Top Selling Books -->
        <div class="report-card">
            <h4 class="mb-4"><i class="fas fa-trophy"></i> Top Selling Books</h4>
            <div class="table-responsive">
                <table class="table table-striped table-hover">
                    <thead class="table-dark">
                        <tr>
                            <th>Rank</th>
                            <th>Book Title</th>
                            <th>Author</th>
                            <th>Sold Quantity</th>
                            <th>Revenue</th>
                            <th>Current Stock</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                // Get top selling books
                                String topBooksSql = "SELECT i.item_name, i.author, i.price, i.stock_quantity, " +
                                                   "SUM(bi.quantity) as total_sold, " +
                                                   "SUM(bi.total_price) as revenue " +
                                                   "FROM items i " +
                                                   "JOIN bill_items bi ON i.item_id = bi.item_id " +
                                                   "GROUP BY i.item_id " +
                                                   "ORDER BY total_sold DESC LIMIT 5";

                                pstmt = conn.prepareStatement(topBooksSql);
                                rs = pstmt.executeQuery();

                                int rank = 1;
                                while (rs.next()) {
                                    String bookName = rs.getString("item_name");
                                    String author = rs.getString("author");
                                    int totalSold = rs.getInt("total_sold");
                                    double revenue = rs.getDouble("revenue");
                                    int currentStock = rs.getInt("stock_quantity");
                        %>
                        <tr>
                            <td>
                                <span class="badge bg-<%= rank == 1 ? "warning" : (rank == 2 ? "secondary" : "success") %>">
                                    #<%= rank %>
                                </span>
                            </td>
                            <td><strong><%= bookName %></strong></td>
                            <td><%= author %></td>
                            <td><span class="badge bg-primary"><%= totalSold %> sold</span></td>
                            <td><strong>$<%= df.format(revenue) %></strong></td>
                            <td>
                                <span class="badge bg-<%= currentStock < 5 ? "danger" : "success" %>">
                                    <%= currentStock %> left
                                </span>
                            </td>
                        </tr>
                        <%
                                    rank++;
                                }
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
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="report-card">
            <h4 class="mb-4"><i class="fas fa-tools"></i> Quick Actions</h4>
            <div class="row">
                <div class="col-md-3">
                    <button class="btn btn-outline-primary w-100 btn-custom" onclick="exportSalesData()">
                        <i class="fas fa-download"></i><br>Export Sales Data
                    </button>
                </div>
                <div class="col-md-3">
                    <button class="btn btn-outline-success w-100 btn-custom" onclick="generateMonthlyReport()">
                        <i class="fas fa-calendar"></i><br>Monthly Report
                    </button>
                </div>
                <div class="col-md-3">
                    <button class="btn btn-outline-warning w-100 btn-custom" onclick="checkLowStock()">
                        <i class="fas fa-exclamation-triangle"></i><br>Low Stock Alert
                    </button>
                </div>
                <div class="col-md-3">
                    <button class="btn btn-outline-info w-100 btn-custom" onclick="customerAnalytics()">
                        <i class="fas fa-users"></i><br>Customer Analytics
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function printBill(billId) {
            window.open('print-bill.jsp?bill_id=' + billId, '_blank', 'width=800,height=600');
        }

        function exportSalesData() {
            alert('Export functionality will be implemented soon!');
        }

        function generateMonthlyReport() {
            alert('Monthly report generation will be implemented soon!');
        }

        function checkLowStock() {
            window.location.href = 'books.jsp?filter=low_stock';
        }

        function customerAnalytics() {
            window.location.href = 'customers.jsp';
        }
    </script>
</body>
</html>