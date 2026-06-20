<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Login</title>
    <%@ include file="_head.jspf" %>
    <style>
        /* Ícone da marca na página de login */
        .brand-icon {
            width: 56px; height: 56px; border-radius: 14px;
            background: #E6F1FB; color: #185FA5;
            display: flex; align-items: center; justify-content: center;
            font-size: 28px; margin: 0 auto 12px;
            animation: fadeInUp .4s ease both;
        }
        .login-card { animation: fadeInUp .45s ease both; }

        /* Campo de password: botão para mostrar/ocultar */
        .field-password { position: relative; }
        .field-password input { padding-right: 38px; }
        .toggle-pw {
            position: absolute; right: 10px; top: 50%;
            transform: translateY(-50%);
            background: none; border: none; cursor: pointer;
            color: #aaa; font-size: 18px; padding: 0;
            transition: color .2s;
        }
        .toggle-pw:hover { color: #555; }
    </style>
</head>
<body class="login-page">
<main class="login-card">

    <div class="brand-icon" aria-hidden="true">
        <i class="ti ti-circles-relation"></i>
    </div>

    <h1 class="brand">EllipsisControl</h1>
    <p class="muted">Entre para gerir as suas atividades.</p>

    <c:if test="${not empty erro}">
        <div class="alert">
            <i class="ti ti-alert-circle" aria-hidden="true"></i> ${erro}
        </div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/login">

        <div class="field">
            <label for="email">
                <i class="ti ti-mail" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                Email
            </label>
            <input id="email" name="email" type="email" required autofocus
                   placeholder="nome@empresa.com">
        </div>

        <div class="field" style="margin-top:14px;">
            <label for="senha">
                <i class="ti ti-lock" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                Senha
            </label>
            <div class="field-password">
                <input id="senha" name="senha" type="password" required placeholder="••••••••">
                <button type="button" class="toggle-pw" onclick="toggleSenha()"
                        title="Mostrar/ocultar senha" aria-label="Mostrar senha">
                    <i class="ti ti-eye" id="iconOlho" aria-hidden="true"></i>
                </button>
            </div>
        </div>

        <div class="actions">
            <button class="button" type="submit">
                <i class="ti ti-login" aria-hidden="true"></i> Entrar
            </button>
        </div>
    </form>
</main>

<script>
    function toggleSenha() {
        const campo = document.getElementById('senha');
        const icone = document.getElementById('iconOlho');
        if (campo.type === 'password') {
            campo.type = 'text';
            icone.className = 'ti ti-eye-off';
        } else {
            campo.type = 'password';
            icone.className = 'ti ti-eye';
        }
    }
</script>
</body>
</html>
