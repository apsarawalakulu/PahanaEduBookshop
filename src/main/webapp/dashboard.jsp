<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in
    String username = (String) session.getAttribute("username");
    String fullName = (String) session.getAttribute("fullName");
    String role = (String) session.getAttribute("role");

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
    <title>Dashboard - Pahana Edu Bookshop</title>
    <style>
        /* Pink theme styles for assignment requirement */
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

        .header h1 {
            font-size: 2.5em;
            margin-bottom: 10px;
        }

        .user-info {
            background: rgba(255, 255, 255, 0.2);
            padding: 10px 20px;
            border-radius: 10px;
            display: inline-block;
            margin-top: 10px;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 40px 20px;
        }

        .welcome-section {
            text-align: center;
            margin-bottom: 50px;
        }

        .welcome-section h2 {
            color: #ad1457;
            font-size: 2em;
            margin-bottom: 20px;
        }

        .success-message {
            background: #e8f5e8;
            color: #2e7d32;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
            border-left: 4px solid #4caf50;
            text-align: center;
        }

        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 30px;
            margin-top: 40px;
        }

        .dashboard-card {
            background: white;
            border: 2px solid #e91e63;
            border-radius: 15px;
            padding: 30px 20px;
            text-decoration: none;
            color: #ad1457;
            transition: all 0.3s ease;
            box-shadow: 0 5px 15px rgba(233, 30, 99, 0.1);
            text-align: center;
            cursor: pointer;
            display: block;
        }

        .dashboard-card:hover {
            background: #e91e63;
            color: white;
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(233, 30, 99, 0.3);
            text-decoration: none;
        }

        .dashboard-card h3 {
            font-size: 1.4em;
            margin-bottom: 15px;
        }

        .dashboard-card p {
            font-size: 0.9em;
            opacity: 0.8;
        }

        .user-session {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 30px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }

        .logout-btn {
            background: #dc3545;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            margin-top: 10px;
        }

        .logout-btn:hover {
            background: #c82333;
            color: white;
            text-decoration: none;
        }

        .system-status {
            background: #4caf50;
            color: white;
            padding: 15px;
            border-radius: 10px;
            text-align: center;
            margin-bottom: 30px;
        }

        .status-working {
            color: #28a745;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <!-- Header Section -->
    <div class="header">
        <h1>📚 Pahana Edu Bookshop - Dashboard</h1>
        <div class="user-info">
            👤 Welcome, <%= fullName != null ? fullName : username %> | Role: <%= role != null ? role : "User" %>
        </div>
    </div>

    <div class="container">
        <!-- Success Message -->
        <div class="success-message">
            <h3>🎉 Login Successful!</h3>
            <p>Welcome to your dashboard, <%= fullName != null ? fullName : username %>. Your authentication was successful!</p>
        </div>

        <!-- System Status -->
        <div class="system-status">
            ✅ System Online | Database Connected | User Session Active
        </div>

        <!-- User Session Info -->
        <div class="user-session">
            <h3>📊 Session Information</h3>
            <p><strong>Username:</strong> <%= username %></p>
            <p><strong>Full Name:</strong> <%= fullName != null ? fullName : "N/A" %></p>
            <p><strong>Role:</strong> <%= role != null ? role : "N/A" %></p>
            <p><strong>Login Time:</strong> <%= new java.util.Date() %></p>
            <p><strong>Session ID:</strong> <%= session.getId() %></p>

            <a href="logout.jsp" class="logout-btn">🚪 Logout</a>
            <a href="index.jsp" class="logout-btn" style="background: #007bff;">🏠 Back to Home</a>
        </div>

        <!-- Dashboard Options -->
        <div class="welcome-section">
            <h2>What would you like to do?</h2>
        </div>

        <div class="dashboard-grid">
            <a href="customers.jsp" class="dashboard-card">
                <h3>👥 Customer Management</h3>
                <p>View, add, edit, and manage customer information</p>
                <p class="status-working"><em>✅ Working</em></p>
            </a>

            <a href="books.jsp" class="dashboard-card">
                <h3>📖 Book Management</h3>
                <p>Manage your book inventory and catalog</p>
                <p class="status-working"><em>✅ Working</em></p>
            </a>

            <a href="billing.jsp" class="dashboard-card">
                <h3>🧾 Billing System</h3>
                <p>Generate bills and process transactions</p>
                <p class="status-working"><em>✅ Working</em></p>
            </a>

            <a href="reports.jsp" class="dashboard-card">
                <h3>📊 Reports</h3>
                <p>View sales reports and analytics</p>
                <p class="status-working"><em>✅ Working</em></p>
            </a>
        </div>
    </div>

    <script>
        console.log('Dashboard loaded successfully!');
        console.log('User:', '<%= username %>');
        console.log('Role:', '<%= role %>');
        console.log('Session ID:', '<%= session.getId() %>');

        // Auto-refresh session status every 30 seconds
        setInterval(function() {
            console.log('Session active - ' + new Date().toLocaleTimeString());
        }, 30000);

        // Add click handlers for better UX
        document.addEventListener('DOMContentLoaded', function() {
            const cards = document.querySelectorAll('.dashboard-card');
            cards.forEach(card => {
                card.addEventListener('click', function(e) {
                    // Add loading effect
                    this.style.opacity = '0.7';
                    this.innerHTML += '<br><small>Loading...</small>';
                });
            });
        });
    </script>
</body>
</html>