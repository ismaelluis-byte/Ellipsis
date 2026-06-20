<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Erro técnico</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@3.3.0/dist/tabler-icons.min.css">
    <style>
        @keyframes fadeInUp { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        .error-icon {
            width: 64px; height: 64px; border-radius: 16px;
            background: #FCEBEB; color: #A32D2D;
            display: flex; align-items: center; justify-content: center;
            font-size: 32px; margin-bottom: 16px;
            animation: fadeInUp .3s ease both;
        }
        .error-wrap {
            animation: fadeInUp .4s ease both;
            max-width: 680px; margin: 0 auto;
        }
        .debug-row { margin: 8px 0; font-size: 14px; }
        .debug-row strong { color: #555; }
        pre {
            white-space: pre-wrap; word-break: break-word;
            background: #111827; color: #f9fafb;
            border-radius: 8px; padding: 16px;
            overflow: auto; font-size: 13px;
            margin-top: 12px;
        }
        .button { display: inline-flex; align-items: center; gap: 6px; }
    </style>
</head>
<body>
<main class="container">
    <div class="error-wrap">
        <div class="error-icon" aria-hidden="true">
            <i class="ti ti-alert-triangle"></i>
        </div>

        <section class="panel">
            <h1 style="margin-bottom:4px">
                <i class="ti ti-bug" style="font-size:20px;vertical-align:-2px;margin-right:8px;color:#A32D2D" aria-hidden="true"></i>
                Erro técnico
            </h1>
            <p class="muted" style="margin-bottom:20px">Esta página está temporariamente em modo diagnóstico.</p>

            <div class="debug-row">
                <i class="ti ti-hash" style="font-size:14px;vertical-align:-1px;margin-right:6px;color:#aaa" aria-hidden="true"></i>
                <strong>Status:</strong> ${requestScope['jakarta.servlet.error.status_code']}
            </div>
            <div class="debug-row">
                <i class="ti ti-link" style="font-size:14px;vertical-align:-1px;margin-right:6px;color:#aaa" aria-hidden="true"></i>
                <strong>URI:</strong> ${requestScope['jakarta.servlet.error.request_uri']}
            </div>
            <div class="debug-row">
                <i class="ti ti-server" style="font-size:14px;vertical-align:-1px;margin-right:6px;color:#aaa" aria-hidden="true"></i>
                <strong>Servlet:</strong> ${requestScope['jakarta.servlet.error.servlet_name']}
            </div>
            <div class="debug-row">
                <i class="ti ti-code" style="font-size:14px;vertical-align:-1px;margin-right:6px;color:#aaa" aria-hidden="true"></i>
                <strong>Tipo:</strong>
                <%= exception == null
                    ? request.getAttribute("jakarta.servlet.error.exception_type")
                    : exception.getClass().getName() %>
            </div>
            <div class="debug-row">
                <i class="ti ti-message-circle" style="font-size:14px;vertical-align:-1px;margin-right:6px;color:#aaa" aria-hidden="true"></i>
                <strong>Mensagem:</strong>
                <%= exception == null
                    ? request.getAttribute("jakarta.servlet.error.message")
                    : exception.getMessage() %>
            </div>

            <pre><%
                Throwable error = exception;
                if (error == null) {
                    Object attr = request.getAttribute("jakarta.servlet.error.exception");
                    if (attr instanceof Throwable) error = (Throwable) attr;
                }
                if (error != null) {
                    error.printStackTrace(new java.io.PrintWriter(out));
                } else {
                    out.print("Sem exception disponível. Provavelmente é erro HTTP, como 403 ou 404.");
                }
            %></pre>

            <div class="actions" style="margin-top:20px">
                <a class="button" href="${pageContext.request.contextPath}/dashboard">
                    <i class="ti ti-layout-dashboard" aria-hidden="true"></i> Voltar ao dashboard
                </a>
                <a class="button secondary" href="${pageContext.request.contextPath}/login">
                    <i class="ti ti-login" aria-hidden="true"></i> Login
                </a>
            </div>
        </section>
    </div>
</main>
</body>
</html>
