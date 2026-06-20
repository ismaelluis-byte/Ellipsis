package com.taskcontrol.servlet;

import com.taskcontrol.model.Utilizador;
import com.taskcontrol.service.RelatorioService;
import com.taskcontrol.service.UtilizadorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Rotas:
 *
 * GET /relatorios              → resumo geral de todos os funcionários
 *                                parâmetros: ?ano=2025&mes=6  (mes=0 = ano inteiro)
 *
 * GET /relatorios/funcionario/{id} → detalhe de atividades de um funcionário
 *                                    parâmetros: ?ano=2025&mes=6
 *
 * Acesso exclusivo ADMIN — o AuthorizationFilter bloqueia antes de chegar aqui,
 * mas mantemos a verificação por defesa em profundidade.
 */
@WebServlet("/relatorios/*")
public class RelatorioServlet extends HttpServlet {
    private final RelatorioService relatorioService = new RelatorioService();
    private final UtilizadorService utilizadorService = new UtilizadorService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Utilizador utilizador = (Utilizador) request.getSession().getAttribute("utilizador");

        // Defesa em profundidade — não deve chegar aqui por causa do filtro, mas por garantia
        if (utilizador == null || !utilizador.isAdmin()) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Acesso reservado a administradores.");
            return;
        }

        String path = request.getPathInfo();
        int ano = parseIntParam(request.getParameter("ano"), relatorioService.anoAtual());
        int mes = parseIntParam(request.getParameter("mes"), relatorioService.mesAtual());

        // Garante limites válidos
        if (mes < 0 || mes > 12) mes = 0;
        if (ano < 2000 || ano > 2100) ano = relatorioService.anoAtual();

        try {
            // ── Detalhe de um funcionário ─────────────────────────────
            if (path != null && path.startsWith("/funcionario/")) {
                int funcionarioId = Integer.parseInt(path.substring("/funcionario/".length()));

                Utilizador funcionario = utilizadorService.procurarPorId(funcionarioId)
                        .orElseThrow(() -> new ServletException("Funcionário não encontrado."));

                request.setAttribute("funcionario", funcionario);
                request.setAttribute("atividades",
                        relatorioService.detalhesFuncionario(funcionarioId, ano, mes));
                request.setAttribute("ano", ano);
                request.setAttribute("mes", mes);
                request.setAttribute("anoAtual", relatorioService.anoAtual());
                request.setAttribute("meses", nomeMeses());
                request.getRequestDispatcher("/WEB-INF/views/relatorio-funcionario.jsp")
                        .forward(request, response);
                return;
            }

            // ── Resumo geral ──────────────────────────────────────────
            request.setAttribute("relatorio", relatorioService.resumoGeral(ano, mes));
            request.setAttribute("ano", ano);
            request.setAttribute("mes", mes);
            request.setAttribute("anoAtual", relatorioService.anoAtual());
            request.setAttribute("meses", nomeMeses());
            request.getRequestDispatcher("/WEB-INF/views/relatorios.jsp")
                    .forward(request, response);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID inválido.");
        } catch (SQLException exception) {
            throw new ServletException("Erro ao carregar relatório.", exception);
        }
    }

    /** Nomes dos meses em português para o <select> do filtro no JSP. */
    private String[] nomeMeses() {
        return new String[]{
                "Todos os meses",  // índice 0
                "Janeiro", "Fevereiro", "Março", "Abril",
                "Maio", "Junho", "Julho", "Agosto",
                "Setembro", "Outubro", "Novembro", "Dezembro"
        };
    }

    private int parseIntParam(String value, int defaultValue) {
        if (value == null || value.isBlank()) return defaultValue;
        try { return Integer.parseInt(value); } catch (NumberFormatException e) { return defaultValue; }
    }
}