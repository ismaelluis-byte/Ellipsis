<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl -
        <c:choose>
            <c:when test="${departamento.id == 0}">Novo Departamento</c:when>
            <c:otherwise>Editar Departamento</c:otherwise>
        </c:choose>
    </title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@3.3.0/dist/tabler-icons.min.css">
    <style>
        .nav a { display: inline-flex; align-items: center; gap: 6px; }
        .nav a i { font-size: 16px; transition: transform 0.2s; }
        .nav a:hover i { transform: translateY(-2px); }

        .alert-erro {
            background: #FCEBEB; color: #A32D2D;
            border: 0.5px solid #F7C1C1;
            border-radius: 8px; padding: 10px 16px;
            margin-bottom: 16px; font-size: 14px;
            display: flex; align-items: center; gap: 8px;
        }
        .form-hint {
            font-size: 12px; color: #999; margin-top: 4px;
        }
    </style>
</head>
<body>
<header class="topbar">
    <strong>EllipsisControl</strong>
    <nav class="nav">
        <a href="${pageContext.request.contextPath}/dashboard">
            <i class="ti ti-layout-dashboard" aria-hidden="true"></i> Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/atividades">
            <i class="ti ti-checklist" aria-hidden="true"></i> Atividades
        </a>
        <c:if test="${sessionScope.utilizador.admin}">
            <a href="${pageContext.request.contextPath}/relatorios">
                <i class="ti ti-chart-bar" aria-hidden="true"></i> Relatórios
            </a>
            <a href="${pageContext.request.contextPath}/configuracoes">
                <i class="ti ti-settings" aria-hidden="true"></i> Configurações
            </a>
        </c:if>
        <a href="${pageContext.request.contextPath}/logout">
            <i class="ti ti-logout" aria-hidden="true"></i> Sair
        </a>
    </nav>
</header>

<main class="container">
    <div class="panel-header">
        <div>
            <h1>
                <i class="ti ti-building" style="font-size:22px;vertical-align:-3px;margin-right:8px" aria-hidden="true"></i>
                <c:choose>
                    <c:when test="${departamento.id == 0}">Novo Departamento</c:when>
                    <c:otherwise>Editar Departamento</c:otherwise>
                </c:choose>
            </h1>
            <p class="muted">
                <c:choose>
                    <c:when test="${departamento.id == 0}">Adicionar um novo departamento à aplicação</c:when>
                    <c:otherwise>Alterar o nome do departamento</c:otherwise>
                </c:choose>
            </p>
        </div>
        <a class="button secondary" href="${pageContext.request.contextPath}/configuracoes/departamentos">
            <i class="ti ti-arrow-left" aria-hidden="true"></i> Voltar
        </a>
    </div>

    <c:if test="${not empty erro}">
        <div class="alert-erro">
            <i class="ti ti-alert-circle" aria-hidden="true"></i> ${erro}
        </div>
    </c:if>

    <section class="panel" style="max-width: 480px;">
        <form method="post" action="${pageContext.request.contextPath}/configuracoes/departamentos/salvar">
            <input type="hidden" name="id" value="${departamento.id}">

            <div class="field">
                <label for="nome">
                    <i class="ti ti-building" style="font-size:15px;vertical-align:-2px;margin-right:4px" aria-hidden="true"></i>
                    Nome do departamento *
                </label>
                <input id="nome" name="nome" type="text"
                       value="${departamento.nome}"
                       placeholder="Ex: Recursos Humanos"
                       required autofocus maxlength="100">
                <p class="form-hint">O nome deve ser único e ter até 100 caracteres.</p>
            </div>

            <div class="actions">
                <button class="button" type="submit">
                    <i class="ti ti-check" aria-hidden="true"></i>
                    <c:choose>
                        <c:when test="${departamento.id == 0}">Criar departamento</c:when>
                        <c:otherwise>Guardar alterações</c:otherwise>
                    </c:choose>
                </button>
                <a class="button secondary"
                   href="${pageContext.request.contextPath}/configuracoes/departamentos">
                    Cancelar
                </a>
            </div>
        </form>
    </section>
</main>
</body>
</html>
