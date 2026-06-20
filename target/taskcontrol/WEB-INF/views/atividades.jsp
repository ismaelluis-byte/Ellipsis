<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Atividades</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="atividades" />
<%@ include file="_nav.jspf" %>

<main class="container">

    <div class="panel-header">
        <div>
            <h1><i class="ti ti-checklist" aria-hidden="true"></i>Atividades</h1>
            <p class="muted">Lista de todas as atividades</p>
        </div>
        <a class="button" href="${pageContext.request.contextPath}/atividades/novo">
            <i class="ti ti-plus" aria-hidden="true"></i> Nova atividade
        </a>
    </div>

    <section class="panel">
        <table class="table">
            <thead>
            <tr>
                <th>Atividade</th>
                <th>Funcionário</th>
                <th>Supervisor</th>
                <th>Departamento</th>
                <th>Estado</th>
                <th>Conclusão</th>
                <th>Ações</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="atividade" items="${atividades}">
                <tr>
                    <td>${atividade.atividade}</td>
                    <td>${atividade.funcionarioNome}</td>
                    <td>
                        <c:choose>
                            <c:when test="${not empty atividade.supervisorNome}">${atividade.supervisorNome}</c:when>
                            <c:otherwise><span class="muted">—</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>${atividade.departamentoNome}</td>
                    <td>
                        <c:choose>
                            <c:when test="${atividade.estado == 'CONCLUIDO'}">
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
                    <td>
                        <c:choose>
                            <c:when test="${not empty atividade.dataConclusao}">
                                <i class="ti ti-calendar-check" style="font-size:13px;color:#3B6D11;vertical-align:-1px" aria-hidden="true"></i>
                                ${atividade.dataConclusao}
                            </c:when>
                            <c:otherwise><span class="muted">—</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <div style="display:flex;gap:6px;flex-wrap:wrap">
                            <%-- ADMIN: edição completa + eliminar --%>
                            <c:if test="${sessionScope.utilizador.admin}">
                                <a class="button secondary"
                                   href="${pageContext.request.contextPath}/atividades/editar/${atividade.id}">
                                    <i class="ti ti-edit" aria-hidden="true"></i> Editar
                                </a>
                                <form class="inline-form" method="post"
                                      action="${pageContext.request.contextPath}/atividades/eliminar"
                                      onsubmit="return confirm('Confirma a eliminação desta atividade?')">
                                    <input type="hidden" name="id" value="${atividade.id}">
                                    <button class="button danger" type="submit">
                                        <i class="ti ti-trash" aria-hidden="true"></i> Eliminar
                                    </button>
                                </form>
                            </c:if>
                            <%-- FUNCIONARIO: só alterar estado --%>
                            <c:if test="${!sessionScope.utilizador.admin}">
                                <a class="button secondary"
                                   href="${pageContext.request.contextPath}/atividades/estado/${atividade.id}">
                                    <i class="ti ti-refresh" aria-hidden="true"></i> Alterar estado
                                </a>
                            </c:if>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </section>
</main>
</body>
</html>
