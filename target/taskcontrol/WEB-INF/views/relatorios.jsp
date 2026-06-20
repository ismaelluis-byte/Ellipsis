<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Relatórios</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="relatorios" />
<%@ include file="_nav.jspf" %>

<main class="container">

    <div class="panel-header">
        <div>
            <h1><i class="ti ti-chart-bar" aria-hidden="true"></i>Relatórios</h1>
            <p class="muted">Produtividade por funcionário e período</p>
        </div>
    </div>

    <%-- Filtros --%>
    <section class="panel">
        <form method="get" action="${pageContext.request.contextPath}/relatorios" class="filter-form">
            <div class="field">
                <label for="ano">
                    <i class="ti ti-calendar" style="font-size:13px;vertical-align:-1px;margin-right:3px" aria-hidden="true"></i>
                    Ano
                </label>
                <input id="ano" name="ano" type="number" value="${ano}"
                       min="2000" max="2100" style="width:100px;">
            </div>
            <div class="field">
                <label for="mes">
                    <i class="ti ti-calendar-month" style="font-size:13px;vertical-align:-1px;margin-right:3px" aria-hidden="true"></i>
                    Mês
                </label>
                <select id="mes" name="mes">
                    <c:forEach var="nomeMes" items="${meses}" varStatus="loop">
                        <option value="${loop.index}"
                            <c:if test="${loop.index == mes}">selected</c:if>>
                            ${nomeMes}
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="field field-action">
                <button class="button" type="submit">
                    <i class="ti ti-search" aria-hidden="true"></i> Filtrar
                </button>
                <a class="button secondary"
                   href="${pageContext.request.contextPath}/relatorios?ano=${anoAtual}&mes=0">
                    <i class="ti ti-calendar" aria-hidden="true"></i> Ano actual
                </a>
            </div>
        </form>
    </section>

    <%-- Período seleccionado --%>
    <p class="muted" style="margin-bottom:12px;">
        <i class="ti ti-clock" style="font-size:14px;vertical-align:-2px;margin-right:4px" aria-hidden="true"></i>
        A mostrar:
        <strong>
            <c:choose>
                <c:when test="${mes == 0}">${ano} — ano completo</c:when>
                <c:otherwise>${meses[mes]} de ${ano}</c:otherwise>
            </c:choose>
        </strong>
    </p>

    <%-- Tabela de resultados --%>
    <section class="panel">
        <c:choose>
            <c:when test="${empty relatorio}">
                <p class="muted" style="padding:20px;text-align:center;">
                    <i class="ti ti-mood-empty" style="font-size:32px;display:block;margin-bottom:8px;opacity:.4" aria-hidden="true"></i>
                    Nenhuma atividade encontrada para o período seleccionado.
                </p>
            </c:when>
            <c:otherwise>
                <table class="table">
                    <thead>
                    <tr>
                        <th>Funcionário</th>
                        <th>Departamento</th>
                        <th>Total</th>
                        <th>Concluídas</th>
                        <th>Em curso</th>
                        <th>Taxa conclusão</th>
                        <th>Detalhe</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="r" items="${relatorio}">
                        <tr>
                            <td>
                                <i class="ti ti-user" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                                <strong>${r.funcionarioNome}</strong>
                            </td>
                            <td>
                                <i class="ti ti-building" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                                ${r.departamentoNome}
                            </td>
                            <td>${r.total}</td>
                            <td>
                                <span class="badge done">
                                    <i class="ti ti-circle-check" aria-hidden="true"></i> ${r.concluidas}
                                </span>
                            </td>
                            <td>
                                <c:if test="${r.emCurso > 0}">
                                    <span class="badge progress">
                                        <i class="ti ti-refresh" aria-hidden="true"></i> ${r.emCurso}
                                    </span>
                                </c:if>
                                <c:if test="${r.emCurso == 0}">—</c:if>
                            </td>
                            <td>
                                <div class="progress-bar-wrap">
                                    <div class="progress-bar-fill" style="width:${r.percentagemConcluidas}%"></div>
                                </div>
                                <span class="muted" style="font-size:12px;">${r.percentagemConcluidas}%</span>
                            </td>
                            <td>
                                <a class="button secondary"
                                   href="${pageContext.request.contextPath}/relatorios/funcionario/${r.funcionarioId}?ano=${ano}&mes=${mes}">
                                    <i class="ti ti-eye" aria-hidden="true"></i> Ver detalhe
                                </a>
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
