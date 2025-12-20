<!-- ============================================ -->
<!-- register.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Đăng Ký - Video Processing</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .register-box {
            max-width: 450px;
            margin: 50px auto;
            padding: 40px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
        }
        
        .register-box h1 {
            text-align: center;
            color: #4A90E2;
            margin-bottom: 10px;
        }
        
        .register-box h2 {
            text-align: center;
            color: #333;
            margin-bottom: 30px;
            font-weight: 400;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: 500;
        }
        
        .form-group input {
            width: 100%;
            padding: 12px;
            border: 2px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        .form-group input:focus {
            outline: none;
            border-color: #4A90E2;
        }
        
        .password-strength {
            margin-top: 5px;
            font-size: 12px;
            color: #666;
        }
        
        .password-strength.weak {
            color: #dc3545;
        }
        
        .password-strength.medium {
            color: #ffc107;
        }
        
        .password-strength.strong {
            color: #28a745;
        }
        
        .btn-register {
            width: 100%;
            padding: 14px;
            background: #4A90E2;
            color: white;
            border: none;
            border-radius: 6px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background 0.3s;
            margin-top: 10px;
        }
        
        .btn-register:hover {
            background: #5568d3;
        }
        
        .btn-register:disabled {
            background: #ccc;
            cursor: not-allowed;
        }
        
        .login-link {
            text-align: center;
            margin-top: 20px;
            color: #666;
        }
        
        .login-link a {
            color: #4A90E2;
            text-decoration: none;
            font-weight: 500;
        }
        
        .login-link a:hover {
            text-decoration: underline;
        }
        
        .error {
            background: #fee;
            color: #c33;
            padding: 12px;
            border-radius: 6px;
            margin-bottom: 20px;
            border-left: 4px solid #c33;
        }
        
        .success {
            background: #efe;
            color: #3c3;
            padding: 12px;
            border-radius: 6px;
            margin-bottom: 20px;
            border-left: 4px solid #3c3;
        }
    </style>
</head>
<body>
<div class="container">
    <div class="register-box">
        <h1>Video Processing System</h1>
        <h2>Đăng Ký Tài Khoản</h2>

        <% if (request.getAttribute("error") != null) { %>
        <div class="error">
            <%= request.getAttribute("error") %>
        </div>
        <% } %>
        
        <% if (request.getAttribute("success") != null) { %>
        <div class="success">
            <%= request.getAttribute("success") %>
            <br><a href="${pageContext.request.contextPath}/login" style="color: #4A90E2; text-decoration: underline;">Đăng nhập ngay</a>
        </div>
        <% } %>

        <form id="registerForm" method="post" action="${pageContext.request.contextPath}/register">
            <div class="form-group">
                <label>Tên đăng nhập: *</label>
                <input type="text" name="username" id="username" required minlength="3" maxlength="50" 
                       pattern="[a-zA-Z0-9_]+" title="Chỉ chứa chữ cái, số và dấu gạch dưới">
                <small style="color: #666; font-size: 12px;">Tối thiểu 3 ký tự, chỉ chứa chữ cái, số và _</small>
            </div>

            <div class="form-group">
                <label>Email (tùy chọn):</label>
                <input type="email" name="email" id="email">
            </div>

            <div class="form-group">
                <label>Mật khẩu: *</label>
                <input type="password" name="password" id="password" required minlength="8">
                <div id="passwordStrength" class="password-strength"></div>
                <small style="color: #666; font-size: 12px;">Tối thiểu 8 ký tự, có chữ cái và số</small>
            </div>

            <div class="form-group">
                <label>Xác nhận mật khẩu: *</label>
                <input type="password" name="confirmPassword" id="confirmPassword" required>
                <div id="passwordMatch" style="margin-top: 5px; font-size: 12px;"></div>
            </div>

            <button type="submit" class="btn-register" id="submitBtn">Đăng Ký</button>
        </form>

        <div class="login-link">
            Đã có tài khoản? <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
        </div>
    </div>
</div>

<script>
    const passwordInput = document.getElementById('password');
    const confirmPasswordInput = document.getElementById('confirmPassword');
    const passwordStrength = document.getElementById('passwordStrength');
    const passwordMatch = document.getElementById('passwordMatch');
    const submitBtn = document.getElementById('submitBtn');
    const form = document.getElementById('registerForm');
    
    // Check password strength
    passwordInput.addEventListener('input', function() {
        const password = this.value;
        let strength = '';
        let strengthClass = '';
        
        if (password.length === 0) {
            strength = '';
        } else if (password.length < 8) {
            strength = 'Mật khẩu quá ngắn (tối thiểu 8 ký tự)';
            strengthClass = 'weak';
        } else if (!/[a-zA-Z]/.test(password) || !/[0-9]/.test(password)) {
            strength = 'Mật khẩu cần có cả chữ cái và số';
            strengthClass = 'weak';
        } else if (password.length < 10) {
            strength = 'Mật khẩu trung bình';
            strengthClass = 'medium';
        } else {
            strength = 'Mật khẩu mạnh';
            strengthClass = 'strong';
        }
        
        passwordStrength.textContent = strength;
        passwordStrength.className = 'password-strength ' + strengthClass;
    });
    
    // Check password match
    confirmPasswordInput.addEventListener('input', function() {
        const password = passwordInput.value;
        const confirm = this.value;
        
        if (confirm.length === 0) {
            passwordMatch.textContent = '';
            passwordMatch.style.color = '';
        } else if (password === confirm) {
            passwordMatch.textContent = '✓ Mật khẩu khớp';
            passwordMatch.style.color = '#28a745';
        } else {
            passwordMatch.textContent = '✗ Mật khẩu không khớp';
            passwordMatch.style.color = '#dc3545';
        }
    });
    
    // Form validation
    form.addEventListener('submit', function(e) {
        const username = document.getElementById('username').value.trim();
        const password = passwordInput.value;
        const confirmPassword = confirmPasswordInput.value;
        
        if (username.length < 3) {
            e.preventDefault();
            alert('Tên đăng nhập phải có ít nhất 3 ký tự');
            return false;
        }
        
        if (password.length < 8) {
            e.preventDefault();
            alert('Mật khẩu phải có ít nhất 8 ký tự');
            return false;
        }
        
        if (!/[a-zA-Z]/.test(password) || !/[0-9]/.test(password)) {
            e.preventDefault();
            alert('Mật khẩu phải có cả chữ cái và số');
            return false;
        }
        
        if (password !== confirmPassword) {
            e.preventDefault();
            alert('Mật khẩu xác nhận không khớp');
            return false;
        }
        
        submitBtn.disabled = true;
        submitBtn.textContent = 'Đang đăng ký...';
    });
</script>
</body>
</html>

