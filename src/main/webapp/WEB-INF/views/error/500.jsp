<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>服务暂时休息 | 心屿</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="error-page">
<main class="error-card">
    <span class="error-mark"><i data-lucide="cloud-sun"></i></span>
    <p class="page-kicker">500 · 服务喘了口气</p>
    <h1>这里暂时没有准备好</h1>
    <p>请稍后再试。如果问题持续出现，请联系心理健康中心。</p>
    <a class="button button-primary" href="${pageContext.request.contextPath}/">回到首页</a>
</main>
<script src="${pageContext.request.contextPath}/assets/js/lucide.min.js"></script>
<script>window.addEventListener('DOMContentLoaded', () => lucide.createIcons());</script>
</body>
</html>
