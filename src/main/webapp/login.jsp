<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Pahana Edu Bookshop</title>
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
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .login-container {
            background: white;
            padding: 40px;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.2);
            width: 100%;
            max-width: 400px;
        }

        .login-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .login-header h1 {
            color: #ad1457;
            font-size: 2em;
            margin-bottom: 10px;
        }

        .login-header p {
            color: #666;
            font-size: 0.9em;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #ad1457;
            font-weight: bold;
        }

        .form-group input {
            width: 100%;
            padding: 12px;
            border: 2px solid #f8d7da;
            border-radius: 8px;
            font-size: 1em;
            transition: border-color 0.3s ease;
        }

        .form-group input:focus {
            outline: none;
            border-color: #e91e63;
        }

        .login-button {
            width: 100%;
            background: linear-gradient(135deg, #e91e63 0%, #ad1457 100%);
            color: white;
            padding: 12px;
            border: none;
            border-radius: 8px;
            font-size: 1.1em;
            font-weight: bold;
            cursor: pointer;
            transition: transform 0.2s ease;
        }

        .login-button:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(233, 30, 99, 0.3);
        }

        .login-button:disabled {
            opacity: 0.7;
            cursor: not-allowed;
            transform: none;
        }

        .error-message {
            background: #ffebee;
            color: #c62828;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 20px;
            border-left: 4px solid #e91e63;
        }

        .success-message {
            background: #e8f5e8;
            color: #2e7d32;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 20px;
            border-left: 4px solid #4caf50;
        }

        .back-link {
            text-align: center;
            margin-top: 20px;
        }

        .back-link a {
            color: #ad1457;
            text-decoration: none;
            font-weight: bold;
        }

        .back-link a:hover {
            text-decoration: underline;
        }

        .demo-info {
            background: #e8f5e8;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #4caf50;
        }

        .demo-info h4 {
            color: #2e7d32;
            margin-bottom: 8px;
        }

        .demo-info p {
            color: #388e3c;
            font-size: 0.9em;
            margin: 2px 0;
        }

        .debug-info {
            background: #fff3cd;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 20px;
            border-left: 4px solid #ffc107;
            font-size: 0.8em;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-header">
            <h1>🔐 Login</h1>
            <p>Pahana Edu Bookshop System</p>
        </div>

        <!-- Debug info -->
        <div class="debug-info">
            <strong>Debug:</strong> Form will submit to LoginServlet<br>
            Server: <%= request.getServerName() %>:<%= request.getServerPort() %><br>
            Context: <%= request.getContextPath() %>
        </div>

        <!-- Demo credentials info for assignment testing -->
        <div class="demo-info">
            <h4>Demo Credentials (for testing):</h4>
            <p><strong>Admin:</strong> admin / admin123</p>
            <p><strong>User:</strong> user1 / user123</p>
        </div>

        <!-- Display error message if login fails -->
        <%
            String errorMessage = (String) request.getAttribute("errorMessage");
            if (errorMessage != null && !errorMessage.isEmpty()) {
        %>
            <div class="error-message">
                ⚠️ <%= errorMessage %>
            </div>
        <% } %>

        <!-- Display success message if any -->
        <%
            String successMessage = (String) request.getAttribute("successMessage");
            if (successMessage != null && !successMessage.isEmpty()) {
        %>
            <div class="success-message">
                ✅ <%= successMessage %>
            </div>
        <% } %>

        <!-- Login form - Updated with better action mapping -->
        <form action="<%= request.getContextPath() %>/LoginServlet" method="post" id="loginForm">
            <div class="form-group">
                <label for="username">Username:</label>
                <input type="text" id="username" name="username" required
                       placeholder="Enter your username"
                       value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>">
            </div>

            <div class="form-group">
                <label for="password">Password:</label>
                <input type="password" id="password" name="password" required
                       placeholder="Enter your password">
            </div>

            <button type="submit" class="login-button" id="loginBtn">
                🚀 Login to System
            </button>
        </form>

        <div class="back-link">
            <a href="index.jsp">← Back to Home</a>
        </div>
    </div>

    <script>
        // Enhanced JavaScript for debugging and UX
        document.addEventListener('DOMContentLoaded', function() {
            const form = document.getElementById('loginForm');
            const usernameInput = document.getElementById('username');
            const passwordInput = document.getElementById('password');
            const loginBtn = document.getElementById('loginBtn');

            // Focus on username field when page loads
            usernameInput.focus();

            // Form submission with debugging
            form.addEventListener('submit', function(e) {
                const username = usernameInput.value.trim();
                const password = passwordInput.value.trim();

                console.log('Form submission started...');
                console.log('Username:', username);
                console.log('Password length:', password.length);
                console.log('Form action:', form.action);

                if (username === '' || password === '') {
                    e.preventDefault();
                    alert('Please enter both username and password!');
                    return false;
                }

                // Show loading state
                loginBtn.innerHTML = '🔄 Logging in...';
                loginBtn.disabled = true;

                // Debug: Log form data
                const formData = new FormData(form);
                console.log('Form data being sent:');
                for (let [key, value] of formData.entries()) {
                    console.log(key + ': ' + value);
                }

                // Re-enable button after 5 seconds as fallback
                setTimeout(function() {
                    loginBtn.innerHTML = '🚀 Login to System';
                    loginBtn.disabled = false;
                }, 5000);
            });

            // Auto-focus next field on Enter
            usernameInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    e.preventDefault();
                    passwordInput.focus();
                }
            });

            // Debug button for testing
            const debugBtn = document.createElement('button');
            debugBtn.type = 'button';
            debugBtn.textContent = '🔍 Test Connection';
            debugBtn.style.cssText = 'width: 100%; margin-top: 10px; padding: 8px; background: #2196f3; color: white; border: none; border-radius: 4px; cursor: pointer;';
            debugBtn.onclick = function() {
                console.log('Testing servlet connection...');
                fetch('<%= request.getContextPath() %>/LoginServlet', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: 'username=admin&password=admin123'
                })
                .then(response => {
                    console.log('Response status:', response.status);
                    console.log('Response headers:', response.headers);
                    return response.text();
                })
                .then(data => {
                    console.log('Response data:', data);
                    alert('Check console for response details');
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Error: ' + error.message);
                });
            };

            form.parentNode.insertBefore(debugBtn, form.nextSibling);

            console.log('Login page loaded successfully!');
            console.log('Context path:', '<%= request.getContextPath() %>');
        });
    </script>
</body>
</html>