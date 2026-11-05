<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>页面没有找到 | 心屿</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="error-page">
<main class="error-card">
    <span class="error-mark"><i data-lucide="map-pin-off"></i></span>
    <p class="page-kicker">404 · 走丢了一小步</p>
    <h1>这个页面暂时不在这里</h1>
    <p>回到熟悉的入口，继续今天的对话。</p>
    <a class="button button-primary" href="${pageContext.request.contextPath}/">回到首页</a>
</main>
<script src="${pageContext.request.contextPath}/assets/js/lucide.min.js"></script>
<script>window.addEventListener('DOMContentLoaded', () => lucide.createIcons());</script>
</body>
</html>
