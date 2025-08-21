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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Management - Pahana Edu Bookshop</title>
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

        .btn-primary {
            background: #e91e63;
            color: white;
        }

        .btn-success {
            background: #4caf50;
            color: white;
        }

        .btn-secondary {
            background: #6c757d;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .search-section {
            background: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .search-form {
            display: flex;
            gap: 15px;
            align-items: end;
            flex-wrap: wrap;
        }

        .form-group {
            flex: 1;
            min-width: 200px;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            color: #ad1457;
            font-weight: bold;
        }

        .form-group input, .form-group select {
            width: 100%;
            padding: 10px;
            border: 2px solid #f8d7da;
            border-radius: 5px;
            font-size: 14px;
        }

        .form-group input:focus, .form-group select:focus {
            outline: none;
            border-color: #e91e63;
        }

        .books-table {
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            overflow: hidden;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #f8d7da;
        }

        th {
            background: #e91e63;
            color: white;
            font-weight: bold;
        }

        tr:hover {
            background: #ffeef8;
        }

        .action-buttons {
            display: flex;
            gap: 5px;
            flex-wrap: wrap;
        }

        .btn-sm {
            padding: 5px 10px;
            font-size: 12px;
            border-radius: 4px;
        }

        .btn-warning {
            background: #ff9800;
            color: white;
        }

        .btn-danger {
            background: #f44336;
            color: white;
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

        .alert-error {
            background: #f8d7da;
            color: #721c24;
            border-left: 4px solid #dc3545;
        }

        .stats-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            border-left: 4px solid #e91e63;
        }

        .stat-number {
            font-size: 2em;
            font-weight: bold;
            color: #e91e63;
        }

        .stat-label {
            color: #666;
            margin-top: 5px;
        }

        .no-books {
            text-align: center;
            padding: 50px;
            color: #666;
        }

        .loading {
            text-align: center;
            padding: 50px;
            color: #e91e63;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>📚 Book Management System</h1>
        <p>Manage your bookstore inventory efficiently</p>
    </div>

    <div class="container">
        <!-- Navigation Buttons -->
        <div class="nav-buttons">
            <a href="dashboard.jsp" class="btn btn-secondary">← Back to Dashboard</a>
            <a href="add-book.jsp" class="btn btn-success">+ Add New Book</a>
            <a href="billing.jsp" class="btn btn-primary">🧾 Go to Billing</a>
        </div>

        <!-- Display Messages -->
        <%
            String message = request.getParameter("message");
            String error = request.getParameter("error");
            if (message != null && !message.isEmpty()) {
        %>
            <div class="alert alert-success">
                ✅ <%= message %>
            </div>
        <% } %>
        <%
            if (error != null && !error.isEmpty()) {
        %>
            <div class="alert alert-error">
                ⚠️ <%= error %>
            </div>
        <% } %>

        <!-- Statistics Cards -->
        <div class="stats-cards">
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;
                int totalBooks = 0;
                int totalStock = 0;
                double totalValue = 0;
                int lowStockCount = 0;

                try {
                    conn = DatabaseUtil.getConnection();

                    // Get statistics
                    pstmt = conn.prepareStatement("SELECT COUNT(*) as total_books, SUM(stock_quantity) as total_stock, SUM(price * stock_quantity) as total_value FROM items");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        totalBooks = rs.getInt("total_books");
                        totalStock = rs.getInt("total_stock");
                        totalValue = rs.getDouble("total_value");
                    }
                    rs.close();
                    pstmt.close();

                    // Get low stock count
                    pstmt = conn.prepareStatement("SELECT COUNT(*) as low_stock FROM items WHERE stock_quantity <= 5");
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        lowStockCount = rs.getInt("low_stock");
                    }
                    rs.close();
                    pstmt.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            %>
            <div class="stat-card">
                <div class="stat-number"><%= totalBooks %></div>
                <div class="stat-label">Total Books</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= totalStock %></div>
                <div class="stat-label">Total Stock</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">$<%= String.format("%.2f", totalValue) %></div>
                <div class="stat-label">Inventory Value</div>
            </div>
            <div class="stat-card">
                <div class="stat-number" style="color: <%= lowStockCount > 0 ? "#f44336" : "#4caf50" %>"><%= lowStockCount %></div>
                <div class="stat-label">Low Stock Items</div>
            </div>
        </div>

        <!-- Search Section -->
        <div class="search-section">
            <h3>🔍 Search Books</h3>
            <form method="GET" class="search-form">
                <div class="form-group">
                    <label for="search">Search by Title/Author:</label>
                    <input type="text" id="search" name="search" placeholder="Enter book title or author..."
                           value="<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>">
                </div>
                <div class="form-group">
                    <label for="minPrice">Min Price:</label>
                    <input type="number" id="minPrice" name="minPrice" step="0.01" placeholder="0.00"
                           value="<%= request.getParameter("minPrice") != null ? request.getParameter("minPrice") : "" %>">
                </div>
                <div class="form-group">
                    <label for="maxPrice">Max Price:</label>
                    <input type="number" id="maxPrice" name="maxPrice" step="0.01" placeholder="999.99"
                           value="<%= request.getParameter("maxPrice") != null ? request.getParameter("maxPrice") : "" %>">
                </div>
                <div class="form-group">
                    <button type="submit" class="btn btn-primary">Search</button>
                    <a href="books.jsp" class="btn btn-secondary">Clear</a>
                </div>
            </form>
        </div>

        <!-- Books Table -->
        <div class="books-table">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Title</th>
                        <th>Author</th>
                        <th>Price</th>
                        <th>Stock</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            if (conn == null) conn = DatabaseUtil.getConnection();

                            // Build search query
                            String searchQuery = "SELECT * FROM items WHERE 1=1";
                            String search = request.getParameter("search");
                            String minPrice = request.getParameter("minPrice");
                            String maxPrice = request.getParameter("maxPrice");

                            if (search != null && !search.trim().isEmpty()) {
                                searchQuery += " AND (item_name LIKE ? OR author LIKE ?)";
                            }
                            if (minPrice != null && !minPrice.trim().isEmpty()) {
                                searchQuery += " AND price >= ?";
                            }
                            if (maxPrice != null && !maxPrice.trim().isEmpty()) {
                                searchQuery += " AND price <= ?";
                            }
                            searchQuery += " ORDER BY item_name";

                            pstmt = conn.prepareStatement(searchQuery);
                            int paramIndex = 1;

                            if (search != null && !search.trim().isEmpty()) {
                                pstmt.setString(paramIndex++, "%" + search + "%");
                                pstmt.setString(paramIndex++, "%" + search + "%");
                            }
                            if (minPrice != null && !minPrice.trim().isEmpty()) {
                                pstmt.setDouble(paramIndex++, Double.parseDouble(minPrice));
                            }
                            if (maxPrice != null && !maxPrice.trim().isEmpty()) {
                                pstmt.setDouble(paramIndex++, Double.parseDouble(maxPrice));
                            }

                            rs = pstmt.executeQuery();

                            boolean hasBooks = false;
                            while (rs.next()) {
                                hasBooks = true;
                                int stock = rs.getInt("stock_quantity");
                                String status = stock <= 0 ? "Out of Stock" : stock <= 5 ? "Low Stock" : "In Stock";
                                String statusColor = stock <= 0 ? "#f44336" : stock <= 5 ? "#ff9800" : "#4caf50";
                    %>
                    <tr>
                        <td><%= rs.getInt("item_id") %></td>
                        <td><strong><%= rs.getString("item_name") %></strong></td>
                        <td><%= rs.getString("author") %></td>
                        <td>$<%= String.format("%.2f", rs.getDouble("price")) %></td>
                        <td><%= rs.getInt("stock_quantity") %></td>
                        <td style="color: <%= statusColor %>; font-weight: bold;"><%= status %></td>
                        <td>
                            <div class="action-buttons">
                                <a href="book-details.jsp?id=<%= rs.getInt("item_id") %>" class="btn btn-primary btn-sm">View</a>
                                <a href="edit-book.jsp?id=<%= rs.getInt("item_id") %>" class="btn btn-warning btn-sm">Edit</a>
                                <a href="BookServlet?action=delete&id=<%= rs.getInt("item_id") %>"
                                   class="btn btn-danger btn-sm"
                                   onclick="return confirm('Are you sure you want to delete this book?')">Delete</a>
                                <a href="billing.jsp?add=<%= rs.getInt("item_id") %>" class="btn btn-success btn-sm">Add to Cart</a>
                            </div>
                        </td>
                    </tr>
                    <%
                            }

                            if (!hasBooks) {
                    %>
                    <tr>
                        <td colspan="7" class="no-books">
                            <h3>📚 No books found</h3>
                            <p>Try adjusting your search criteria or <a href="add-book.jsp">add a new book</a>.</p>
                        </td>
                    </tr>
                    <%
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                    %>
                    <tr>
                        <td colspan="7" class="no-books">
                            <h3>⚠️ Error loading books</h3>
                            <p>Please check database connection. Error: <%= e.getMessage() %></p>
                        </td>
                    </tr>
                    <%
                        } finally {
                            if (rs != null) try { rs.close(); } catch (Exception e) {}
                            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
                            if (conn != null) try { conn.close(); } catch (Exception e) {}
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

    <script>
        // Client-side validation and UX improvements
        document.addEventListener('DOMContentLoaded', function() {
            // Auto-focus search field
            const searchInput = document.getElementById('search');
            if (searchInput && !searchInput.value) {
                searchInput.focus();
            }

            // Form validation
            const searchForm = document.querySelector('.search-form');
            searchForm.addEventListener('submit', function(e) {
                const minPrice = document.getElementById('minPrice').value;
                const maxPrice = document.getElementById('maxPrice').value;

                if (minPrice && maxPrice && parseFloat(minPrice) > parseFloat(maxPrice)) {
                    e.preventDefault();
                    alert('Minimum price cannot be greater than maximum price!');
                    return false;
                }
            });

            // Highlight search terms
            const searchTerm = '<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>';
            if (searchTerm) {
                highlightSearchTerms(searchTerm);
            }

            console.log('Book Management System loaded successfully!');
            console.log('Total books displayed: <%= totalBooks %>');
        });

        function highlightSearchTerms(term) {
            if (!term) return;

            const cells = document.querySelectorAll('td');
            cells.forEach(cell => {
                if (cell.innerHTML.toLowerCase().includes(term.toLowerCase())) {
                    cell.innerHTML = cell.innerHTML.replace(
                        new RegExp(term, 'gi'),
                        '<mark style="background: #ffeb3b;">$&</mark>'
                    );
                }
            });
        }

        // Auto-refresh statistics every 30 seconds
        setInterval(function() {
            // Could implement AJAX refresh here for real-time updates
            console.log('Statistics refresh check - ' + new Date().toLocaleTimeString());
        }, 30000);
    </script>
</body>
</html>