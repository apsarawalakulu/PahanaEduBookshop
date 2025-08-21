<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Invalidate the session
    if (session != null) {
        session.invalidate();
    }

    // Clear any cookies (optional)
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie cookie : cookies) {
            if (cookie.getName().equals("JSESSIONID")) {
                cookie.setValue("");
                cookie.setPath("/");
                cookie.setMaxAge(0);
                response.addCookie(cookie);
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logout - Pahana Edu Bookshop</title>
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
            display: flex;
            align-items: center;
            justify-content: center;
            color: #333;
        }

        .logout-container {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.2);
            padding: 40px;
            text-align: center;
            max-width: 500px;
            width: 90%;
        }

        .logout-icon {
            font-size: 4em;
            color: #28a745;
            margin-bottom: 20px;
        }

        h1 {
            color: #ad1457;
            margin-bottom: 15px;
            font-size: 2em;
        }

        .message {
            color: #666;
            margin-bottom: 30px;
            line-height: 1.6;
        }

        .btn {
            background: linear-gradient(135deg, #e91e63 0%, #ad1457 100%);
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 25px;
            text-decoration: none;
            display: inline-block;
            margin: 10px;
            font-weight: bold;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(233, 30, 99, 0.3);
            text-decoration: none;
            color: white;
        }

        .btn-secondary {
            background: linear-gradient(135deg, #6c757d 0%, #495057 100%);
        }

        .session-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 10px;
            margin: 20px 0;
            font-size: 0.9em;
            color: #666;
        }

        .success-animation {
            animation: fadeIn 1s ease-in-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>
    <div class="logout-container success-animation">
        <div class="logout-icon">
            👋
        </div>

        <h1>Logged Out Successfully!</h1>

        <div class="message">
            <p>Thank you for using Pahana Edu Bookshop Management System.</p>
            <p>Your session has been securely terminated.</p>
        </div>

        <div class="session-info">
            <strong>Session Details:</strong><br>
            Logout Time: <%= new java.util.Date() %><br>
            Session Cleared: ✅ Success
        </div>

        <div>
            <a href="login.jsp" class="btn">
                🔑 Login Again
            </a>
            <a href="index.jsp" class="btn btn-secondary">
                🏠 Home Page
            </a>
        </div>

        <div style="margin-top: 30px; font-size: 0.8em; color: #999;">
            <p>For security reasons, please close your browser if you're on a shared computer.</p>
        </div>
    </div>

    <script>
        // Clear any cached data
        if ('caches' in window) {
            caches.keys().then(function(names) {
                names.forEach(function(name) {
                    caches.delete(name);
                });
            });
        }

        // Clear localStorage (if any)
        if (typeof(Storage) !== "undefined") {
            localStorage.clear();
            sessionStorage.clear();
        }

        // Log logout event
        console.log('User logged out successfully at: ' + new Date().toLocaleString());

        // Optional: Auto-redirect to login after 10 seconds
        // setTimeout(function() {
        //     window.location.href = 'login.jsp';
        // }, 10000);
    </script>
</body>
</html>