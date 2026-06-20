package com.taskcontrol.servlet;

import com.taskcontrol.model.Atividade;
import com.taskcontrol.model.EstadoAtividade;
import com.taskcontrol.model.Utilizador;
import com.taskcontrol.service.AtividadeService;
import com.taskcontrol.service.RelatorioService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private final AtividadeService atividadeService = new AtividadeService();
    private final RelatorioService relatorioService = new RelatorioService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Utilizador utilizador = (Utilizador) request.getSession().getAttribute("utilizador");

        try {
            List<Atividade> atividades = atividadeService.listarPara(utilizador);

            long emCurso   = atividades.stream().filter(a -> a.getEstado() == EstadoAtividade.EM_CURSO).count();
            long concluidas = atividades.stream().filter(a -> a.getEstado() == EstadoAtividade.CONCLUIDO).count();

            request.setAttribute("atividades",  atividades);
            request.setAttribute("total",       atividades.size());
            request.setAttribute("emCurso",     emCurso);
            request.setAttribute("concluidas",  concluidas);

            // ADMIN: dados extra para o painel de gestão
            if (utilizador.isAdmin()) {
                int ano = relatorioService.anoAtual();
                int mes = relatorioService.mesAtual();
                // Top funcionários do mês corrente para o widget do dashboard admin
                request.setAttribute("resumoMes", relatorioService.resumoGeral(ano, mes));
                request.setAttribute("meAtual", mes);
                request.setAttribute("anoAtual", ano);
            }

            request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp")
                    .forward(request, response);

        } catch (SQLException exception) {
            throw new ServletException("Erro ao carregar dashboard.", exception);
        }
    }
}