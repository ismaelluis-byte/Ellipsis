<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Alterar Estado</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="atividades" />
<%@ include file="_nav.jspf" %>

<main class="container">
    <div class="panel-header">
        <div>
            <h1><i class="ti ti-refresh" aria-hidden="true"></i>Alterar Estado</h1>
        </div>
        <a class="button secondary" href="${pageContext.request.contextPath}/atividades">
            <i class="ti ti-arrow-left" aria-hidden="true"></i> Voltar
        </a>
    </div>

    <c:if test="${not empty erro}">
        <div class="alert">
            <i class="ti ti-alert-circle" aria-hidden="true"></i> ${erro}
        </div>
    </c:if>

    <section class="panel">

        <%-- Resumo da atividade --%>
        <div class="info-box" style="margin-bottom:20px">
            <p><i class="ti ti-file-text" aria-hidden="true"></i><strong>Atividade:</strong> ${atividade.atividade}</p>
            <p><i class="ti ti-user" aria-hidden="true"></i><strong>Funcionário:</strong> ${atividade.funcionarioNome}</p>
            <p><i class="ti ti-building" aria-hidden="true"></i><strong>Departamento:</strong> ${atividade.departamentoNome}</p>
            <p><i class="ti ti-calendar" aria-hidden="true"></i><strong>Início:</strong> ${atividade.dataInicio}</p>
        </div>

        <form method="post" action="${pageContext.request.contextPath}/atividades/estado">
            <input type="hidden" name="id" value="${atividade.id}">

            <div class="field">
                <label for="estado">
                    <i class="ti ti-toggle-right" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                    Estado *
                </label>
                <select id="estado" name="estado" required>
                    <c:forEach var="est" items="${estados}">
                        <option value="${est}" <c:if test="${est == atividade.estado}">selected</c:if>>
                            <c:choose>
                                <c:when test="${est == 'CONCLUIDO'}">Concluído</c:when>
                                <c:otherwise>Em curso</c:otherwise>
                            </c:choose>
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="field">
                <label for="observacoes">
                    <i class="ti ti-notes" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                    Observações
                </label>
                <textarea id="observacoes" name="observacoes" rows="4"
                          placeholder="Descreva o progresso ou motivo da alteração...">${atividade.observacoes}</textarea>
            </div>

            <div class="actions">
                <button class="button" type="submit">
                    <i class="ti ti-check" aria-hidden="true"></i> Actualizar estado
                </button>
                <a class="button secondary" href="${pageContext.request.contextPath}/atividades">
                    <i class="ti ti-x" aria-hidden="true"></i> Cancelar
                </a>
            </div>
        </form>
    </section>
</main>
</body>
</html>
