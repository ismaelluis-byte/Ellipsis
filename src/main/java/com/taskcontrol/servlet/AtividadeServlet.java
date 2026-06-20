package com.taskcontrol.servlet;

import com.taskcontrol.model.Atividade;
import com.taskcontrol.model.EstadoAtividade;
import com.taskcontrol.model.Perfil;
import com.taskcontrol.model.Utilizador;
import com.taskcontrol.service.AtividadeService;
import com.taskcontrol.service.DepartamentoService;
import com.taskcontrol.service.UtilizadorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;

/**
 * Rotas:
 *
 * GET  /atividades            → lista (admin vê tudo; funcionário vê só as suas)
 * GET  /atividades/novo       → formulário de criação (ambos os perfis)
 * GET  /atividades/editar/{id}→ formulário completo (só ADMIN)
 * GET  /atividades/estado/{id}→ formulário de alteração de estado (FUNCIONARIO e ADMIN)
 *
 * POST /atividades/salvar     → cria ou edita completo (ADMIN); cria simples (FUNCIONARIO)
 * POST /atividades/estado     → altera estado + observações (ambos)
 * POST /atividades/eliminar   → elimina (só ADMIN)
 */
@WebServlet("/atividades/*")
public class AtividadeServlet extends HttpServlet {
    private final AtividadeService atividadeService = new AtividadeService();
    private final DepartamentoService departamentoService = new DepartamentoService();
    private final UtilizadorService utilizadorService = new UtilizadorService();

    // ---------------------------------------------------------------
    // GET
    // ---------------------------------------------------------------

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getPathInfo();
        Utilizador utilizador = utilizadorLogado(request);

        try {
            // Lista principal
            if (path == null || "/".equals(path)) {
                request.setAttribute("atividades", atividadeService.listarPara(utilizador));
                request.setAttribute("podeEliminar", atividadeService.podeEliminar(utilizador));
                request.getRequestDispatcher("/WEB-INF/views/atividades.jsp")
                        .forward(request, response);
                return;
            }

            // Formulário de criação — ambos os perfis
            if ("/novo".equals(path)) {
                prepararFormulario(request, utilizador);
                request.setAttribute("atividade", novaAtividade(utilizador));
                request.setAttribute("modoEdicaoCompleta", utilizador.isAdmin());
                request.getRequestDispatcher("/WEB-INF/views/atividade-form.jsp")
                        .forward(request, response);
                return;
            }

            // Formulário de edição completa — só ADMIN
            if (path.startsWith("/editar/")) {
                exigirAdmin(utilizador, response);
                int id = Integer.parseInt(path.substring("/editar/".length()));
                Atividade atividade = atividadeService.procurarPorId(id)
                        .orElseThrow(() -> new ServletException("Atividade não encontrada."));
                prepararFormulario(request, utilizador);
                request.setAttribute("atividade", atividade);
                request.setAttribute("modoEdicaoCompleta", true);
                request.getRequestDispatcher("/WEB-INF/views/atividade-form.jsp")
                        .forward(request, response);
                return;
            }

            // Formulário de alteração de estado — FUNCIONARIO e ADMIN
            if (path.startsWith("/estado/")) {
                int id = Integer.parseInt(path.substring("/estado/".length()));
                Atividade atividade = atividadeService.procurarPorId(id)
                        .orElseThrow(() -> new ServletException("Atividade não encontrada."));

                if (!atividadeService.podeAlterar(atividade, utilizador)) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN,
                            "Não tem permissão para alterar esta atividade.");
                    return;
                }

                request.setAttribute("atividade", atividade);
                request.setAttribute("estados", EstadoAtividade.values());
                request.getRequestDispatcher("/WEB-INF/views/atividade-estado.jsp")
                        .forward(request, response);
                return;
            }

            response.sendError(HttpServletResponse.SC_NOT_FOUND);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID inválido.");
        } catch (SQLException exception) {
            throw new ServletException("Erro ao carregar atividades.", exception);
        }
    }

    // ---------------------------------------------------------------
    // POST
    // ---------------------------------------------------------------

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getPathInfo();
        Utilizador utilizador = utilizadorLogado(request);

        try {

            // ── Eliminar (só ADMIN) ──────────────────────────────────
            if ("/eliminar".equals(path)) {
                exigirAdmin(utilizador, response);
                int id = Integer.parseInt(request.getParameter("id"));
                atividadeService.eliminar(id, utilizador);
                response.sendRedirect(request.getContextPath() + "/atividades");
                return;
            }

            // ── Alterar estado (FUNCIONARIO e ADMIN) ─────────────────
            if ("/estado".equals(path)) {
                int id = Integer.parseInt(request.getParameter("id"));
                EstadoAtividade novoEstado = EstadoAtividade.valueOf(request.getParameter("estado"));
                String observacoes = request.getParameter("observacoes");

                atividadeService.alterarEstado(id, novoEstado, observacoes, utilizador);
                response.sendRedirect(request.getContextPath() + "/atividades");
                return;
            }

            // ── Salvar (criação ou edição completa) ───────────────────
            if ("/salvar".equals(path)) {
                int id = parseInt(request.getParameter("id"), 0);
                Atividade atividade = montarAtividade(request, utilizador);

                if (id == 0) {
                    // CRIAÇÃO — ambos os perfis
                    atividadeService.criar(atividade, utilizador);
                } else {
                    // EDIÇÃO COMPLETA — só ADMIN
                    if (!utilizador.isAdmin()) {
                        response.sendError(HttpServletResponse.SC_FORBIDDEN);
                        return;
                    }
                    atividadeService.editarComoAdmin(atividade);
                }

                response.sendRedirect(request.getContextPath() + "/atividades");
                return;
            }

            response.sendError(HttpServletResponse.SC_NOT_FOUND);

        } catch (IllegalArgumentException exception) {
            // Erro de validação — re-mostra formulário com mensagem
            try {
                prepararFormulario(request, utilizador);
            } catch (SQLException sqlException) {
                throw new ServletException("Erro ao preparar formulário.", sqlException);
            }
            request.setAttribute("erro", exception.getMessage());

            // Decide que view re-mostrar
            if ("/estado".equals(path)) {
                int id = parseInt(request.getParameter("id"), 0);
                try {
                    atividadeService.procurarPorId(id).ifPresent(a ->
                            request.setAttribute("atividade", a));
                } catch (SQLException ignored) {}
                request.setAttribute("estados", EstadoAtividade.values());
                try {
                    request.getRequestDispatcher("/WEB-INF/views/atividade-estado.jsp")
                            .forward(request, response);
                } catch (Exception e) {
                    throw new ServletException(e);
                }
            } else {
                request.setAttribute("atividade", montarAtividade(request, utilizador));
                request.setAttribute("modoEdicaoCompleta", utilizador.isAdmin());
                try {
                    request.getRequestDispatcher("/WEB-INF/views/atividade-form.jsp")
                            .forward(request, response);
                } catch (Exception e) {
                    throw new ServletException(e);
                }
            }

        } catch (SQLException exception) {
            throw new ServletException("Erro ao processar atividade.", exception);
        }
    }

    // ---------------------------------------------------------------
    // AUXILIARES
    // ---------------------------------------------------------------

    private void prepararFormulario(HttpServletRequest request, Utilizador utilizador) throws SQLException {
        request.setAttribute("departamentos", departamentoService.listarTodos());
        request.setAttribute("estados", EstadoAtividade.values());
        // Admin pode atribuir a qualquer funcionário; funcionário não precisa desta lista
        if (utilizador.isAdmin()) {
            request.setAttribute("funcionarios", utilizadorService.listarTodos());
        }
    }

    private Atividade novaAtividade(Utilizador utilizador) {
        Atividade atividade = new Atividade();
        atividade.setFuncionarioId(utilizador.getId());
        atividade.setFuncionarioNome(utilizador.getNome());
        atividade.setDepartamentoId(utilizador.getDepartamentoId() == null ? 0 : utilizador.getDepartamentoId());
        atividade.setDataInicio(LocalDate.now());
        atividade.setEstado(EstadoAtividade.EM_CURSO);
        return atividade;
    }

    private Atividade montarAtividade(HttpServletRequest request, Utilizador utilizador) {
        Atividade atividade = new Atividade();
        atividade.setId(parseInt(request.getParameter("id"), 0));
        atividade.setDepartamentoId(parseInt(request.getParameter("departamentoId"), 0));
        atividade.setFuncionarioId(parseInt(request.getParameter("funcionarioId"), utilizador.getId()));
        atividade.setSupervisorId(parseNullableInt(request.getParameter("supervisorId")));
        atividade.setAtividade(request.getParameter("atividade"));
        atividade.setDataInicio(parseDate(request.getParameter("dataInicio"), LocalDate.now()));
        atividade.setDataConclusao(parseNullableDate(request.getParameter("dataConclusao")));

        String estadoParam = request.getParameter("estado");
        atividade.setEstado(estadoParam != null && !estadoParam.isBlank()
                ? EstadoAtividade.valueOf(estadoParam)
                : EstadoAtividade.EM_CURSO);

        atividade.setObservacoes(request.getParameter("observacoes"));
        return atividade;
    }

    private Utilizador utilizadorLogado(HttpServletRequest request) {
        return (Utilizador) request.getSession().getAttribute("utilizador");
    }

    private void exigirAdmin(Utilizador utilizador, HttpServletResponse response) throws IOException {
        if (!utilizador.isAdmin()) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Acesso reservado a administradores.");
        }
    }

    private int parseInt(String value, int defaultValue) {
        if (value == null || value.isBlank()) return defaultValue;
        try { return Integer.parseInt(value); } catch (NumberFormatException e) { return defaultValue; }
    }

    private Integer parseNullableInt(String value) {
        if (value == null || value.isBlank()) return null;
        try { return Integer.parseInt(value); } catch (NumberFormatException e) { return null; }
    }

    private LocalDate parseDate(String value, LocalDate defaultValue) {
        if (value == null || value.isBlank()) return defaultValue;
        try { return LocalDate.parse(value); } catch (Exception e) { return defaultValue; }
    }

    private LocalDate parseNullableDate(String value) {
        if (value == null || value.isBlank()) return null;
        try { return LocalDate.parse(value); } catch (Exception e) { return null; }
    }
}