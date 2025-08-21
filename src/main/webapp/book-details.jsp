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

    // Get book ID from parameter
    String bookIdStr = request.getParameter("id");
    if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
        response.sendRedirect("books.jsp?error=Book ID is required");
        return;
    }

    int bookId;
    try {
        bookId = Integer.parseInt(bookIdStr);
    } catch (NumberFormatException e) {
        response.sendRedirect("books.jsp?error=Invalid book ID");
        return;
    }

    // Fetch book details from database
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    String bookTitle = "";
    String author = "";
    double price = 0.0;
    int stock = 0;
    String isbn = "";
    String publisher = "";
    String category = "";
    Integer publicationYear = null;
    String description = "";
    Timestamp createdAt = null;
    boolean bookFound = false;

    try {
        conn = DatabaseUtil.getConnection();
        pstmt = conn.prepareStatement("SELECT * FROM items WHERE item_id = ?");
        pstmt.setInt(1, bookId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            bookFound = true;
            bookTitle = rs.getString("item_name");
            author = rs.getString("author");
            price = rs.getDouble("price");
            stock = rs.getInt("stock_quantity");
            isbn = rs.getString("isbn");
            publisher = rs.getString("publisher");
            category = rs.getString("category");
            publicationYear = rs.getObject("publication_year", Integer.class);
            description = rs.getString("description");
            createdAt = rs.getTimestamp("created_at");
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }

    if (!bookFound) {
        response.sendRedirect("books.jsp?error=Book not found");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= bookTitle %> - Book Details</title>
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
            max-width: 1000px;
            margin: 0 auto;
            padding: 40px 20px;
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

        .btn-primary {
            background: #e91e63;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .book-details-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.2);
            overflow: hidden;
        }

        .book-header {
            background: linear-gradient(135deg, #e91e63 0%, #ad1457 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }

        .book-header h1 {
            font-size: 2.5em;
            margin-bottom: 10px;
        }

        .book-header p {
            font-size: 1.3em;
            opacity: 0.9;
        }

        .book-content {
            padding: 40px;
        }

        .details-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            margin-bottom: 30px;
        }

        .detail-section {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            border-left: 4px solid #e91e63;
        }

        .detail-label {
            font-weight: bold;
            color: #ad1457;
            margin-bottom: 8px;
            font-size: 0.9em;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .detail-value {
            font-size: 1.1em;
            color: #333;
        }

        .description-section {
            background: #f8f9fa;
            padding: 25px;
            border-radius: 10px;
            border-left: 4px solid #e91e63;
            margin-bottom: 30px;
        }

        .status-badge {
            display: inline-block;
            padding: 8px 16px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
        }

        .status-in-stock {
            background: #d4edda;
            color: #155724;
        }

        .status-low-stock {
            background: #fff3cd;
            color: #856404;
        }

        .status-out-of-stock {
            background: #f8d7da;
            color: #721c24;
        }

        .actions-section {
            background: #e91e63;
            color: white;
            padding: 25px;
            text-align: center;
        }

        .actions-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
            margin-top: 20px;
        }

        .price-display {
            font-size: 2em;
            font-weight: bold;
            color: #e91e63;
            text-align: center;
            margin: 20px 0;
        }

        .isbn-display {
            font-family: 'Courier New', monospace;
            background: #f1f1f1;
            padding: 5px 10px;
            border-radius: 5px;
            display: inline-block;
        }

        @media (max-width: 768px) {
            .details-grid {
                grid-template-columns: 1fr;
            }

            .actions-grid {
                grid-template-columns: 1fr;
            }
        }

        .meta-info {
            background: #fff3cd;
            padding: 15px;
            border-radius: 8px;
            margin-top: 20px;
            border-left: 4px solid #ffc107;
        }

        .meta-info h4 {
            color: #856404;
            margin-bottom: 10px;
        }

        .meta-info p {
            color: #856404;
            margin: 5px 0;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>📖 Book Details</h1>
        <p>Complete information about your book</p>
    </div>

    <div class="container">
        <!-- Navigation -->
        <div class="nav-buttons">
            <a href="books.jsp" class="btn btn-secondary">← Back to Books</a>
            <a href="dashboard.jsp" class="btn btn-secondary">🏠 Dashboard</a>
            <a href="edit-book.jsp?id=<%= bookId %>" class="btn btn-warning">✏️ Edit Book</a>
        </div>

        <div class="book-details-card">
            <!-- Book Header -->
            <div class="book-header">
                <h1>📚 <%= bookTitle %></h1>
                <p>by <%= author %></p>
            </div>

            <!-- Book Content -->
            <div class="book-content">
                <!-- Price Display -->
                <div class="price-display">
                    $<%= String.format("%.2f", price) %>
                </div>

                <!-- Details Grid -->
                <div class="details-grid">
                    <div class="detail-section">
                        <div class="detail-label">📊 Stock Information</div>
                        <div class="detail-value">
                            <strong><%= stock %> copies available</strong><br>
                            <%
                                String status = stock <= 0 ? "Out of Stock" : stock <= 5 ? "Low Stock" : "In Stock";
                                String statusClass = stock <= 0 ? "status-out-of-stock" : stock <= 5 ? "status-low-stock" : "status-in-stock";
                            %>
                            <span class="status-badge <%= statusClass %>"><%= status %></span>
                        </div>
                    </div>

                    <div class="detail-section">
                        <div class="detail-label">📂 Category</div>
                        <div class="detail-value">
                            <%= category != null && !category.trim().isEmpty() ? category : "Not specified" %>
                        </div>
                    </div>

                    <div class="detail-section">
                        <div class="detail-label">📘 ISBN</div>
                        <div class="detail-value">
                            <% if (isbn != null && !isbn.trim().isEmpty()) { %>
                                <span class="isbn-display"><%= isbn %></span>
                            <% } else { %>
                                Not specified
                            <% } %>
                        </div>
                    </div>

                    <div class="detail-section">
                        <div class="detail-label">🏢 Publisher</div>
                        <div class="detail-value">
                            <%= publisher != null && !publisher.trim().isEmpty() ? publisher : "Not specified" %>
                        </div>
                    </div>

                    <div class="detail-section">
                        <div class="detail-label">📅 Publication Year</div>
                        <div class="detail-value">
                            <%= publicationYear != null ? publicationYear.toString() : "Not specified" %>
                        </div>
                    </div>

                    <div class="detail-section">
                        <div class="detail-label">💰 Total Value</div>
                        <div class="detail-value">
                            <strong>$<%= String.format("%.2f", price * stock) %></strong>
                            <br><small>(<%= stock %> × $<%= String.format("%.2f", price) %>)</small>
                        </div>
                    </div>
                </div>

                <!-- Description Section -->
                <% if (description != null && !description.trim().isEmpty()) { %>
                <div class="description-section">
                    <div class="detail-label">📝 Description</div>
                    <div class="detail-value">
                        <%= description %>
                    </div>
                </div>
                <% } %>

                <!-- Meta Information -->
                <div class="meta-info">
                    <h4>ℹ️ System Information</h4>
                    <p><strong>Book ID:</strong> <%= bookId %></p>
                    <p><strong>Added to System:</strong> <%= createdAt != null ? createdAt.toString() : "Unknown" %></p>
                    <p><strong>Last Viewed:</strong> <%= new java.util.Date() %></p>
                </div>
            </div>

            <!-- Actions Section -->
            <div class="actions-section">
                <h3>📋 Available Actions</h3>
                <div class="actions-grid">
                    <a href="edit-book.jsp?id=<%= bookId %>" class="btn btn-warning">
                        ✏️ Edit Details
                    </a>
                    <a href="billing.jsp?add=<%= bookId %>" class="btn btn-success">
                        🛒 Add to Cart
                    </a>
                    <a href="BookServlet?action=delete&id=<%= bookId %>"
                       class="btn btn-danger"
                       onclick="return confirm('Are you sure you want to delete this book?')">
                        🗑️ Delete Book
                    </a>
                    <button onclick="window.print()" class="btn btn-primary">
                        🖨️ Print Details
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Book Details page loaded for Book ID: <%= bookId %>');
            console.log('Book: <%= bookTitle %> by <%= author %>');

            // Auto-focus functionality could be added here
            // Highlight important information

            // Optional: Auto-refresh stock status
            setInterval(function() {
                console.log('Stock status check - <%= stock %> copies available');
            }, 30000);
        });

        // Function to copy ISBN to clipboard
        function copyISBN() {
            <% if (isbn != null && !isbn.trim().isEmpty()) { %>
            navigator.clipboard.writeText('<%= isbn %>').then(function() {
                alert('ISBN copied to clipboard: <%= isbn %>');
            });
            <% } %>
        }

        // Add click handler for ISBN if it exists
        <% if (isbn != null && !isbn.trim().isEmpty()) { %>
        document.addEventListener('DOMContentLoaded', function() {
            const isbnElement = document.querySelector('.isbn-display');
            if (isbnElement) {
                isbnElement.style.cursor = 'pointer';
                isbnElement.title = 'Click to copy ISBN';
                isbnElement.addEventListener('click', copyISBN);
            }
        });
        <% } %>
    </script>
</body>
</html>