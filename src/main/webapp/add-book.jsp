<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
    <title>Add New Book - Pahana Edu Bookshop</title>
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

        .form-container {
            background: white;
            padding: 40px;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.2);
        }

        .form-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .form-header h2 {
            color: #ad1457;
            font-size: 2em;
            margin-bottom: 10px;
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

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #ad1457;
            font-weight: bold;
        }

        .required {
            color: #f44336;
        }

        .form-group input, .form-group textarea, .form-group select {
            width: 100%;
            padding: 12px;
            border: 2px solid #f8d7da;
            border-radius: 8px;
            font-size: 1em;
            transition: border-color 0.3s ease;
        }

        .form-group input:focus, .form-group textarea:focus, .form-group select:focus {
            outline: none;
            border-color: #e91e63;
        }

        .form-group textarea {
            height: 100px;
            resize: vertical;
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

        .form-actions {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 30px;
        }

        .input-help {
            font-size: 0.85em;
            color: #666;
            margin-top: 5px;
        }

        .preview-section {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            margin-top: 30px;
            border-left: 4px solid #e91e63;
        }

        .validation-error {
            color: #f44336;
            font-size: 0.85em;
            margin-top: 5px;
            display: none;
        }

        @media (max-width: 768px) {
            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-actions {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>📚 Add New Book</h1>
        <p>Expand your bookstore inventory</p>
    </div>

    <div class="container">
        <!-- Navigation -->
        <div class="nav-buttons">
            <a href="books.jsp" class="btn btn-secondary">← Back to Books</a>
            <a href="dashboard.jsp" class="btn btn-secondary">🏠 Dashboard</a>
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

        <div class="form-container">
            <div class="form-header">
                <h2>📖 Add New Book to Inventory</h2>
                <p>Fill in the details to add a new book to your bookstore</p>
            </div>

            <form action="BookServlet" method="post" id="addBookForm" novalidate>
                <input type="hidden" name="action" value="add">

                <div class="form-grid">
                    <div class="form-group">
                        <label for="title">Book Title <span class="required">*</span></label>
                        <input type="text" id="title" name="title" required
                               placeholder="Enter book title"
                               value="<%= request.getParameter("title") != null ? request.getParameter("title") : "" %>">
                        <div class="validation-error" id="titleError">Please enter a valid book title (minimum 2 characters)</div>
                    </div>

                    <div class="form-group">
                        <label for="author">Author <span class="required">*</span></label>
                        <input type="text" id="author" name="author" required
                               placeholder="Enter author name"
                               value="<%= request.getParameter("author") != null ? request.getParameter("author") : "" %>">
                        <div class="validation-error" id="authorError">Please enter a valid author name (minimum 2 characters)</div>
                    </div>

                    <div class="form-group">
                        <label for="price">Price ($) <span class="required">*</span></label>
                        <input type="number" id="price" name="price" step="0.01" min="0.01" max="9999.99" required
                               placeholder="0.00"
                               value="<%= request.getParameter("price") != null ? request.getParameter("price") : "" %>">
                        <div class="input-help">Enter price in USD (e.g., 25.99)</div>
                        <div class="validation-error" id="priceError">Please enter a valid price between $0.01 and $9999.99</div>
                    </div>

                    <div class="form-group">
                        <label for="stock">Stock Quantity <span class="required">*</span></label>
                        <input type="number" id="stock" name="stock" min="0" max="10000" required
                               placeholder="0"
                               value="<%= request.getParameter("stock") != null ? request.getParameter("stock") : "" %>">
                        <div class="input-help">Number of copies available</div>
                        <div class="validation-error" id="stockError">Please enter a valid stock quantity (0-10000)</div>
                    </div>

                    <div class="form-group">
                        <label for="isbn">ISBN (Optional)</label>
                        <input type="text" id="isbn" name="isbn"
                               placeholder="978-0-123456-78-9"
                               value="<%= request.getParameter("isbn") != null ? request.getParameter("isbn") : "" %>">
                        <div class="input-help">International Standard Book Number</div>
                    </div>

                    <div class="form-group">
                        <label for="publisher">Publisher (Optional)</label>
                        <input type="text" id="publisher" name="publisher"
                               placeholder="Enter publisher name"
                               value="<%= request.getParameter("publisher") != null ? request.getParameter("publisher") : "" %>">
                    </div>

                    <div class="form-group">
                        <label for="category">Category</label>
                        <select id="category" name="category">
                            <option value="">Select Category</option>
                            <option value="Fiction">Fiction</option>
                            <option value="Non-Fiction">Non-Fiction</option>
                            <option value="Educational">Educational</option>
                            <option value="Programming">Programming</option>
                            <option value="Science">Science</option>
                            <option value="Mathematics">Mathematics</option>
                            <option value="Business">Business</option>
                            <option value="History">History</option>
                            <option value="Biography">Biography</option>
                            <option value="Children">Children's Books</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>

                    <div class="form-group">
                        <label for="year">Publication Year</label>
                        <input type="number" id="year" name="year" min="1800" max="2025"
                               placeholder="2024"
                               value="<%= request.getParameter("year") != null ? request.getParameter("year") : "" %>">
                    </div>

                    <div class="form-group full-width">
                        <label for="description">Description (Optional)</label>
                        <textarea id="description" name="description"
                                  placeholder="Enter book description, summary, or notes..."><%= request.getParameter("description") != null ? request.getParameter("description") : "" %></textarea>
                        <div class="input-help">Brief description of the book (maximum 500 characters)</div>
                    </div>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" id="submitBtn">
                        💾 Add Book to Inventory
                    </button>
                    <button type="reset" class="btn btn-secondary" id="resetBtn">
                        🔄 Clear Form
                    </button>
                </div>
            </form>

            <!-- Preview Section -->
            <div class="preview-section" id="previewSection" style="display: none;">
                <h3>📋 Book Preview</h3>
                <div id="bookPreview"></div>
            </div>
        </div>
    </div>

    <script>
        // Enhanced form validation and UX
        document.addEventListener('DOMContentLoaded', function() {
            const form = document.getElementById('addBookForm');
            const submitBtn = document.getElementById('submitBtn');
            const resetBtn = document.getElementById('resetBtn');
            const previewSection = document.getElementById('previewSection');

            // Auto-focus title field
            document.getElementById('title').focus();

            // Real-time validation
            const fields = ['title', 'author', 'price', 'stock'];
            fields.forEach(fieldName => {
                const field = document.getElementById(fieldName);
                const errorDiv = document.getElementById(fieldName + 'Error');

                field.addEventListener('blur', function() {
                    validateField(fieldName);
                });

                field.addEventListener('input', function() {
                    if (errorDiv.style.display === 'block') {
                        validateField(fieldName);
                    }
                    updatePreview();
                });
            });

            // Form submission validation
            form.addEventListener('submit', function(e) {
                e.preventDefault();

                let isValid = true;
                fields.forEach(fieldName => {
                    if (!validateField(fieldName)) {
                        isValid = false;
                    }
                });

                if (isValid) {
                    // Show loading state
                    submitBtn.innerHTML = '⏳ Adding Book...';
                    submitBtn.disabled = true;

                    // Submit form
                    form.submit();
                } else {
                    alert('Please fix the validation errors before submitting.');
                }
            });

            // Reset form
            resetBtn.addEventListener('click', function() {
                clearValidationErrors();
                previewSection.style.display = 'none';
                document.getElementById('title').focus();
            });

            // Update preview when typing
            document.querySelectorAll('input, textarea, select').forEach(field => {
                field.addEventListener('input', updatePreview);
            });

            function validateField(fieldName) {
                const field = document.getElementById(fieldName);
                const errorDiv = document.getElementById(fieldName + 'Error');
                const value = field.value.trim();
                let isValid = true;

                switch(fieldName) {
                    case 'title':
                    case 'author':
                        isValid = value.length >= 2;
                        break;
                    case 'price':
                        const price = parseFloat(value);
                        isValid = !isNaN(price) && price >= 0.01 && price <= 9999.99;
                        break;
                    case 'stock':
                        const stock = parseInt(value);
                        isValid = !isNaN(stock) && stock >= 0 && stock <= 10000;
                        break;
                }

                if (isValid) {
                    errorDiv.style.display = 'none';
                    field.style.borderColor = '#28a745';
                } else {
                    errorDiv.style.display = 'block';
                    field.style.borderColor = '#f44336';
                }

                return isValid;
            }

            function clearValidationErrors() {
                fields.forEach(fieldName => {
                    const errorDiv = document.getElementById(fieldName + 'Error');
                    const field = document.getElementById(fieldName);
                    errorDiv.style.display = 'none';
                    field.style.borderColor = '#f8d7da';
                });
            }

            function updatePreview() {
                const title = document.getElementById('title').value.trim();
                const author = document.getElementById('author').value.trim();
                const price = document.getElementById('price').value.trim();
                const stock = document.getElementById('stock').value.trim();

                if (title || author || price || stock) {
                    const preview = `
                        <p><strong>Title:</strong> ${title || 'Not specified'}</p>
                        <p><strong>Author:</strong> ${author || 'Not specified'}</p>
                        <p><strong>Price:</strong> $${price || '0.00'}</p>
                        <p><strong>Stock:</strong> ${stock || '0'} copies</p>
                        <p><strong>Category:</strong> ${document.getElementById('category').value || 'Not specified'}</p>
                    `;
                    document.getElementById('bookPreview').innerHTML = preview;
                    previewSection.style.display = 'block';
                } else {
                    previewSection.style.display = 'none';
                }
            }

            // Set default year to current year
            const currentYear = new Date().getFullYear();
            document.getElementById('year').value = currentYear;

            console.log('Add Book form loaded successfully!');
        });

        // Additional helper functions
        function formatISBN(input) {
            let value = input.value.replace(/[^\d]/g, '');
            if (value.length >= 3) {
                value = value.replace(/(\d{3})(\d{1})(\d{6})(\d{2})(\d{1})/, '$1-$2-$3-$4-$5');
            }
            input.value = value;
        }

        // Auto-format ISBN on input
        document.addEventListener('DOMContentLoaded', function() {
            const isbnField = document.getElementById('isbn');
            isbnField.addEventListener('input', function() {
                formatISBN(this);
            });
        });
    </script>
</body>
</html>