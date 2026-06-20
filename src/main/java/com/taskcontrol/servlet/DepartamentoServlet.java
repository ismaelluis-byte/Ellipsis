package com.taskcontrol.servlet;

import com.taskcontrol.model.Departamento;
import com.taskcontrol.model.Utilizador;
import com.taskcontrol.service.DepartamentoService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(urlPatterns = {"/configuracoes/departamentos", "/configuracoes/departamentos/*"})
public class DepartamentoServlet extends HttpServlet {

    private final DepartamentoService service = new DepartamentoService();

    /* ─────────────────────── Segurança ─────────────────────── */
    private boolean isAdmin(HttpServletRequest req) {
        Utilizador u = (Utilizador) req.getSession().getAttribute("utilizador");
        return u != null && u.isAdmin();
    }

    private void redireccionarSemPermissao(HttpServletResponse resp) throws IOException {
        resp.sendRedirect("../dashboard");
    }

    /* ─────────────────────── GET ─────────────────────── */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) { redireccionarSemPermissao(resp); return; }

        String pathInfo = req.getPathInfo(); // null | /novo | /editar | /eliminar

        try {
            if (pathInfo == null || pathInfo.equals("/")) {
                // ── Lista todos os departamentos ──
                List<Departamento> deps = service.listarTodos();
                req.setAttribute("departamentos", deps);
                req.setAttribute("paginaActiva", "departamentos");
                req.getRequestDispatcher("/WEB-INF/views/departamentos.jsp")
                   .forward(req, resp);

            } else if (pathInfo.equals("/novo")) {
                req.setAttribute("departamento", new Departamento());
                req.getRequestDispatcher("/WEB-INF/views/departamento-form.jsp")
                   .forward(req, resp);

            } else if (pathInfo.equals("/editar")) {
                int id = Integer.parseInt(req.getParameter("id"));
                Departamento dep = service.buscarPorId(id);
                if (dep == null) { resp.sendRedirect("../configuracoes/departamentos"); return; }
                req.setAttribute("departamento", dep);
                req.getRequestDispatcher("/WEB-INF/views/departamento-form.jsp")
                   .forward(req, resp);

            } else if (pathInfo.equals("/eliminar")) {
                int id = Integer.parseInt(req.getParameter("id"));
                boolean ok = service.eliminar(id);
                if (!ok)
                    req.getSession().setAttribute("erroEliminar",
                        "Não é possível eliminar: o departamento tem utilizadores ou atividades associadas.");
                resp.sendRedirect(req.getContextPath() + "/configuracoes/departamentos");
            }

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    /* ─────────────────────── POST (salvar) ─────────────────────── */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) { redireccionarSemPermissao(resp); return; }

        req.setCharacterEncoding("UTF-8");
        int    id   = Integer.parseInt(req.getParameter("id"));
        String nome = req.getParameter("nome");

        Departamento dep = new Departamento(id, nome);
        try {
            service.salvar(dep);
            resp.sendRedirect(req.getContextPath() + "/configuracoes/departamentos");
        } catch (IllegalArgumentException e) {
            req.setAttribute("erro", e.getMessage());
            req.setAttribute("departamento", dep);
            req.getRequestDispatcher("/WEB-INF/views/departamento-form.jsp")
               .forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
