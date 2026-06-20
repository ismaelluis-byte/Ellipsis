<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Relatório do Funcionário</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="relatorios" />
<%@ include file="_nav.jspf" %>

<main class="container">

    <div class="panel-header">
        <div>
            <h1>
                <i class="ti ti-file-analytics" aria-hidden="true"></i>Relatório do Funcionário
            </h1>
            <p class="muted">Detalhe de atividades por funcionário</p>
        </div>
        <a class="button secondary" href="${pageContext.request.contextPath}/relatorios">
            <i class="ti ti-arrow-left" aria-hidden="true"></i> Voltar
        </a>
    </div>

    <%-- Contadores rápidos --%>
    <section class="grid stats">
        <div class="panel stat">
            <div class="stat-icon blue" aria-hidden="true">
                <i class="ti ti-stack stat-icon-inner"></i>
            </div>
            <div>
                <span>Total</span>
                <strong>${atividades.size()}</strong>
            </div>
        </div>
        <div class="panel stat">
            <div class="stat-icon green" aria-hidden="true">
                <i class="ti ti-circle-check stat-icon-inner"></i>
            </div>
            <div>
                <span>Concluídas</span>
                <strong>
                    <c:set var="concluidasCount" value="0"/>
                    <c:forEach var="a" items="${atividades}">
                        <c:if test="${a.estado == 'CONCLUIDO'}">
                            <c:set var="concluidasCount" value="${concluidasCount + 1}"/>
                        </c:if>
                    </c:forEach>
                    ${concluidasCount}
                </strong>
            </div>
        </div>
        <div class="panel stat">
            <div class="stat-icon amber" aria-hidden="true">
                <i class="ti ti-refresh stat-icon-inner"></i>
            </div>
            <div>
                <span>Em curso</span>
                <strong>${atividades.size() - concluidasCount}</strong>
            </div>
        </div>
    </section>

    <%-- Tabela de atividades detalhada --%>
    <section class="panel">
        <div class="panel-header">
            <h2><i class="ti ti-list" aria-hidden="true"></i>Atividades do período</h2>
        </div>
        <c:choose>
            <c:when test="${empty atividades}">
                <p class="muted" style="padding:20px;text-align:center;">
                    <i class="ti ti-mood-empty" style="font-size:32px;display:block;margin-bottom:8px;opacity:.4" aria-hidden="true"></i>
                    Nenhuma atividade encontrada para este período.
                </p>
            </c:when>
            <c:otherwise>
                <table class="table">
                    <thead>
                    <tr>
                        <th>Atividade</th>
                        <th>Departamento</th>
                        <th>Supervisor</th>
                        <th>Estado</th>
                        <th>Início</th>
                        <th>Conclusão</th>
                        <th>Observações</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="a" items="${atividades}">
                        <tr>
                            <td>${a.atividade}</td>
                            <td>
                                <i class="ti ti-building" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                                ${a.departamentoNome}
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty a.supervisorNome}">
                                        <i class="ti ti-user-check" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                                        ${a.supervisorNome}
                                    </c:when>
                                    <c:otherwise><span class="muted">—</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${a.estado == 'CONCLUIDO'}">
                                        <span class="badge done">
                                            <i class="ti ti-circle-check" aria-hidden="true"></i> Concluído
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge progress">
                                            <i class="ti ti-refresh" aria-hidden="true"></i> Em curso
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>${a.dataInicio}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty a.dataConclusao}">
                                        <i class="ti ti-calendar-check" style="font-size:13px;color:#3B6D11;vertical-align:-1px" aria-hidden="true"></i>
                                        ${a.dataConclusao}
                                    </c:when>
                                    <c:otherwise><span class="muted">—</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty a.observacoes}">${a.observacoes}</c:when>
                                    <c:otherwise><span class="muted">—</span></c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:otherwise>
        </c:choose>
    </section>
</main>
</body>
</html>
