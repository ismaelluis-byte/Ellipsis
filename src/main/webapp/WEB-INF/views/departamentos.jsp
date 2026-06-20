<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Departamentos</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@3.3.0/dist/tabler-icons.min.css">
    <style>
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(8px); }
            to   { opacity: 1; transform: translateY(0); }
        }
        .nav a { display: inline-flex; align-items: center; gap: 6px; }
        .nav a i { font-size: 16px; transition: transform 0.2s; }
        .nav a:hover i { transform: translateY(-2px); }

        .alert-success {
            background: #EAF3DE; color: #3B6D11;
            border: 0.5px solid #C0DD97;
            border-radius: 8px; padding: 10px 16px;
            margin-bottom: 16px; font-size: 14px;
            display: flex; align-items: center; gap: 8px;
            animation: fadeInUp 0.3s ease;
        }
        .alert-erro {
            background: #FCEBEB; color: #A32D2D;
            border: 0.5px solid #F7C1C1;
            border-radius: 8px; padding: 10px 16px;
            margin-bottom: 16px; font-size: 14px;
            display: flex; align-items: center; gap: 8px;
            animation: fadeInUp 0.3s ease;
        }

        .table tr { animation: fadeInUp 0.3s ease both; }
        .table tr:nth-child(1) { animation-delay: 0.04s; }
        .table tr:nth-child(2) { animation-delay: 0.08s; }
        .table tr:nth-child(3) { animation-delay: 0.12s; }
        .table tr:nth-child(4) { animation-delay: 0.16s; }
        .table tr:nth-child(5) { animation-delay: 0.20s; }

        .action-btns { display: flex; gap: 8px; }
        .btn-icon {
            display: inline-flex; align-items: center; gap: 5px;
            padding: 5px 10px; border-radius: 6px; font-size: 13px;
            border: 0.5px solid; cursor: pointer; text-decoration: none;
            background: transparent; transition: background 0.15s;
        }
        .btn-icon.edit  { border-color: #185FA5; color: #185FA5; }
        .btn-icon.edit:hover  { background: #E6F1FB; }
        .btn-icon.delete { border-color: #A32D2D; color: #A32D2D; }
        .btn-icon.delete:hover { background: #FCEBEB; }
        .btn-icon i { font-size: 15px; }

        .empty-state {
            text-align: center; padding: 3rem 1rem;
            color: #888; font-size: 14px;
        }
        .empty-state i { font-size: 40px; display: block; margin-bottom: 10px; opacity: 0.4; }

        /* Modal de confirmação */
        .modal-overlay {
            display: none; position: fixed; inset: 0;
            background: rgba(0,0,0,0.35);
            z-index: 100; align-items: center; justify-content: center;
        }
        .modal-overlay.active { display: flex; }
        .modal-box {
            background: #fff; border-radius: 12px;
            padding: 2rem; max-width: 380px; width: 90%;
            box-shadow: 0 8px 32px rgba(0,0,0,0.15);
        }
        .modal-box h3 { font-size: 16px; font-weight: 500; margin-bottom: 8px; }
        .modal-box p  { font-size: 13px; color: #666; margin-bottom: 20px; }
        .modal-actions { display: flex; gap: 10px; justify-content: flex-end; }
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
            <h1><i class="ti ti-building" style="font-size:22px;vertical-align:-3px;margin-right:8px" aria-hidden="true"></i>Departamentos</h1>
            <p class="muted">Gerir os departamentos disponíveis na aplicação</p>
        </div>
        <div style="display:flex;gap:10px;align-items:center">
            <a class="button secondary" href="${pageContext.request.contextPath}/configuracoes">
                <i class="ti ti-arrow-left" aria-hidden="true"></i> Configurações
            </a>
            <a class="button" href="${pageContext.request.contextPath}/configuracoes/departamentos/novo">
                <i class="ti ti-plus" aria-hidden="true"></i> Novo departamento
            </a>
        </div>
    </div>

    <%-- Mensagens de feedback --%>
    <c:if test="${not empty sucesso}">
        <div class="alert-success">
            <i class="ti ti-circle-check" aria-hidden="true"></i> ${sucesso}
        </div>
    </c:if>
    <c:if test="${not empty erro}">
        <div class="alert-erro">
            <i class="ti ti-alert-circle" aria-hidden="true"></i> ${erro}
        </div>
    </c:if>

    <section class="panel">
        <c:choose>
            <c:when test="${empty departamentos}">
                <div class="empty-state">
                    <i class="ti ti-building-off" aria-hidden="true"></i>
                    Ainda não existem departamentos. Crie o primeiro!
                </div>
            </c:when>
            <c:otherwise>
                <table class="table">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Nome do departamento</th>
                        <th style="text-align:right">Acções</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="dep" items="${departamentos}">
                        <tr>
                            <td style="color:#aaa;font-size:13px">${dep.id}</td>
                            <td><strong>${dep.nome}</strong></td>
                            <td>
                                <div class="action-btns" style="justify-content:flex-end">
                                    <a class="btn-icon edit"
                                       href="${pageContext.request.contextPath}/configuracoes/departamentos/editar?id=${dep.id}">
                                        <i class="ti ti-edit" aria-hidden="true"></i> Editar
                                    </a>
                                    <button class="btn-icon delete"
                                            onclick="confirmarEliminar(${dep.id}, '${dep.nome}')">
                                        <i class="ti ti-trash" aria-hidden="true"></i> Eliminar
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:otherwise>
        </c:choose>
    </section>
</main>

<%-- Modal de confirmação de eliminação --%>
<div class="modal-overlay" id="modalEliminar">
    <div class="modal-box">
        <h3><i class="ti ti-alert-triangle" style="color:#854F0B;vertical-align:-2px;margin-right:6px" aria-hidden="true"></i>Confirmar eliminação</h3>
        <p id="modalMsg">Tem a certeza que deseja eliminar este departamento?</p>
        <div class="modal-actions">
            <button class="button secondary" onclick="fecharModal()">Cancelar</button>
            <form id="formEliminar" method="post"
                  action="${pageContext.request.contextPath}/configuracoes/departamentos/eliminar"
                  style="display:inline">
                <input type="hidden" name="id" id="modalId">
                <button class="button" type="submit"
                        style="background:#A32D2D;border-color:#A32D2D;color:#fff">
                    <i class="ti ti-trash" aria-hidden="true"></i> Eliminar
                </button>
            </form>
        </div>
    </div>
</div>

<script>
    function confirmarEliminar(id, nome) {
        document.getElementById('modalId').value = id;
        document.getElementById('modalMsg').textContent =
            'Tem a certeza que deseja eliminar o departamento "' + nome + '"? Esta acção não pode ser desfeita.';
        document.getElementById('modalEliminar').classList.add('active');
    }
    function fecharModal() {
        document.getElementById('modalEliminar').classList.remove('active');
    }
    document.getElementById('modalEliminar').addEventListener('click', function(e) {
        if (e.target === this) fecharModal();
    });
</script>
</body>
</html>
