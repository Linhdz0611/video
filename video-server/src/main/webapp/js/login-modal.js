/**
 * Login Modal - AJAX Login without page reload
 */

class LoginModal {
    constructor() {
        this.modal = null;
        this.init();
    }

    init() {
        // Create modal HTML
        const modalHTML = `
            <div id="loginModal" class="login-modal" style="display: none;">
                <div class="login-modal-overlay" onclick="loginModal.close()"></div>
                <div class="login-modal-content">
                    <div class="login-modal-header">
                        <h2 id="modalTitle">Đăng Nhập</h2>
                        <button class="login-modal-close" onclick="loginModal.close()">&times;</button>
                    </div>
                    <div class="login-modal-body">
                        <!-- Tab Switching -->
                        <div class="modal-tabs">
                            <button class="modal-tab active" data-tab="login">Đăng Nhập</button>
                            <button class="modal-tab" data-tab="register">Đăng Ký</button>
                        </div>
                        
                        <!-- Messages -->
                        <div id="loginError" class="login-error" style="display: none;"></div>
                        <div id="loginSuccess" class="login-success" style="display: none;"></div>
                        
                        <!-- Login Form -->
                        <form id="loginForm" onsubmit="loginModal.handleLoginSubmit(event)" style="display: block;">
                            <div class="form-group">
                                <label>Tên đăng nhập:</label>
                                <input type="text" name="username" id="loginUsername" required 
                                       placeholder="Nhập tên đăng nhập">
                            </div>
                            <div class="form-group">
                                <label>Mật khẩu:</label>
                                <input type="password" name="password" id="loginPassword" required 
                                       placeholder="Nhập mật khẩu">
                            </div>
                            <button type="submit" class="btn btn-primary btn-block" id="loginSubmitBtn">
                                Đăng Nhập
                            </button>
                        </form>
                        
                        <!-- Register Form -->
                        <form id="registerForm" onsubmit="loginModal.handleRegisterSubmit(event)" style="display: none;">
                            <div class="form-group">
                                <label>Tên đăng nhập:</label>
                                <input type="text" name="username" id="registerUsername" required 
                                       placeholder="Nhập tên đăng nhập">
                            </div>
                            <div class="form-group">
                                <label>Mật khẩu:</label>
                                <input type="password" name="password" id="registerPassword" required 
                                       placeholder="Nhập mật khẩu (ít nhất 6 ký tự)">
                            </div>
                            <div class="form-group">
                                <label>Xác nhận mật khẩu:</label>
                                <input type="password" name="confirmPassword" id="registerConfirmPassword" required 
                                       placeholder="Nhập lại mật khẩu">
                            </div>
                            <button type="submit" class="btn btn-primary btn-block" id="registerSubmitBtn">
                                Đăng Ký
                            </button>
                        </form>
                        
                        <div class="login-help" id="loginHelp">
                            <p>Tài khoản mặc định:</p>
                            <p><strong>Admin:</strong> admin / admin123</p>
                            <p><strong>User:</strong> testuser / user123</p>
                        </div>
                    </div>
                </div>
            </div>
        `;
        
        // Append to body
        document.body.insertAdjacentHTML('beforeend', modalHTML);
        this.modal = document.getElementById('loginModal');
        
        // Setup tab switching
        document.querySelectorAll('.modal-tab').forEach(btn => {
            btn.addEventListener('click', (e) => {
                this.switchTab(e.target.dataset.tab);
            });
        });
    }
    
    switchTab(tab) {
        // Update active tab button
        document.querySelectorAll('.modal-tab').forEach(btn => {
            btn.classList.toggle('active', btn.dataset.tab === tab);
        });
        
        // Update modal title
        document.getElementById('modalTitle').textContent = 
            tab === 'login' ? 'Đăng Nhập' : 'Đăng Ký';
        
        // Show/hide forms
        document.getElementById('loginForm').style.display = 
            tab === 'login' ? 'block' : 'none';
        document.getElementById('registerForm').style.display = 
            tab === 'register' ? 'block' : 'none';
        
        // Show/hide login help (only for login tab)
        const loginHelp = document.getElementById('loginHelp');
        if (loginHelp) {
            loginHelp.style.display = tab === 'login' ? 'block' : 'none';
        }
        
        // Clear messages
        this.hideError();
        this.hideSuccess();
    }

    open(tab = 'login') {
        if (this.modal) {
            this.modal.style.display = 'flex';
            document.body.style.overflow = 'hidden';
            // Switch to specified tab (default is login)
            this.switchTab(tab);
            // Focus on username input
            setTimeout(() => {
                const targetTab = tab === 'register' ? 'register' : 'login';
                const usernameInput = document.getElementById(targetTab + 'Username');
                if (usernameInput) usernameInput.focus();
            }, 100);
        }
    }

    close() {
        if (this.modal) {
            this.modal.style.display = 'none';
            document.body.style.overflow = '';
            // Clear forms
            const loginForm = document.getElementById('loginForm');
            const registerForm = document.getElementById('registerForm');
            if (loginForm) loginForm.reset();
            if (registerForm) registerForm.reset();
            this.hideError();
            this.hideSuccess();
        }
    }

    showError(message) {
        const errorDiv = document.getElementById('loginError');
        if (errorDiv) {
            errorDiv.textContent = message;
            errorDiv.style.display = 'block';
        }
    }

    hideError() {
        const errorDiv = document.getElementById('loginError');
        if (errorDiv) {
            errorDiv.style.display = 'none';
        }
    }
    
    showSuccess(message) {
        const successDiv = document.getElementById('loginSuccess');
        if (successDiv) {
            successDiv.textContent = message;
            successDiv.style.display = 'block';
        }
    }
    
    hideSuccess() {
        const successDiv = document.getElementById('loginSuccess');
        if (successDiv) {
            successDiv.style.display = 'none';
        }
    }

    async handleLoginSubmit(event) {
        event.preventDefault();
        
        const username = document.getElementById('loginUsername').value.trim();
        const password = document.getElementById('loginPassword').value;
        const submitBtn = document.getElementById('loginSubmitBtn');
        const originalText = submitBtn.textContent;
        
        // Validate
        if (!username || !password) {
            this.showError('Vui lòng nhập đầy đủ thông tin');
            return;
        }
        
        // Disable button
        submitBtn.disabled = true;
        submitBtn.textContent = 'Đang đăng nhập...';
        this.hideError();
        
        try {
            // AJAX login - Use URLSearchParams instead of FormData
            const params = new URLSearchParams();
            params.append('username', username);
            params.append('password', password);
            
            // Get context path - try to get from global variable first, otherwise calculate
            let contextPath = '';
            if (typeof window.CONTEXT_PATH !== 'undefined') {
                contextPath = window.CONTEXT_PATH;
            } else {
                // Calculate from current location
                const pathParts = window.location.pathname.split('/').filter(p => p);
                contextPath = pathParts.length > 0 ? '/' + pathParts[0] : '';
            }
            
            const response = await fetch(contextPath + '/login', {
                method: 'POST',
                headers: {
                    'X-Requested-With': 'XMLHttpRequest',
                    'Accept': 'application/json',
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                },
                body: params.toString()
            });
            
            // Check if response is OK
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            
            const data = await response.json();
            
            if (data.success) {
                // Success - close modal and update UI
                this.close();
                
                // Update header
                this.updateHeader(data.user);
                
                // Show success message using built-in method
                const tempSuccess = document.createElement('div');
                tempSuccess.className = 'temp-success-message';
                tempSuccess.textContent = 'Đăng nhập thành công!';
                tempSuccess.style.cssText = `
                    position: fixed;
                    top: 20px;
                    right: 20px;
                    background: linear-gradient(135deg, #10b981, #059669);
                    color: white;
                    padding: 1rem 1.5rem;
                    border-radius: 12px;
                    box-shadow: 0 5px 20px rgba(16, 185, 129, 0.4);
                    z-index: 10000;
                    animation: slideIn 0.3s;
                    font-weight: 600;
                `;
                document.body.appendChild(tempSuccess);
                
                // Reload page to update all content
                setTimeout(() => {
                    window.location.reload();
                }, 500);
            } else {
                // Error
                this.showError(data.message || 'Đăng nhập thất bại');
                submitBtn.disabled = false;
                submitBtn.textContent = originalText;
            }
        } catch (error) {
            console.error('Login error:', error);
            console.error('Error details:', {
                message: error.message,
                stack: error.stack,
                url: window.location.href
            });
            
            // Better error message
            let errorMsg = 'Lỗi kết nối. Vui lòng thử lại.';
            if (error.message && error.message.includes('JSON')) {
                errorMsg = 'Lỗi xử lý phản hồi từ server. Vui lòng kiểm tra console.';
            } else if (error.message && error.message.includes('HTTP')) {
                errorMsg = 'Lỗi kết nối đến server. Vui lòng kiểm tra kết nối mạng.';
            }
            
            this.showError(errorMsg);
            submitBtn.disabled = false;
            submitBtn.textContent = originalText;
        }
    }
    
    async handleRegisterSubmit(event) {
        event.preventDefault();
        
        const username = document.getElementById('registerUsername').value.trim();
        const password = document.getElementById('registerPassword').value;
        const confirmPassword = document.getElementById('registerConfirmPassword').value;
        const submitBtn = document.getElementById('registerSubmitBtn');
        const originalText = submitBtn.textContent;
        
        // Validate
        if (!username || !password || !confirmPassword) {
            this.showError('Vui lòng nhập đầy đủ thông tin');
            return;
        }
        
        if (password.length < 6) {
            this.showError('Mật khẩu phải có ít nhất 6 ký tự');
            return;
        }
        
        if (password !== confirmPassword) {
            this.showError('Mật khẩu xác nhận không khớp');
            return;
        }
        
        // Disable button
        submitBtn.disabled = true;
        submitBtn.textContent = 'Đang đăng ký...';
        this.hideError();
        this.hideSuccess();
        
        try {
            // AJAX register
            const params = new URLSearchParams();
            params.append('username', username);
            params.append('password', password);
            params.append('confirmPassword', confirmPassword);
            
            // Get context path
            let contextPath = '';
            if (typeof window.CONTEXT_PATH !== 'undefined') {
                contextPath = window.CONTEXT_PATH;
            } else {
                const pathParts = window.location.pathname.split('/').filter(p => p);
                contextPath = pathParts.length > 0 ? '/' + pathParts[0] : '';
            }
            
            const response = await fetch(contextPath + '/register', {
                method: 'POST',
                headers: {
                    'X-Requested-With': 'XMLHttpRequest',
                    'Accept': 'application/json',
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                },
                body: params.toString()
            });
            
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            
            const data = await response.json();
            
            if (data.success) {
                // Success - show message and switch to login
                this.showSuccess('Đăng ký thành công! Vui lòng đăng nhập.');
                
                // Clear register form
                document.getElementById('registerForm').reset();
                
                // Switch to login tab after 2 seconds
                setTimeout(() => {
                    this.switchTab('login');
                }, 2000);
            } else {
                // Error
                this.showError(data.message || 'Đăng ký thất bại');
                submitBtn.disabled = false;
                submitBtn.textContent = originalText;
            }
        } catch (error) {
            console.error('Register error:', error);
            
            let errorMsg = 'Lỗi kết nối. Vui lòng thử lại.';
            if (error.message && error.message.includes('JSON')) {
                errorMsg = 'Lỗi xử lý phản hồi từ server.';
            } else if (error.message && error.message.includes('HTTP')) {
                errorMsg = 'Lỗi kết nối đến server.';
            }
            
            this.showError(errorMsg);
            submitBtn.disabled = false;
            submitBtn.textContent = originalText;
        }
    }

    updateHeader(user) {
        const userActions = document.querySelector('.user-actions');
        if (userActions && user) {
            let contextPath = '';
            if (typeof window.CONTEXT_PATH !== 'undefined') {
                contextPath = window.CONTEXT_PATH;
            } else {
                const pathParts = window.location.pathname.split('/').filter(p => p);
                contextPath = pathParts.length > 0 ? '/' + pathParts[0] : '';
            }
            userActions.innerHTML = `
                <a href="${contextPath}/upload" class="btn-upload">📤 Upload</a>
                <span class="user-name">${user.username}</span>
                <a href="${contextPath}/logout" class="btn-logout" onclick="event.preventDefault(); handleLogout();">Đăng xuất</a>
            `;
        }
    }
}

// Initialize global instance
let loginModal;
document.addEventListener('DOMContentLoaded', () => {
    loginModal = new LoginModal();
});

