package com.taskcontrol.servlet;

import com.taskcontrol.model.Perfil;
import com.taskcontrol.model.Utilizador;
import com.taskcontrol.service.DepartamentoService;
import com.taskcontrol.service.UtilizadorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/utilizadores/*")
public class UtilizadorServlet extends HttpServlet {
    private final UtilizadorService utilizadorService = new UtilizadorService();
    private final DepartamentoService departamentoService = new DepartamentoService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getPathInfo();

        try {
            if (path == null || "/".equals(path)) {
                request.setAttribute("utilizadores", utilizadorService.listarTodos());
                request.getRequestDispatcher("/WEB-INF/views/utilizadores.jsp")
                        .forward(request, response);
                return;
            }

            if ("/novo".equals(path)) {
                prepararFormulario(request);
                request.setAttribute("utilizadorForm", new Utilizador());
                request.getRequestDispatcher("/WEB-INF/views/utilizador-form.jsp")
                        .forward(request, response);
                return;
            }

            if (path.startsWith("/editar/")) {
                int id = Integer.parseInt(path.substring("/editar/".length()));
                Utilizador utilizador = utilizadorService.procurarPorId(id)
                        .orElseThrow(() -> new ServletException("Utilizador não encontrado."));
                prepararFormulario(request);
                request.setAttribute("utilizadorForm", utilizador);
                request.getRequestDispatcher("/WEB-INF/views/utilizador-form.jsp")
                        .forward(request, response);
                return;
            }

            response.sendError(HttpServletResponse.SC_NOT_FOUND);

        } catch (SQLException exception) {
            throw new ServletException("Erro ao carregar utilizadores.", exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = parseInt(request.getParameter("id"), 0);

        try {
            String nome = request.getParameter("nome");
            String email = request.getParameter("email");
            String senha = request.getParameter("senha");
            String perfilParam = request.getParameter("perfil");
            String cargo = request.getParameter("cargo");
            Integer departamentoId = parseNullableInt(request.getParameter("departamentoId"));

            // FIX: perfil nulo/inválido dá mensagem clara em vez de NPE
            if (perfilParam == null || perfilParam.isBlank()) {
                throw new IllegalArgumentException("O perfil é obrigatório.");
            }
            Perfil perfil;
            try {
                perfil = Perfil.valueOf(perfilParam);
            } catch (IllegalArgumentException e) {
                throw new IllegalArgumentException("Perfil inválido: " + perfilParam);
            }

            if (id == 0) {
                // CRIAÇÃO: senha obrigatória
                utilizadorService.criar(nome, email, senha, perfil, cargo, departamentoId);
            } else {
                // EDIÇÃO: ativo vem do checkbox; senha vazia = manter actual
                boolean ativo = "on".equals(request.getParameter("ativo"));
                utilizadorService.atualizar(id, nome, email, perfil, cargo, departamentoId, ativo);
                // FIX: alterarSenha separado — só executa se senha não for vazia
                utilizadorService.alterarSenha(id, senha);
            }

            response.sendRedirect(request.getContextPath() + "/utilizadores");

        } catch (IllegalArgumentException exception) {
            // Erros de validação: re-mostrar formulário com mensagem
            try {
                prepararFormulario(request);
            } catch (SQLException sqlException) {
                throw new ServletException("Erro ao preparar formulário.", sqlException);
            }
            request.setAttribute("erro", exception.getMessage());
            request.setAttribute("utilizadorForm", montarUtilizador(request, id));
            request.getRequestDispatcher("/WEB-INF/views/utilizador-form.jsp")
                    .forward(request, response);

        } catch (SQLException exception) {
            throw new ServletException("Erro ao salvar utilizador.", exception);
        }
    }

    private void prepararFormulario(HttpServletRequest request) throws SQLException {
        request.setAttribute("departamentos", departamentoService.listarTodos());
        request.setAttribute("perfis", Perfil.values()); // passa os perfis disponíveis ao JSP
    }

    private Utilizador montarUtilizador(HttpServletRequest request, int id) {
        Utilizador utilizador = new Utilizador();
        utilizador.setId(id);
        utilizador.setNome(request.getParameter("nome"));
        utilizador.setEmail(request.getParameter("email"));
        String perfilParam = request.getParameter("perfil");
        if (perfilParam != null && !perfilParam.isBlank()) {
            try {
                utilizador.setPerfil(Perfil.valueOf(perfilParam));
            } catch (IllegalArgumentException ignored) {
                // perfil inválido: deixa null, o formulário mostrará sem selecção
            }
        }
        utilizador.setCargo(request.getParameter("cargo"));
        utilizador.setDepartamentoId(parseNullableInt(request.getParameter("departamentoId")));
        utilizador.setAtivo("on".equals(request.getParameter("ativo")));
        return utilizador;
    }

    private int parseInt(String value, int defaultValue) {
        if (value == null || value.isBlank()) return defaultValue;
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private Integer parseNullableInt(String value) {
        if (value == null || value.isBlank()) return null;
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return null;
        }
    }
}