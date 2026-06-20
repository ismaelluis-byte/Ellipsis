<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@3.3.0/dist/tabler-icons.min.css">
    <style>
        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50%       { transform: scale(1.18); }
        }
        @keyframes spin-slow {
            from { transform: rotate(0deg); }
            to   { transform: rotate(360deg); }
        }
        @keyframes bounce-y {
            0%, 100% { transform: translateY(0); }
            50%       { transform: translateY(-5px); }
        }
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(12px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .nav a {
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .nav a i {
            font-size: 16px;
            transition: transform 0.2s ease;
        }
        .nav a:hover i { transform: translateY(-2px); }

        .stat {
            display: flex;
            align-items: center;
            gap: 14px;
            animation: fadeInUp 0.4s ease both;
        }
        .stat:nth-child(1) { animation-delay: 0.05s; }
        .stat:nth-child(2) { animation-delay: 0.15s; }
        .stat:nth-child(3) { animation-delay: 0.25s; }

        .stat-icon {
            width: 46px; height: 46px;
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 22px; flex-shrink: 0;
        }
        .stat-icon.blue  { background: #E6F1FB; color: #185FA5; }
        .stat-icon.amber { background: #FAEEDA; color: #854F0B; }
        .stat-icon.green { background: #EAF3DE; color: #3B6D11; }

        .stat:nth-child(1):hover .stat-icon-inner { animation: pulse     0.8s ease   infinite; }
        .stat:nth-child(2):hover .stat-icon-inner { animation: spin-slow  1.2s linear infinite; }
        .stat:nth-child(3):hover .stat-icon-inner { animation: bounce-y   0.7s ease   infinite; }

        .badge { display: inline-flex; align-items: center; gap: 4px; }
        .badge i { font-size: 12px; }

        .panel-header h2 i {
            font-size: 17px;
            vertical-align: -2px;
            margin-right: 6px;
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
            <h1>Dashboard</h1>
            <p class="muted">Olá, ${sessionScope.utilizador.nome}</p>
        </div>
        <a class="button" href="${pageContext.request.contextPath}/atividades/novo">
            <i class="ti ti-plus" aria-hidden="true"></i> Nova atividade
        </a>
    </div>

    <%-- Contadores com ícones animados --%>
    <section class="grid stats">
        <div class="panel stat">
            <div class="stat-icon blue" aria-hidden="true">
                <i class="ti ti-stack stat-icon-inner"></i>
            </div>
            <div>
                <span>Total</span>
                <strong>${total}</strong>
            </div>
        </div>
        <div class="panel stat">
            <div class="stat-icon amber" aria-hidden="true">
                <i class="ti ti-refresh stat-icon-inner"></i>
            </div>
            <div>
                <span>Em curso</span>
                <strong>${emCurso}</strong>
            </div>
        </div>
        <div class="panel stat">
            <div class="stat-icon green" aria-hidden="true">
                <i class="ti ti-circle-check stat-icon-inner"></i>
            </div>
            <div>
                <span>Concluídas</span>
                <strong>${concluidas}</strong>
            </div>
        </div>
    </section>

    <%-- Widget de produtividade do mês — só para ADMIN --%>
    <c:if test="${sessionScope.utilizador.admin && not empty resumoMes}">
        <section class="panel">
            <div class="panel-header">
                <h2>
                    <i class="ti ti-trophy" aria-hidden="true"></i>
                    Produtividade este mês
                </h2>
                <a class="button secondary"
                   href="${pageContext.request.contextPath}/relatorios?ano=${anoAtual}&mes=${mesAtual}">
                    <i class="ti ti-file-analytics" aria-hidden="true"></i>
                    Relatório completo
                </a>
            </div>
            <table class="table">
                <thead>
                <tr>
                    <th>Funcionário</th>
                    <th>Total</th>
                    <th>Concluídas</th>
                    <th>Em curso</th>
                    <th>Taxa</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="r" items="${resumoMes}">
                    <tr>
                        <td><strong>${r.funcionarioNome}</strong></td>
                        <td>${r.total}</td>
                        <td>
                            <span class="badge done">
                                <i class="ti ti-check" aria-hidden="true"></i>
                                ${r.concluidas}
                            </span>
                        </td>
                        <td>
                            <c:if test="${r.emCurso > 0}">
                                <span class="badge progress">
                                    <i class="ti ti-refresh" aria-hidden="true"></i>
                                    ${r.emCurso}
                                </span>
                            </c:if>
                            <c:if test="${r.emCurso == 0}">—</c:if>
                        </td>
                        <td>${r.percentagemConcluidas}%</td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </section>
    </c:if>

    <%-- Atividades recentes --%>
    <section class="panel">
        <div class="panel-header">
            <h2>
                <i class="ti ti-clock" aria-hidden="true"></i>
                Atividades recentes
            </h2>
            <a class="button secondary" href="${pageContext.request.contextPath}/atividades">
                <i class="ti ti-list" aria-hidden="true"></i> Ver todas
            </a>
        </div>
        <table class="table">
            <thead>
            <tr>
                <th>Atividade</th>
                <th>Funcionário</th>
                <th>Departamento</th>
                <th>Estado</th>
                <th>Início</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="atividade" items="${atividades}">
                <tr>
                    <td>${atividade.atividade}</td>
                    <td>${atividade.funcionarioNome}</td>
                    <td>${atividade.departamentoNome}</td>
                    <td>
                        <c:choose>
                            <c:when test="${atividade.estado == 'CONCLUIDO'}">
                                <span class="badge done">
                                    <i class="ti ti-check" aria-hidden="true"></i> Concluído
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge progress">
                                    <i class="ti ti-refresh" aria-hidden="true"></i> Em curso
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>${atividade.dataInicio}</td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </section>

</main>
</body>
</html>
