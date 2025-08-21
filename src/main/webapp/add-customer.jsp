<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp?error=Please login first");
        return;
    }

    // Get error and success messages
    String errorMessage = request.getParameter("error");
    String successMessage = request.getParameter("message");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New Customer - Pahana Edu Bookshop</title>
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
        .form-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 8px 25px rgba(0,0,0,0.1);
            padding: 2rem;
            margin-bottom: 2rem;
            max-width: 600px;
            margin: 2rem auto;
        }
        .btn-custom {
            border-radius: 25px;
            padding: 10px 25px;
            font-weight: 500;
            margin: 5px;
        }
        .form-control {
            border-radius: 10px;
            border: 2px solid #e9ecef;
            padding: 12px 15px;
        }
        .form-control:focus {
            border-color: #e91e63;
            box-shadow: 0 0 0 0.2rem rgba(233, 30, 99, 0.25);
        }
        .form-label {
            font-weight: 600;
            color: #495057;
            margin-bottom: 8px;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header-section">
        <div class="container">
            <h1 class="text-center mb-0">
                <i class="fas fa-user-plus"></i> Add New Customer
            </h1>
            <p class="text-center mb-0">Expand your customer database</p>
        </div>
    </div>

    <div class="container">
        <!-- Navigation Buttons -->
        <div class="row mb-4">
            <div class="col-md-12 text-center">
                <a href="customers.jsp" class="btn btn-secondary btn-custom">
                    <i class="fas fa-arrow-left"></i> Back to Customers
                </a>
                <a href="dashboard.jsp" class="btn btn-info btn-custom">
                    <i class="fas fa-tachometer-alt"></i> Dashboard
                </a>
                <a href="billing.jsp" class="btn btn-success btn-custom">
                    <i class="fas fa-cash-register"></i> Go to Billing
                </a>
            </div>
        </div>

        <!-- Error Message -->
        <% if (errorMessage != null) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-triangle"></i> <strong>Error:</strong> <%= errorMessage %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <% } %>

        <!-- Success Message -->
        <% if (successMessage != null) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle"></i> <strong>Success:</strong> <%= successMessage %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <% } %>

        <!-- Add Customer Form -->
        <div class="form-card">
            <h4 class="mb-4 text-center">
                <i class="fas fa-user-plus text-primary"></i> Add New Customer to Database
            </h4>
            <p class="text-muted text-center mb-4">Fill in the details to add a new customer to your bookstore</p>

            <form action="CustomerServlet" method="POST" id="addCustomerForm">
                <input type="hidden" name="action" value="add">

                <!-- Customer Name -->
                <div class="mb-3">
                    <label for="customerName" class="form-label">
                        <i class="fas fa-user"></i> Customer Name <span class="text-danger">*</span>
                    </label>
                    <input type="text" class="form-control" id="customerName" name="customer_name"
                           placeholder="Enter customer full name" required maxlength="100">
                    <div class="form-text">Minimum 2 characters required</div>
                </div>

                <!-- Email -->
                <div class="mb-3">
                    <label for="email" class="form-label">
                        <i class="fas fa-envelope"></i> Email Address
                    </label>
                    <input type="email" class="form-control" id="email" name="email"
                           placeholder="customer@example.com" maxlength="100">
                    <div class="form-text">Optional - Will be used for communications</div>
                </div>

                <!-- Phone -->
                <div class="mb-3">
                    <label for="phone" class="form-label">
                        <i class="fas fa-phone"></i> Phone Number
                    </label>
                    <input type="tel" class="form-control" id="phone" name="phone"
                           placeholder="123-456-7890" maxlength="20">
                    <div class="form-text">Optional - Format: 123-456-7890</div>
                </div>

                <!-- Address -->
                <div class="mb-4">
                    <label for="address" class="form-label">
                        <i class="fas fa-map-marker-alt"></i> Address
                    </label>
                    <textarea class="form-control" id="address" name="address" rows="3"
                              placeholder="Enter customer address" maxlength="255"></textarea>
                    <div class="form-text">Optional - Full address for deliveries</div>
                </div>

                <!-- Buttons -->
                <div class="row">
                    <div class="col-md-6">
                        <button type="submit" class="btn btn-primary btn-custom w-100">
                            <i class="fas fa-save"></i> Add Customer
                        </button>
                    </div>
                    <div class="col-md-6">
                        <button type="reset" class="btn btn-outline-secondary btn-custom w-100">
                            <i class="fas fa-undo"></i> Clear Form
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <!-- Quick Add Multiple Customers -->
        <div class="form-card">
            <h5 class="mb-3">
                <i class="fas fa-users"></i> Quick Actions
            </h5>
            <div class="row">
                <div class="col-md-4">
                    <button class="btn btn-outline-info btn-custom w-100" onclick="addSampleCustomer()">
                        <i class="fas fa-magic"></i><br>Add Sample Customer
                    </button>
                </div>
                <div class="col-md-4">
                    <a href="customers.jsp" class="btn btn-outline-primary btn-custom w-100">
                        <i class="fas fa-list"></i><br>View All Customers
                    </a>
                </div>
                <div class="col-md-4">
                    <a href="billing.jsp" class="btn btn-outline-success btn-custom w-100">
                        <i class="fas fa-cash-register"></i><br>Create Bill
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Form validation
        document.getElementById('addCustomerForm').addEventListener('submit', function(e) {
            const customerName = document.getElementById('customerName').value.trim();
            const email = document.getElementById('email').value.trim();
            const phone = document.getElementById('phone').value.trim();

            // Validate customer name
            if (customerName.length < 2) {
                alert('Customer name must be at least 2 characters long');
                e.preventDefault();
                return;
            }

            // Validate email if provided
            if (email && !email.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/)) {
                alert('Please enter a valid email address');
                e.preventDefault();
                return;
            }

            // Validate phone if provided
            if (phone && !phone.match(/^[0-9+\-\s()]{7,15}$/)) {
                alert('Please enter a valid phone number (7-15 digits)');
                e.preventDefault();
                return;
            }

            // Show loading
            const submitBtn = e.target.querySelector('button[type="submit"]');
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Adding Customer...';
            submitBtn.disabled = true;
        });

        // Add sample customer
        function addSampleCustomer() {
            document.getElementById('customerName').value = 'John Doe';
            document.getElementById('email').value = 'john.doe@email.com';
            document.getElementById('phone').value = '555-0123';
            document.getElementById('address').value = '123 Main Street, City, State 12345';
        }

        // Auto-focus on customer name field
        window.onload = function() {
            document.getElementById('customerName').focus();
        };

        // Real-time validation feedback
        document.getElementById('customerName').addEventListener('input', function() {
            const value = this.value.trim();
            const feedback = this.nextElementSibling;

            if (value.length < 2) {
                this.classList.add('is-invalid');
                feedback.textContent = 'Name must be at least 2 characters';
                feedback.classList.add('text-danger');
            } else {
                this.classList.remove('is-invalid');
                this.classList.add('is-valid');
                feedback.textContent = 'Looks good!';
                feedback.classList.remove('text-danger');
                feedback.classList.add('text-success');
            }
        });

        document.getElementById('email').addEventListener('input', function() {
            const value = this.value.trim();

            if (value && !value.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/)) {
                this.classList.add('is-invalid');
            } else {
                this.classList.remove('is-invalid');
                if (value) this.classList.add('is-valid');
            }
        });
    </script>
</body>
</html>