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

public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setCharacterEncoding("UTF-8");
            String email = req.getParameter("email");
            String password = req.getParameter("password");
            String firstName = req.getParameter("firstName");
            String lastName = req.getParameter("lastName");
            String phone = req.getParameter("phone");

            if (blank(email) || blank(password) || blank(firstName) || blank(lastName)) {
                resp.sendRedirect(req.getContextPath() + "/register?error=fields");
                return;
            }

            Optional<User> existing = userDAO.findByEmail(email);
            if (existing.isPresent()) {
                resp.sendRedirect(req.getContextPath() + "/register?error=taken");
                return;
            }

            User u = new User();
            u.setEmail(email.trim());
            u.setPassword(password);
            u.setFirstName(firstName.trim());
            u.setLastName(lastName.trim());
            u.setPhone(phone != null ? phone.trim() : null);
            u.setRole(User.Role.CLIENT);

            User saved = userDAO.insert(u);
            saved.setPassword(null);
            req.getSession(true).setAttribute(SessionKeys.CURRENT_USER, saved);
            resp.sendRedirect(req.getContextPath() + "/client/dashboard?welcome=1");
        } catch (Exception e) {
            throw new ServletException("Registration failed", e);
        }
    }

    private static boolean blank(String s) {
        return s == null || s.isBlank();
    }
}
