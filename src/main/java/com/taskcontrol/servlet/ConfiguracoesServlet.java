package com.taskcontrol.servlet;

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

@WebServlet("/configuracoes")
public class ConfiguracoesServlet extends HttpServlet {

    private final DepartamentoService depService = new DepartamentoService();
    private final UtilizadorService   utiService = new UtilizadorService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        Utilizador u = (Utilizador) req.getSession().getAttribute("utilizador");
        if (u == null || !u.isAdmin()) {
            resp.sendRedirect("dashboard");
            return;
        }

        try {
            req.setAttribute("totalDepartamentos", depService.listarTodos().size());
            req.setAttribute("totalUtilizadores",  utiService.listarTodos().size());
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        req.getRequestDispatcher("/WEB-INF/views/configuracoes.jsp").forward(req, resp);
    }
}
