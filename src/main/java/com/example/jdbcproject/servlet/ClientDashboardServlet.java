package com.example.jdbcproject.servlet;

import com.example.jdbcproject.dao.ReservationDAO;
import com.example.jdbcproject.model.User;
import com.example.jdbcproject.util.SessionKeys;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

public class ClientDashboardServlet extends HttpServlet {

    private final ReservationDAO reservationDAO = new ReservationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            User user = (User) req.getSession().getAttribute(SessionKeys.CURRENT_USER);
            req.setAttribute("reservations", reservationDAO.findByUserId(user.getId()));
            if ("1".equals(req.getParameter("welcome"))) {
                req.setAttribute("flashWelcome", true);
            }
            if ("1".equals(req.getParameter("reserved"))) {
                req.setAttribute("flashReserved", true);
            }
            req.getRequestDispatcher("/WEB-INF/jsp/client/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Could not load your reservations", e);
        }
    }
}
