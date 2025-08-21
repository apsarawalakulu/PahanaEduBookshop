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
 * BookServlet handles all book management operations (CRUD)
 * - Add new books
 * - Edit existing books
 * - Delete books
 * - Search and filter books
 */
@WebServlet("/BookServlet")
public class BookServlet extends HttpServlet {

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
                    addBook(request, response);
                    break;
                case "edit":
                    editBook(request, response);
                    break;
                default:
                    response.sendRedirect("books.jsp?error=Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("books.jsp?error=Operation failed: " + e.getMessage());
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
                    deleteBook(request, response);
                    break;
                case "get":
                    getBook(request, response);
                    break;
                default:
                    response.sendRedirect("books.jsp?error=Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("books.jsp?error=Operation failed: " + e.getMessage());
        }
    }

    /**
     * Add a new book to the inventory
     */
    private void addBook(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        // Get form parameters
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String priceStr = request.getParameter("price");
        String stockStr = request.getParameter("stock");
        String isbn = request.getParameter("isbn");
        String publisher = request.getParameter("publisher");
        String category = request.getParameter("category");
        String yearStr = request.getParameter("year");
        String description = request.getParameter("description");

        // Server-side validation
        if (title == null || title.trim().isEmpty() || title.trim().length() < 2) {
            response.sendRedirect("add-book.jsp?error=Title must be at least 2 characters long");
            return;
        }

        if (author == null || author.trim().isEmpty() || author.trim().length() < 2) {
            response.sendRedirect("add-book.jsp?error=Author must be at least 2 characters long");
            return;
        }

        double price;
        try {
            price = Double.parseDouble(priceStr);
            if (price <= 0 || price > 9999.99) {
                throw new NumberFormatException("Price out of range");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("add-book.jsp?error=Price must be between $0.01 and $9999.99");
            return;
        }

        int stock;
        try {
            stock = Integer.parseInt(stockStr);
            if (stock < 0 || stock > 10000) {
                throw new NumberFormatException("Stock out of range");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("add-book.jsp?error=Stock must be between 0 and 10000");
            return;
        }

        // Clean and validate optional fields
        title = title.trim();
        author = author.trim();
        isbn = (isbn != null) ? isbn.trim() : null;
        publisher = (publisher != null) ? publisher.trim() : null;
        category = (category != null && !category.trim().isEmpty()) ? category.trim() : null;
        description = (description != null) ? description.trim() : null;

        Integer year = null;
        if (yearStr != null && !yearStr.trim().isEmpty()) {
            try {
                year = Integer.parseInt(yearStr);
                if (year < 1800 || year > 2025) {
                    response.sendRedirect("add-book.jsp?error=Publication year must be between 1800 and 2025");
                    return;
                }
            } catch (NumberFormatException e) {
                response.sendRedirect("add-book.jsp?error=Invalid publication year");
                return;
            }
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseUtil.getConnection();

            // Check if book with same title and author already exists
            pstmt = conn.prepareStatement("SELECT COUNT(*) FROM items WHERE item_name = ? AND author = ?");
            pstmt.setString(1, title);
            pstmt.setString(2, author);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next() && rs.getInt(1) > 0) {
                rs.close();
                pstmt.close();
                response.sendRedirect("add-book.jsp?error=Book with same title and author already exists");
                return;
            }
            rs.close();
            pstmt.close();

            // Insert new book
            String sql = "INSERT INTO items (item_name, author, price, stock_quantity, isbn, publisher, category, publication_year, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, title);
            pstmt.setString(2, author);
            pstmt.setDouble(3, price);
            pstmt.setInt(4, stock);
            pstmt.setString(5, isbn);
            pstmt.setString(6, publisher);
            pstmt.setString(7, category);
            if (year != null) {
                pstmt.setInt(8, year);
            } else {
                pstmt.setNull(8, java.sql.Types.INTEGER);
            }
            pstmt.setString(9, description);

            int rowsAffected = pstmt.executeUpdate();

            if (rowsAffected > 0) {
                System.out.println("Book added successfully: " + title + " by " + author);
                response.sendRedirect("books.jsp?message=Book '" + title + "' added successfully!");
            } else {
                response.sendRedirect("add-book.jsp?error=Failed to add book. Please try again.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Database error adding book: " + e.getMessage());
            response.sendRedirect("add-book.jsp?error=Database error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    /**
     * Edit an existing book
     */
    private void editBook(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        String idStr = request.getParameter("id");

        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("books.jsp?error=Book ID is required");
            return;
        }

        int bookId;
        try {
            bookId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("books.jsp?error=Invalid book ID");
            return;
        }

        // Get form parameters
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String priceStr = request.getParameter("price");
        String stockStr = request.getParameter("stock");
        String isbn = request.getParameter("isbn");
        String publisher = request.getParameter("publisher");
        String category = request.getParameter("category");
        String yearStr = request.getParameter("year");
        String description = request.getParameter("description");

        // Server-side validation (same as add)
        if (title == null || title.trim().isEmpty() || title.trim().length() < 2) {
            response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Title must be at least 2 characters long");
            return;
        }

        if (author == null || author.trim().isEmpty() || author.trim().length() < 2) {
            response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Author must be at least 2 characters long");
            return;
        }

        double price;
        try {
            price = Double.parseDouble(priceStr);
            if (price <= 0 || price > 9999.99) {
                throw new NumberFormatException("Price out of range");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Price must be between $0.01 and $9999.99");
            return;
        }

        int stock;
        try {
            stock = Integer.parseInt(stockStr);
            if (stock < 0 || stock > 10000) {
                throw new NumberFormatException("Stock out of range");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Stock must be between 0 and 10000");
            return;
        }

        // Clean fields
        title = title.trim();
        author = author.trim();
        isbn = (isbn != null) ? isbn.trim() : null;
        publisher = (publisher != null) ? publisher.trim() : null;
        category = (category != null && !category.trim().isEmpty()) ? category.trim() : null;
        description = (description != null) ? description.trim() : null;

        Integer year = null;
        if (yearStr != null && !yearStr.trim().isEmpty()) {
            try {
                year = Integer.parseInt(yearStr);
                if (year < 1800 || year > 2025) {
                    response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Publication year must be between 1800 and 2025");
                    return;
                }
            } catch (NumberFormatException e) {
                response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Invalid publication year");
                return;
            }
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseUtil.getConnection();

            // Check if book exists
            pstmt = conn.prepareStatement("SELECT COUNT(*) FROM items WHERE item_id = ?");
            pstmt.setInt(1, bookId);
            ResultSet rs = pstmt.executeQuery();

            if (!rs.next() || rs.getInt(1) == 0) {
                rs.close();
                pstmt.close();
                response.sendRedirect("books.jsp?error=Book not found");
                return;
            }
            rs.close();
            pstmt.close();

            // Update book
            String sql = "UPDATE items SET item_name = ?, author = ?, price = ?, stock_quantity = ?, isbn = ?, publisher = ?, category = ?, publication_year = ?, description = ? WHERE item_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, title);
            pstmt.setString(2, author);
            pstmt.setDouble(3, price);
            pstmt.setInt(4, stock);
            pstmt.setString(5, isbn);
            pstmt.setString(6, publisher);
            pstmt.setString(7, category);
            if (year != null) {
                pstmt.setInt(8, year);
            } else {
                pstmt.setNull(8, java.sql.Types.INTEGER);
            }
            pstmt.setString(9, description);
            pstmt.setInt(10, bookId);

            int rowsAffected = pstmt.executeUpdate();

            if (rowsAffected > 0) {
                System.out.println("Book updated successfully: " + title + " by " + author);
                response.sendRedirect("books.jsp?message=Book '" + title + "' updated successfully!");
            } else {
                response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Failed to update book. Please try again.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Database error updating book: " + e.getMessage());
            response.sendRedirect("edit-book.jsp?id=" + bookId + "&error=Database error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    /**
     * Delete a book from inventory
     */
    private void deleteBook(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        String idStr = request.getParameter("id");

        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("books.jsp?error=Book ID is required");
            return;
        }

        int bookId;
        try {
            bookId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("books.jsp?error=Invalid book ID");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseUtil.getConnection();

            // Get book name before deletion for message
            pstmt = conn.prepareStatement("SELECT item_name FROM items WHERE item_id = ?");
            pstmt.setInt(1, bookId);
            ResultSet rs = pstmt.executeQuery();

            String bookName = "Unknown";
            if (rs.next()) {
                bookName = rs.getString("item_name");
            } else {
                rs.close();
                pstmt.close();
                response.sendRedirect("books.jsp?error=Book not found");
                return;
            }
            rs.close();
            pstmt.close();

            // Check if book is in any pending bills (optional safety check)
            // For now, we'll allow deletion

            // Delete book
            pstmt = conn.prepareStatement("DELETE FROM items WHERE item_id = ?");
            pstmt.setInt(1, bookId);

            int rowsAffected = pstmt.executeUpdate();

            if (rowsAffected > 0) {
                System.out.println("Book deleted successfully: " + bookName + " (ID: " + bookId + ")");
                response.sendRedirect("books.jsp?message=Book '" + bookName + "' deleted successfully!");
            } else {
                response.sendRedirect("books.jsp?error=Failed to delete book. Please try again.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Database error deleting book: " + e.getMessage());
            response.sendRedirect("books.jsp?error=Database error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }

    /**
     * Get book details for editing
     */
    private void getBook(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {

        String idStr = request.getParameter("id");

        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("books.jsp?error=Book ID is required");
            return;
        }

        int bookId;
        try {
            bookId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("books.jsp?error=Invalid book ID");
            return;
        }

        // Redirect to edit page with book ID
        response.sendRedirect("edit-book.jsp?id=" + bookId);
    }
}