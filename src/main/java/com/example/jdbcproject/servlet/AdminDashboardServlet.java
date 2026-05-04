package com.example.jdbcproject.servlet;

import com.example.jdbcproject.dao.ReservationDAO;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Set;

public class AdminDashboardServlet extends HttpServlet {

    private static final Set<String> ALLOWED_STATUS = Set.of("PENDING", "CONFIRMED", "CANCELLED");

    private final ReservationDAO reservationDAO = new ReservationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("reservations", reservationDAO.findAllForAdmin());
            req.getRequestDispatcher("/WEB-INF/jsp/admin/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Could not load reservations", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setCharacterEncoding("UTF-8");
            long id = Long.parseLong(req.getParameter("reservationId"));
            String status = req.getParameter("newStatus");
            if (status == null || !ALLOWED_STATUS.contains(status)) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                return;
            }
            reservationDAO.updateStatus(id, status);
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        } catch (Exception e) {
            throw new ServletException("Could not update reservation", e);
        }
    }
}
