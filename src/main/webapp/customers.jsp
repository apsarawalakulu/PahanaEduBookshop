<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="main.java.com.pahanaedu.util.DatabaseUtil" %>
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
    <title>Customer Management - Pahana Edu Bookshop</title>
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
        .customer-card {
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
        .search-section {
            background: rgba(255,255,255,0.9);
            border-radius: 15px;
            padding: 1.5rem;
            margin-bottom: 2rem;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header-section">
        <div class="container">
            <h1 class="text-center mb-0">
                <i class="fas fa-users"></i> Customer Management System
            </h1>
            <p class="text-center mb-0">Manage your customer database efficiently</p>
        </div>
    </div>

    <div class="container">
        <!-- Navigation Buttons -->
        <div class="row mb-4">
            <div class="col-md-12 text-center">
                <a href="dashboard.jsp" class="btn btn-secondary btn-custom">
                    <i class="fas fa-tachometer-alt"></i> Back to Dashboard
                </a>
                <a href="add-customer.jsp" class="btn btn-success btn-custom">
                    <i class="fas fa-user-plus"></i> Add New Customer
                </a>
                <a href="billing.jsp" class="btn btn-primary btn-custom">
                    <i class="fas fa-cash-register"></i> Go to Billing
                </a>
            </div>
        </div>

        <!-- Statistics Cards -->
        <div class="row mb-4">
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;

                int totalCustomers = 0;
                int activeCustomers = 0;

                try {
                    conn = DatabaseUtil.getConnection();

                    // Get total customers
                    pstmt = conn.prepareStatement("SELECT COUNT(*) as total FROM customers");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        totalCustomers = rs.getInt("total");
                    }
                    rs.close();
                    pstmt.close();

                    // Get active customers (customers with recent orders)
                    pstmt = conn.prepareStatement("SELECT COUNT(DISTINCT customer_id) as active FROM bills WHERE bill_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        activeCustomers = rs.getInt("active");
                    }
                    rs.close();
                    pstmt.close();

                } catch (SQLException e) {
                    e.printStackTrace();
                }
            %>

            <div class="col-md-3">
                <div class="stats-card">
                    <h3><%= totalCustomers %></h3>
                    <p>Total Customers</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stats-card">
                    <h3><%= activeCustomers %></h3>
                    <p>Active Customers</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stats-card">
                    <h3><%= totalCustomers - activeCustomers %></h3>
                    <p>Inactive Customers</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stats-card">
                    <h3>100%</h3>
                    <p>Database Online</p>
                </div>
            </div>
        </div>

        <!-- Search Section -->
        <div class="search-section">
            <div class="row">
                <div class="col-md-6">
                    <h5><i class="fas fa-search"></i> Search Customers</h5>
                    <div class="input-group">
                        <input type="text" id="searchInput" class="form-control" placeholder="Search by name, email, or phone...">
                        <button class="btn btn-primary" onclick="searchCustomers()">
                            <i class="fas fa-search"></i>
                        </button>
                    </div>
                </div>
                <div class="col-md-6">
                    <h5><i class="fas fa-filter"></i> Filter Options</h5>
                    <select class="form-select" id="filterSelect" onchange="filterCustomers()">
                        <option value="">All Customers</option>
                        <option value="active">Active Customers</option>
                        <option value="inactive">Inactive Customers</option>
                    </select>
                </div>
            </div>
        </div>

        <!-- Customer List -->
        <div class="customer-card">
            <h4 class="mb-4"><i class="fas fa-list"></i> Customer List</h4>

            <div class="table-responsive">
                <table class="table table-striped table-hover">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>Address</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="customerTableBody">
                        <%
                            try {
                                if (conn == null) conn = DatabaseUtil.getConnection();

                                // Get all customers
                                pstmt = conn.prepareStatement("SELECT c.*, " +
                                    "(SELECT COUNT(*) FROM bills b WHERE b.customer_id = c.customer_id) as order_count, " +
                                    "(SELECT MAX(bill_date) FROM bills b WHERE b.customer_id = c.customer_id) as last_order " +
                                    "FROM customers c ORDER BY c.customer_name");
                                rs = pstmt.executeQuery();

                                while (rs.next()) {
                                    int customerId = rs.getInt("customer_id");
                                    String customerName = rs.getString("customer_name");
                                    String email = rs.getString("email");
                                    String phone = rs.getString("phone");
                                    String address = rs.getString("address");
                                    int orderCount = rs.getInt("order_count");
                                    Date lastOrder = rs.getDate("last_order");

                                    // Determine if customer is active (ordered within last 30 days)
                                    boolean isActive = false;
                                    if (lastOrder != null) {
                                        long daysSinceLastOrder = (System.currentTimeMillis() - lastOrder.getTime()) / (1000 * 60 * 60 * 24);
                                        isActive = daysSinceLastOrder <= 30;
                                    }

                                    String status = isActive ? "Active" : "Inactive";
                                    String statusBadge = isActive ? "bg-success" : "bg-secondary";
                        %>
                        <tr>
                            <td><%= customerId %></td>
                            <td><strong><%= customerName %></strong></td>
                            <td><%= email != null ? email : "N/A" %></td>
                            <td><%= phone != null ? phone : "N/A" %></td>
                            <td><%= address != null ? (address.length() > 30 ? address.substring(0, 30) + "..." : address) : "N/A" %></td>
                            <td><span class="badge <%= statusBadge %>"><%= status %></span></td>
                            <td>
                                <a href="view-customer.jsp?id=<%= customerId %>" class="btn btn-info btn-sm" title="View">
                                    <i class="fas fa-eye"></i>
                                </a>
                                <a href="edit-customer.jsp?id=<%= customerId %>" class="btn btn-warning btn-sm" title="Edit">
                                    <i class="fas fa-edit"></i>
                                </a>
                                <a href="billing.jsp?customer_id=<%= customerId %>" class="btn btn-success btn-sm" title="Create Bill">
                                    <i class="fas fa-cash-register"></i>
                                </a>
                                <button onclick="deleteCustomer(<%= customerId %>, '<%= customerName %>')" class="btn btn-danger btn-sm" title="Delete">
                                    <i class="fas fa-trash"></i>
                                </button>
                            </td>
                        </tr>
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
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function searchCustomers() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const tableBody = document.getElementById('customerTableBody');
            const rows = tableBody.getElementsByTagName('tr');

            for (let i = 0; i < rows.length; i++) {
                const row = rows[i];
                const text = row.textContent.toLowerCase();

                if (text.includes(searchTerm)) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            }
        }

        function filterCustomers() {
            const filter = document.getElementById('filterSelect').value;
            const tableBody = document.getElementById('customerTableBody');
            const rows = tableBody.getElementsByTagName('tr');

            for (let i = 0; i < rows.length; i++) {
                const row = rows[i];
                const statusCell = row.cells[5]; // Status column

                if (filter === '') {
                    row.style.display = '';
                } else if (filter === 'active' && statusCell.textContent.includes('Active')) {
                    row.style.display = '';
                } else if (filter === 'inactive' && statusCell.textContent.includes('Inactive')) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            }
        }

        function deleteCustomer(customerId, customerName) {
            if (confirm('Are you sure you want to delete customer "' + customerName + '"? This action cannot be undone.')) {
                window.location.href = 'CustomerServlet?action=delete&id=' + customerId;
            }
        }

        // Enable search on Enter key
        document.getElementById('searchInput').addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                searchCustomers();
            }
        });
    </script>
</body>
</html>