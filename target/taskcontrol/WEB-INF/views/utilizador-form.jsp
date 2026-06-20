<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl -
        <c:choose>
            <c:when test="${utilizadorForm.id == 0}">Novo Utilizador</c:when>
            <c:otherwise>Editar Utilizador</c:otherwise>
        </c:choose>
    </title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="configuracoes" />
<%@ include file="_nav.jspf" %>

<main class="container">

    <div class="panel-header">
        <div>
            <h1>
                <c:choose>
                    <c:when test="${utilizadorForm.id == 0}">
                        <i class="ti ti-user-plus" aria-hidden="true"></i>Novo Utilizador
                    </c:when>
                    <c:otherwise>
                        <i class="ti ti-user-edit" aria-hidden="true"></i>Editar Utilizador
                    </c:otherwise>
                </c:choose>
            </h1>
        </div>
        <a class="button secondary" href="${pageContext.request.contextPath}/utilizadores">
            <i class="ti ti-arrow-left" aria-hidden="true"></i> Voltar
        </a>
    </div>

    <c:if test="${not empty erro}">
        <div class="alert">
            <i class="ti ti-alert-circle" aria-hidden="true"></i> ${erro}
        </div>
    </c:if>

    <section class="panel">
        <form method="post" action="${pageContext.request.contextPath}/utilizadores">
            <input type="hidden" name="id" value="${utilizadorForm.id}">

            <div class="form-grid">

                <div class="field">
                    <label for="nome">
                        <i class="ti ti-user" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Nome
                    </label>
                    <input id="nome" name="nome" value="${utilizadorForm.nome}"
                           placeholder="Nome completo" required>
                </div>

                <div class="field">
                    <label for="email">
                        <i class="ti ti-mail" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Email
                    </label>
                    <input id="email" name="email" type="email"
                           value="${utilizadorForm.email}"
                           placeholder="email@empresa.com" required>
                </div>

                <div class="field">
                    <label for="senha">
                        <i class="ti ti-lock" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Senha
                    </label>
                    <input id="senha" name="senha" type="password"
                           placeholder="${utilizadorForm.id == 0 ? 'Obrigatória' : 'Deixe em branco para manter'}"
                           ${utilizadorForm.id == 0 ? 'required' : ''}>
                    <span class="muted" style="font-size:12px;">
                        <c:if test="${utilizadorForm.id != 0}">Em edição, deixe em branco para manter a senha actual.</c:if>
                    </span>
                </div>

                <div class="field">
                    <label for="perfil">
                        <i class="ti ti-shield" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Perfil
                    </label>
                    <select id="perfil" name="perfil" required>
                        <option value="FUNCIONARIO" ${utilizadorForm.perfil == 'FUNCIONARIO' ? 'selected' : ''}>
                            Funcionário
                        </option>
                        <option value="ADMIN" ${utilizadorForm.perfil == 'ADMIN' ? 'selected' : ''}>
                            Administrador
                        </option>
                    </select>
                </div>

                <div class="field">
                    <label for="cargo">
                        <i class="ti ti-briefcase" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Cargo
                    </label>
                    <input id="cargo" name="cargo" value="${utilizadorForm.cargo}"
                           placeholder="Ex: Analista, Gestor...">
                </div>

                <div class="field">
                    <label for="departamentoId">
                        <i class="ti ti-building" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        Departamento
                    </label>
                    <select id="departamentoId" name="departamentoId">
                        <option value="">Sem departamento</option>
                        <c:forEach var="departamento" items="${departamentos}">
                            <option value="${departamento.id}"
                                ${departamento.id == utilizadorForm.departamentoId ? 'selected' : ''}>
                                ${departamento.nome}
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <c:if test="${utilizadorForm.id != 0}">
                    <div class="field">
                        <label for="ativo">
                            <i class="ti ti-toggle-right" style="font-size:14px;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                            Conta ativa
                        </label>
                        <input id="ativo" name="ativo" type="checkbox"
                               ${utilizadorForm.ativo ? 'checked' : ''}>
                    </div>
                </c:if>

            </div>

            <div class="actions">
                <button class="button" type="submit">
                    <c:choose>
                        <c:when test="${utilizadorForm.id == 0}">
                            <i class="ti ti-user-plus" aria-hidden="true"></i> Criar utilizador
                        </c:when>
                        <c:otherwise>
                            <i class="ti ti-check" aria-hidden="true"></i> Guardar alterações
                        </c:otherwise>
                    </c:choose>
                </button>
                <a class="button secondary" href="${pageContext.request.contextPath}/utilizadores">
                    <i class="ti ti-x" aria-hidden="true"></i> Cancelar
                </a>
            </div>
        </form>
    </section>
</main>
</body>
</html>
