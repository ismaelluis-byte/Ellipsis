<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Mapa de atividade</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="atividades" />
<%@ include file="_nav.jspf" %>

<main class="container">
    <div class="panel-header">
        <div>
            <h1><i class="ti ti-map" aria-hidden="true"></i>Mapa de atividade</h1>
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
        <form method="post" action="${pageContext.request.contextPath}/atividades">
            <input type="hidden" name="id" value="${atividade.id}">

            <div class="form-grid">

                <div class="field">
                    <label for="departamentoId">
                        <i class="ti ti-building" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Departamento
                    </label>
                    <select id="departamentoId" name="departamentoId" required>
                        <option value="">Selecione</option>
                        <c:forEach var="departamento" items="${departamentos}">
                            <option value="${departamento.id}"
                                ${departamento.id == atividade.departamentoId ? 'selected' : ''}>
                                ${departamento.nome}
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="field">
                    <label for="funcionarioId">
                        <i class="ti ti-user" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Funcionário
                    </label>
                    <select id="funcionarioId" name="funcionarioId" required
                            ${sessionScope.utilizador.admin ? '' : 'disabled'}>
                        <c:forEach var="utilizador" items="${utilizadores}">
                            <option value="${utilizador.id}"
                                ${utilizador.id == atividade.funcionarioId ? 'selected' : ''}>
                                ${utilizador.nome}
                            </option>
                        </c:forEach>
                    </select>
                    <c:if test="${not sessionScope.utilizador.admin}">
                        <input type="hidden" name="funcionarioId" value="${sessionScope.utilizador.id}">
                    </c:if>
                </div>

                <div class="field">
                    <label for="supervisorId">
                        <i class="ti ti-user-check" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Supervisor
                    </label>
                    <select id="supervisorId" name="supervisorId">
                        <option value="">Sem supervisor</option>
                        <c:forEach var="utilizador" items="${utilizadores}">
                            <option value="${utilizador.id}"
                                ${utilizador.id == atividade.supervisorId ? 'selected' : ''}>
                                ${utilizador.nome}
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="field">
                    <label for="dataInicio">
                        <i class="ti ti-calendar" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Data de início
                    </label>
                    <input id="dataInicio" name="dataInicio" type="date"
                           value="${atividade.dataInicio}" required>
                </div>

                <div class="field">
                    <label for="estado">
                        <i class="ti ti-toggle-right" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Estado
                    </label>
                    <select id="estado" name="estado"
                            ${sessionScope.utilizador.admin ? '' : 'disabled'}>
                        <option value="EM_CURSO"   ${atividade.estado == 'EM_CURSO'   ? 'selected' : ''}>Em curso</option>
                        <option value="CONCLUIDO"  ${atividade.estado == 'CONCLUIDO'  ? 'selected' : ''}>Concluído</option>
                    </select>
                    <c:if test="${not sessionScope.utilizador.admin}">
                        <input type="hidden" name="estado" value="EM_CURSO">
                    </c:if>
                </div>

                <div class="field">
                    <label for="dataConclusao">
                        <i class="ti ti-calendar-check" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Data de conclusão
                    </label>
                    <input id="dataConclusao" name="dataConclusao" type="date"
                           value="${atividade.dataConclusao}"
                           ${sessionScope.utilizador.admin ? '' : 'disabled'}>
                </div>

                <div class="field field-full">
                    <label for="atividade">
                        <i class="ti ti-file-text" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Atividade / Tarefa
                    </label>
                    <input id="atividade" name="atividade"
                           value="${atividade.atividade}"
                           placeholder="Descreva a tarefa..." required>
                </div>

                <div class="field field-full">
                    <label for="observacoes">
                        <i class="ti ti-notes" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Observações
                    </label>
                    <textarea id="observacoes" name="observacoes"
                              placeholder="Informações adicionais...">${atividade.observacoes}</textarea>
                </div>

            </div>

            <div class="actions">
                <button class="button" type="submit">
                    <i class="ti ti-check" aria-hidden="true"></i> Salvar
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
