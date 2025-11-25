<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>500 - Server Error</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .error-container {
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            min-height: 80vh;
            text-align: center;
        }
        .error-code {
            font-size: 120px;
            font-weight: bold;
            color: #c0392b;
            margin: 0;
        }
        .error-message {
            font-size: 24px;
            color: #333;
            margin: 20px 0;
        }
        .error-description {
            font-size: 16px;
            color: #666;
            margin: 10px 0 30px 0;
        }
        .error-actions {
            display: flex;
            gap: 10px;
            justify-content: center;
        }
    </style>
</head>
<body>
    <%@ include file="../../includes/header.jsp" %>
    
    <div class="error-container">
        <h1 class="error-code">500</h1>
        <h2 class="error-message">Internal Server Error</h2>
        <p class="error-description">
            Something went wrong on our end. Please try again later.
        </p>
        <div class="error-actions">
            <a href="${pageContext.request.contextPath}/videos" class="btn btn-primary">Go to My Videos</a>
            <a href="${pageContext.request.contextPath}/" class="btn btn-secondary">Back to Home</a>
        </div>
    </div>
    
    <%@ include file="../../includes/footer.jsp" %>
</body>
</html>
