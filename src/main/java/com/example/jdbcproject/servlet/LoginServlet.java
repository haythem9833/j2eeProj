package com.example.jdbcproject.servlet;

import com.example.jdbcproject.dao.UserDAO;
import com.example.jdbcproject.model.User;
import com.example.jdbcproject.util.SessionKeys;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Optional;

public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("error", req.getParameter("error"));
        req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setCharacterEncoding("UTF-8");
            String email = req.getParameter("email");
            String password = req.getParameter("password");

            Optional<User> userOpt = userDAO.findByEmail(email);
            if (userOpt.isEmpty() || !userOpt.get().getPassword().equals(password)) {
                resp.sendRedirect(req.getContextPath() + "/login?error=credentials");
                return;
            }

            User sessionUser = userOpt.get();
            sessionUser.setPassword(null);
            req.getSession(true).setAttribute(SessionKeys.CURRENT_USER, sessionUser);

            String ctx = req.getContextPath();
            if (sessionUser.getRole() == User.Role.ADMIN) {
                resp.sendRedirect(ctx + "/admin/dashboard");
            } else {
                resp.sendRedirect(ctx + "/client/dashboard");
            }
        } catch (Exception e) {
            throw new ServletException("Login failed", e);
        }
    }
}
