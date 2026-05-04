package com.example.jdbcproject.servlet;

import com.example.jdbcproject.dao.ReservationDAO;
import com.example.jdbcproject.dao.RoomDAO;
import com.example.jdbcproject.model.Reservation;
import com.example.jdbcproject.model.User;
import com.example.jdbcproject.util.SessionKeys;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Optional;

public class ReservationServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final ReservationDAO reservationDAO = new ReservationDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String ctx = req.getContextPath();
        try {
            req.setCharacterEncoding("UTF-8");
            User user = (User) req.getSession(false).getAttribute(SessionKeys.CURRENT_USER);
            if (user == null || user.getRole() != User.Role.CLIENT || user.getId() == null) {
                resp.sendRedirect(ctx + "/home?error=auth");
                return;
            }

            String roomIdStr = req.getParameter("roomId");
            String ciStr = req.getParameter("checkIn");
            String coStr = req.getParameter("checkOut");
            String guestStr = req.getParameter("guestCount");
            if (blank(roomIdStr) || blank(ciStr) || blank(coStr) || blank(guestStr)) {
                resp.sendRedirect(ctx + "/home?error=invalid");
                return;
            }

            long roomId;
            try {
                roomId = Long.parseLong(roomIdStr);
            } catch (NumberFormatException e) {
                resp.sendRedirect(ctx + "/home?error=room");
                return;
            }

            LocalDate checkIn = LocalDate.parse(ciStr);
            LocalDate checkOut = LocalDate.parse(coStr);
            int guestCount = Integer.parseInt(guestStr);
            String special = req.getParameter("specialRequests");

            if (!checkOut.isAfter(checkIn)) {
                resp.sendRedirect(ctx + "/home?error=dates");
                return;
            }

            if (roomDAO.findById(roomId).isEmpty()) {
                resp.sendRedirect(ctx + "/home?error=room");
                return;
            }

            Reservation r = new Reservation();
            r.setUserId(user.getId());
            r.setRoomId(roomId);
            r.setCheckIn(checkIn);
            r.setCheckOut(checkOut);
            r.setGuestCount(Math.max(1, Math.min(guestCount, 10)));
            r.setSpecialRequests(special);
            r.setStatus("PENDING");

            Optional<Long> saved = reservationDAO.insertIfNoConflict(r);
            if (saved.isEmpty()) {
                resp.sendRedirect(ctx + "/home?error=overlap");
                return;
            }
            resp.sendRedirect(ctx + "/client/dashboard?reserved=1");
        } catch (DateTimeParseException | NumberFormatException e) {
            resp.sendRedirect(ctx + "/home?error=invalid");
        } catch (Exception e) {
            throw new ServletException("Reservation failed", e);
        }
    }

    private static boolean blank(String value) {
        return value == null || value.isBlank();
    }
}
