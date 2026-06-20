<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>EllipsisControl - Utilizadores</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
<c:set var="navAtivo" value="configuracoes" />
<%@ include file="_nav.jspf" %>

<main class="container">

    <div class="panel-header">
        <div>
            <h1><i class="ti ti-users" aria-hidden="true"></i>Utilizadores</h1>
            <p class="muted">Gestão de contas e permissões</p>
        </div>
        <div style="display:flex;gap:10px">
            <a class="button secondary" href="${pageContext.request.contextPath}/configuracoes">
                <i class="ti ti-arrow-left" aria-hidden="true"></i> Configurações
            </a>
            <a class="button" href="${pageContext.request.contextPath}/utilizadores/novo">
                <i class="ti ti-user-plus" aria-hidden="true"></i> Novo utilizador
            </a>
        </div>
    </div>

    <section class="panel">
        <table class="table">
            <thead>
            <tr>
                <th>Nome</th>
                <th>Email</th>
                <th>Perfil</th>
                <th>Cargo</th>
                <th>Departamento</th>
                <th>Estado</th>
                <th>Ações</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="utilizador" items="${utilizadores}">
                <tr>
                    <td>
                        <i class="ti ti-user" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        ${utilizador.nome}
                    </td>
                    <td>
                        <i class="ti ti-mail" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        ${utilizador.email}
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${utilizador.perfil == 'ADMIN'}">
                                <span class="badge done">
                                    <i class="ti ti-shield-check" aria-hidden="true"></i> Admin
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span style="font-size:13px;color:#666">
                                    <i class="ti ti-user" aria-hidden="true"></i> Funcionário
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>${utilizador.cargo}</td>
                    <td>
                        <i class="ti ti-building" style="font-size:13px;color:#aaa;vertical-align:-1px;margin-right:4px" aria-hidden="true"></i>
                        ${utilizador.departamentoNome}
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${utilizador.ativo}">
                                <span class="badge done">
                                    <i class="ti ti-circle-check" aria-hidden="true"></i> Ativo
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge progress">
                                    <i class="ti ti-circle-x" aria-hidden="true"></i> Inativo
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <a class="button secondary"
                           href="${pageContext.request.contextPath}/utilizadores/editar/${utilizador.id}">
                            <i class="ti ti-edit" aria-hidden="true"></i> Editar
                        </a>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </section>
</main>
</body>
</html>
