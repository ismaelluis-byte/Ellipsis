<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl -
        <c:choose>
            <c:when test="${atividade.id == 0}">Nova Atividade</c:when>
            <c:otherwise>Editar Atividade</c:otherwise>
        </c:choose>
    </title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="atividades" />
<%@ include file="_nav.jspf" %>

<main class="container">
    <div class="panel-header">
        <div>
            <h1>
                <c:choose>
                    <c:when test="${atividade.id == 0}">
                        <i class="ti ti-plus" aria-hidden="true"></i>Nova Atividade
                    </c:when>
                    <c:otherwise>
                        <i class="ti ti-edit" aria-hidden="true"></i>Editar Atividade
                    </c:otherwise>
                </c:choose>
            </h1>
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
        <form method="post" action="${pageContext.request.contextPath}/atividades/salvar">
            <input type="hidden" name="id" value="${atividade.id}">

            <div class="field">
                <label for="atividade">
                    <i class="ti ti-file-text" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                    Descrição da atividade *
                </label>
                <input id="atividade" name="atividade" type="text"
                       value="${atividade.atividade}" required autofocus
                       placeholder="Descreva a atividade...">
            </div>

            <div class="field">
                <label for="departamentoId">
                    <i class="ti ti-building" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                    Departamento *
                </label>
                <select id="departamentoId" name="departamentoId" required>
                    <option value="">Seleccione um departamento</option>
                    <c:forEach var="dep" items="${departamentos}">
                        <option value="${dep.id}"
                            <c:if test="${dep.id == atividade.departamentoId}">selected</c:if>>
                            ${dep.nome}
                        </option>
                    </c:forEach>
                </select>
            </div>

            <%-- Funcionário: ADMIN escolhe qualquer um; FUNCIONARIO fica fixo no próprio --%>
            <c:choose>
                <c:when test="${modoEdicaoCompleta}">
                    <div class="field">
                        <label for="funcionarioId">
                            <i class="ti ti-user" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                            Funcionário *
                        </label>
                        <select id="funcionarioId" name="funcionarioId" required>
                            <option value="">Seleccione um funcionário</option>
                            <c:forEach var="func" items="${funcionarios}">
                                <option value="${func.id}"
                                    <c:if test="${func.id == atividade.funcionarioId}">selected</c:if>>
                                    ${func.nome}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="field">
                        <label for="supervisorId">
                            <i class="ti ti-user-check" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                            Supervisor
                        </label>
                        <select id="supervisorId" name="supervisorId">
                            <option value="">Nenhum</option>
                            <c:forEach var="func" items="${funcionarios}">
                                <option value="${func.id}"
                                    <c:if test="${func.id == atividade.supervisorId}">selected</c:if>>
                                    ${func.nome}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                </c:when>
                <c:otherwise>
                    <input type="hidden" name="funcionarioId" value="${sessionScope.utilizador.id}">
                    <div class="field">
                        <label>
                            <i class="ti ti-user" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                            Funcionário
                        </label>
                        <input type="text" value="${sessionScope.utilizador.nome}" disabled>
                    </div>
                </c:otherwise>
            </c:choose>

            <div class="grid cols-2">
                <div class="field">
                    <label for="dataInicio">
                        <i class="ti ti-calendar" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Data de início *
                    </label>
                    <input id="dataInicio" name="dataInicio" type="date"
                           value="${atividade.dataInicio}" required>
                </div>
                <div class="field">
                    <label for="dataConclusao">
                        <i class="ti ti-calendar-check" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Data de conclusão
                    </label>
                    <input id="dataConclusao" name="dataConclusao" type="date"
                           value="${atividade.dataConclusao}">
                </div>
            </div>

            <c:if test="${modoEdicaoCompleta}">
                <div class="field">
                    <label for="estado">
                        <i class="ti ti-toggle-right" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Estado *
                    </label>
                    <select id="estado" name="estado" required>
                        <c:forEach var="est" items="${estados}">
                            <option value="${est}"
                                <c:if test="${est == atividade.estado}">selected</c:if>>
                                <c:choose>
                                    <c:when test="${est == 'CONCLUIDO'}">Concluído</c:when>
                                    <c:otherwise>Em curso</c:otherwise>
                                </c:choose>
                            </option>
                        </c:forEach>
                    </select>
                </div>
            </c:if>
            <c:if test="${!modoEdicaoCompleta}">
                <input type="hidden" name="estado" value="EM_CURSO">
            </c:if>

            <div class="field">
                <label for="observacoes">
                    <i class="ti ti-notes" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                    Observações
                </label>
                <textarea id="observacoes" name="observacoes" rows="3"
                          placeholder="Informações adicionais...">${atividade.observacoes}</textarea>
            </div>

            <div class="actions">
                <button class="button" type="submit">
                    <c:choose>
                        <c:when test="${atividade.id == 0}">
                            <i class="ti ti-plus" aria-hidden="true"></i> Criar atividade
                        </c:when>
                        <c:otherwise>
                            <i class="ti ti-check" aria-hidden="true"></i> Guardar alterações
                        </c:otherwise>
                    </c:choose>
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
