package com.example.jdbcproject.servlet;

import com.example.jdbcproject.dao.RoomDAO;
import com.example.jdbcproject.model.User;
import com.example.jdbcproject.util.SessionKeys;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

public class HomeServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("rooms", roomDAO.findAll());
            User u = (User) req.getSession().getAttribute(SessionKeys.CURRENT_USER);
            boolean canBook = u != null && u.getRole() == User.Role.CLIENT;
            req.setAttribute("canBookReservation", canBook);
            req.setAttribute("reservationNotice", resolveNotice(req));
            req.getRequestDispatcher("/WEB-INF/jsp/home.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Could not load hotel home", e);
        }
    }

    private static String resolveNotice(HttpServletRequest req) {
        String error = req.getParameter("error");
        if ("auth".equals(error)) {
            return "Please log in as a guest (client account) before booking.";
        }
        if ("dates".equals(error)) {
            return "Check-out must be after check-in.";
        }
        if ("room".equals(error)) {
            return "Please choose a valid room.";
        }
        if ("server".equals(error)) {
            return "Something went wrong saving your reservation. Please try again.";
        }
        if ("invalid".equals(error)) {
            return "Please check dates, guests, and room selection, then try again.";
        }
        if ("overlap".equals(error)) {
            return "This room is already booked for part of those dates. Please choose other dates or another room.";
        }
        return null;
    }
}
