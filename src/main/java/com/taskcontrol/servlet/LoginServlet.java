package com.taskcontrol.servlet;

import com.taskcontrol.model.Utilizador;
import com.taskcontrol.service.AuthService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Optional;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String senha = request.getParameter("senha");

        try {
            Optional<Utilizador> utilizador = authService.autenticar(email, senha);
            if (utilizador.isEmpty()) {
                request.setAttribute("erro", "Email ou senha inválidos.");
                request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
                return;
            }

            HttpSession session = request.getSession(true);
            session.setAttribute("utilizador", utilizador.get());
            response.sendRedirect(request.getContextPath() + "/dashboard");
        } catch (SQLException exception) {
            throw new ServletException("Erro ao autenticar.", exception);
        }
    }
}
