<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Configurações</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@3.3.0/dist/tabler-icons.min.css">
    <style>
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(10px); }
            to   { opacity: 1; transform: translateY(0); }
        }
        .config-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 16px;
            margin-top: 8px;
        }
        .config-card {
            display: flex;
            flex-direction: column;
            gap: 12px;
            padding: 1.4rem 1.5rem;
            border-radius: 12px;
            border: 0.5px solid var(--border-color, #e0e0e0);
            background: var(--panel-bg, #fff);
            text-decoration: none;
            color: inherit;
            animation: fadeInUp 0.35s ease both;
            transition: box-shadow 0.2s, border-color 0.2s, transform 0.15s;
        }
        .config-card:nth-child(1) { animation-delay: 0.05s; }
        .config-card:nth-child(2) { animation-delay: 0.12s; }
        .config-card:nth-child(3) { animation-delay: 0.19s; }
        .config-card:hover {
            border-color: #888;
            transform: translateY(-2px);
        }
        .config-icon {
            width: 48px; height: 48px;
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 24px;
        }
        .config-icon.blue  { background: #E6F1FB; color: #185FA5; }
        .config-icon.green { background: #EAF3DE; color: #3B6D11; }
        .config-icon.amber { background: #FAEEDA; color: #854F0B; }
        .config-card h3 { font-size: 15px; font-weight: 500; margin: 0; }
        .config-card p  { font-size: 13px; color: #888; margin: 0; line-height: 1.5; }
        .config-arrow   { margin-top: auto; font-size: 18px; color: #aaa; }

        .nav a { display: inline-flex; align-items: center; gap: 6px; }
        .nav a i { font-size: 16px; transition: transform 0.2s; }
        .nav a:hover i { transform: translateY(-2px); }
        .nav a.active { font-weight: 500; }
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
            <a href="${pageContext.request.contextPath}/configuracoes" class="active">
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
            <h1><i class="ti ti-settings" style="font-size:22px;vertical-align:-3px;margin-right:8px" aria-hidden="true"></i>Configurações</h1>
            <p class="muted">Gestão do sistema — apenas administradores têm acesso</p>
        </div>
    </div>

    <div class="config-grid">

        <%-- Card: Utilizadores --%>
        <a class="config-card" href="${pageContext.request.contextPath}/utilizadores">
            <div class="config-icon blue">
                <i class="ti ti-users" aria-hidden="true"></i>
            </div>
            <div>
                <h3>Utilizadores</h3>
                <p>Adicionar, editar ou desactivar contas de utilizadores e definir permissões.</p>
            </div>
            <div class="config-arrow">
                <i class="ti ti-arrow-right" aria-hidden="true"></i>
            </div>
        </a>

        <%-- Card: Departamentos --%>
        <a class="config-card" href="${pageContext.request.contextPath}/configuracoes/departamentos">
            <div class="config-icon green">
                <i class="ti ti-building" aria-hidden="true"></i>
            </div>
            <div>
                <h3>Departamentos</h3>
                <p>Criar, editar ou eliminar departamentos disponíveis em toda a aplicação.</p>
            </div>
            <div class="config-arrow">
                <i class="ti ti-arrow-right" aria-hidden="true"></i>
            </div>
        </a>

        <%-- Card: Relatórios --%>
        <a class="config-card" href="${pageContext.request.contextPath}/relatorios">
            <div class="config-icon amber">
                <i class="ti ti-chart-bar" aria-hidden="true"></i>
            </div>
            <div>
                <h3>Relatórios</h3>
                <p>Consultar relatórios de produtividade por funcionário, mês e departamento.</p>
            </div>
            <div class="config-arrow">
                <i class="ti ti-arrow-right" aria-hidden="true"></i>
            </div>
        </a>

    </div>
</main>
</body>
</html>
