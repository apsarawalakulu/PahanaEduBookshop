<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pahana Edu Bookshop - Home</title>
    <style>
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
            padding: 30px 0;
            text-align: center;
            box-shadow: 0 4px 15px rgba(233, 30, 99, 0.3);
        }

        .header h1 {
            font-size: 3em;
            margin-bottom: 10px;
        }

        .header p {
            font-size: 1.2em;
            opacity: 0.9;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 50px 20px;
        }

        .welcome-section {
            text-align: center;
            margin-bottom: 60px;
        }

        .welcome-section h2 {
            color: #ad1457;
            font-size: 2.5em;
            margin-bottom: 20px;
        }

        .status-online {
            background: #28a745;
            color: white;
            padding: 12px 25px;
            border-radius: 25px;
            display: inline-block;
            margin-bottom: 30px;
            font-weight: bold;
        }

        .description {
            font-size: 1.1em;
            line-height: 1.6;
            color: #666;
            max-width: 800px;
            margin: 0 auto;
        }

        .features-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 30px;
            margin: 50px 0;
        }

        .feature-card {
            background: white;
            border-radius: 15px;
            padding: 30px 25px;
            box-shadow: 0 8px 25px rgba(233, 30, 99, 0.1);
            transition: all 0.3s ease;
            border: 2px solid transparent;
            text-align: center;
            position: relative;
        }

        .feature-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(233, 30, 99, 0.2);
            border-color: #e91e63;
        }

        .feature-card.primary {
            background: linear-gradient(135deg, #e91e63 0%, #ad1457 100%);
            color: white;
        }

        .feature-card.primary:hover {
            transform: translateY(-8px);
            box-shadow: 0 20px 40px rgba(233, 30, 99, 0.3);
        }

        .feature-card h3 {
            font-size: 1.5em;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .feature-card p {
            margin-bottom: 15px;
            opacity: 0.8;
        }

        .status-badge {
            display: inline-block;
            padding: 6px 15px;
            border-radius: 20px;
            font-size: 0.8em;
            font-weight: bold;
            text-transform: uppercase;
        }

        .status-working {
            background: #28a745;
            color: white;
        }

        .status-coming {
            background: #ffc107;
            color: #856404;
        }

        .system-features {
            background: white;
            border-radius: 15px;
            padding: 40px;
            margin: 50px 0;
            box-shadow: 0 8px 25px rgba(0,0,0,0.1);
        }

        .system-features h2 {
            text-align: center;
            color: #ad1457;
            margin-bottom: 40px;
            font-size: 2.2em;
        }

        .features-small-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 25px;
        }

        .small-feature {
            background: #f8f9fa;
            padding: 25px;
            border-radius: 12px;
            text-align: center;
            border-left: 4px solid #e91e63;
        }

        .small-feature h4 {
            color: #ad1457;
            margin-bottom: 10px;
            font-size: 1.2em;
        }

        .small-feature p {
            color: #666;
            font-size: 0.9em;
        }

        .footer {
            background: linear-gradient(135deg, #ad1457 0%, #6a1b3a 100%);
            color: white;
            text-align: center;
            padding: 25px 0;
            margin-top: 50px;
        }

        .footer p {
            opacity: 0.9;
        }

        .btn {
            display: inline-block;
            padding: 12px 30px;
            background: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 25px;
            font-weight: bold;
            transition: all 0.3s ease;
            margin-top: 15px;
        }

        .btn:hover {
            background: #218838;
            transform: translateY(-2px);
            text-decoration: none;
            color: white;
        }

        .stats-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin: 40px 0;
        }

        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 25px;
            border-radius: 12px;
            text-align: center;
        }

        .stat-number {
            font-size: 2.5em;
            font-weight: bold;
            margin-bottom: 5px;
        }

        .stat-label {
            opacity: 0.9;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <h1>📚 Pahana Edu Bookshop</h1>
        <p>Your Complete Educational Bookstore Management System</p>
    </div>

    <div class="container">
        <!-- Welcome Section -->
        <div class="welcome-section">
            <h2>Welcome to Pahana Edu Bookshop!</h2>
            <div class="status-online">
                ✅ System Online - Ready for Use
            </div>
            <div class="description">
                Welcome to our comprehensive online bookshop management system. Manage your bookstore operations efficiently with our user-friendly interface. Browse books, manage customers, process transactions, and generate reports seamlessly.
            </div>
        </div>

        <!-- Statistics -->
        <div class="stats-section">
            <div class="stat-card">
                <div class="stat-number">100%</div>
                <div class="stat-label">System Ready</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">8</div>
                <div class="stat-label">Features Available</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">24/7</div>
                <div class="stat-label">Always Online</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">∞</div>
                <div class="stat-label">Possibilities</div>
            </div>
        </div>

        <!-- Main Features -->
        <div class="features-grid">
            <div class="feature-card primary">
                <h3>🔑 Login</h3>
                <p>Access the system with your credentials</p>
                <span class="status-badge status-working">✅ WORKING</span>
                <a href="login.jsp" class="btn">Enter System</a>
            </div>

            <div class="feature-card">
                <h3>👥 Customer Management</h3>
                <p>Add, edit, and manage customer information</p>
                <span class="status-badge status-working">✅ WORKING</span>
            </div>

            <div class="feature-card">
                <h3>📖 Book Management</h3>
                <p>Manage your book inventory and catalog</p>
                <span class="status-badge status-working">✅ WORKING</span>
            </div>

            <div class="feature-card">
                <h3>🧾 Billing System</h3>
                <p>Generate bills and process transactions</p>
                <span class="status-badge status-working">✅ WORKING</span>
            </div>
        </div>

        <!-- System Features -->
        <div class="system-features">
            <h2>🚀 System Features</h2>
            <div class="features-small-grid">
                <div class="small-feature">
                    <h4>📊 Dashboard</h4>
                    <p>Comprehensive overview of all operations with real-time statistics</p>
                </div>

                <div class="small-feature">
                    <h4>🔍 Search</h4>
                    <p>Find books and customers quickly with advanced search functionality</p>
                </div>

                <div class="small-feature">
                    <h4>💰 Billing</h4>
                    <p>Calculate bills with automatic tax and discount calculations</p>
                </div>

                <div class="small-feature">
                    <h4>🖨️ Print</h4>
                    <p>Generate professional invoices and receipts for customers</p>
                </div>

                <div class="small-feature">
                    <h4>📈 Reports</h4>
                    <p>Detailed sales analytics and business intelligence reports</p>
                </div>

                <div class="small-feature">
                    <h4>📦 Inventory</h4>
                    <p>Automatic stock management with real-time updates</p>
                </div>

                <div class="small-feature">
                    <h4>🔐 Security</h4>
                    <p>Secure user authentication and session management</p>
                </div>

                <div class="small-feature">
                    <h4>💾 Database</h4>
                    <p>Reliable MySQL database with complete CRUD operations</p>
                </div>
            </div>
        </div>

        <!-- Quick Access -->
        <div class="welcome-section">
            <h2>🎯 Quick Access</h2>
            <p style="margin-bottom: 30px;">Get started with your bookshop management system</p>
            <a href="login.jsp" class="btn" style="font-size: 1.2em; padding: 15px 40px;">
                🚀 Launch System
            </a>
        </div>
    </div>

    <!-- Footer -->
    <div class="footer">
        <p>© 2025 Pahana Edu Bookshop | Complete Management System | Java EE Web Application</p>
    </div>

    <script>
        // Add smooth scrolling and animations
        document.addEventListener('DOMContentLoaded', function() {
            // Animate feature cards on scroll
            const cards = document.querySelectorAll('.feature-card, .small-feature');

            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.style.opacity = '1';
                        entry.target.style.transform = 'translateY(0)';
                    }
                });
            });

            cards.forEach(card => {
                card.style.opacity = '0';
                card.style.transform = 'translateY(20px)';
                card.style.transition = 'all 0.6s ease';
                observer.observe(card);
            });

            // Log system status
            console.log('🎉 Pahana Edu Bookshop System Ready!');
            console.log('✅ All features operational');
            console.log('📊 Dashboard: Ready');
            console.log('👥 Customer Management: Ready');
            console.log('📖 Book Management: Ready');
            console.log('🧾 Billing System: Ready');
            console.log('📈 Reports: Ready');
            console.log('🖨️ Printing: Ready');
        });
    </script>
</body>
</html>