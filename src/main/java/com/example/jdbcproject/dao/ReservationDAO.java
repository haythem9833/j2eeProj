package com.example.jdbcproject.dao;

import com.example.jdbcproject.config.SingletonConnexion;
import com.example.jdbcproject.model.Reservation;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ReservationDAO {

    /**
     * Half-open stay interval [check_in, check_out): overlaps another iff intervals intersect.
     * Only PENDING and CONFIRMED block new bookings; CANCELLED frees the slot.
     */
    public boolean hasBlockingOverlap(long roomId, LocalDate checkIn, LocalDate checkOut) throws Exception {
        try (Connection conn = SingletonConnexion.getConnection()) {
            return hasBlockingOverlap(conn, roomId, checkIn, checkOut);
        }
    }

    private boolean hasBlockingOverlap(Connection conn, long roomId, LocalDate checkIn, LocalDate checkOut)
            throws Exception {
        String sql = """
                SELECT COUNT(*) FROM reservations
                WHERE room_id = ?
                  AND status IN ('PENDING', 'CONFIRMED')
                  AND check_in < ?
                  AND check_out > ?
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, roomId);
            ps.setDate(2, Date.valueOf(checkOut));
            ps.setDate(3, Date.valueOf(checkIn));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Inserts only if the room has no overlapping active reservation (same transaction, serializable).
     *
     * @return generated id if inserted, empty if dates conflict
     */
    public Optional<Long> insertIfNoConflict(Reservation r) throws Exception {
        try (Connection conn = SingletonConnexion.getConnection()) {
            int prevIsolation = conn.getTransactionIsolation();
            conn.setTransactionIsolation(Connection.TRANSACTION_SERIALIZABLE);
            conn.setAutoCommit(false);
            try {
                if (hasBlockingOverlap(conn, r.getRoomId(), r.getCheckIn(), r.getCheckOut())) {
                    conn.rollback();
                    return Optional.empty();
                }
                long id = insert(conn, r);
                conn.commit();
                return Optional.of(id);
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
                conn.setTransactionIsolation(prevIsolation);
            }
        }
    }

    public long insert(Reservation r) throws Exception {
        try (Connection conn = SingletonConnexion.getConnection()) {
            return insert(conn, r);
        }
    }

    private long insert(Connection conn, Reservation r) throws Exception {
        String sql = """
                INSERT INTO reservations (user_id, room_id, check_in, check_out, guest_count, special_requests, status)
                VALUES (?,?,?,?,?,?,?)
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setLong(1, r.getUserId());
            ps.setLong(2, r.getRoomId());
            ps.setDate(3, Date.valueOf(r.getCheckIn()));
            ps.setDate(4, Date.valueOf(r.getCheckOut()));
            ps.setInt(5, r.getGuestCount());
            ps.setString(6, blankToNull(r.getSpecialRequests()));
            ps.setString(7, r.getStatus() != null ? r.getStatus() : "PENDING");
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getLong(1);
                }
            }
            throw new IllegalStateException("No generated reservation id");
        }
    }

    public List<Reservation> findAllForAdmin() throws Exception {
        String sql = """
                SELECT r.id, r.user_id, r.room_id, r.check_in, r.check_out, r.guest_count, r.special_requests, r.status, r.created_at,
                       u.email AS guest_email,
                       CONCAT(u.first_name, ' ', u.last_name) AS guest_name,
                       rm.name AS room_name,
                       rm.price_per_night
                FROM reservations r
                JOIN users u ON u.id = r.user_id
                JOIN rooms rm ON rm.id = r.room_id
                ORDER BY r.created_at DESC
                """;
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return mapList(rs);
        }
    }

    public List<Reservation> findByUserId(long userId) throws Exception {
        String sql = """
                SELECT r.id, r.user_id, r.room_id, r.check_in, r.check_out, r.guest_count, r.special_requests, r.status, r.created_at,
                       u.email AS guest_email,
                       CONCAT(u.first_name, ' ', u.last_name) AS guest_name,
                       rm.name AS room_name,
                       rm.price_per_night
                FROM reservations r
                JOIN users u ON u.id = r.user_id
                JOIN rooms rm ON rm.id = r.room_id
                WHERE r.user_id = ?
                ORDER BY r.check_in DESC
                """;
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return mapList(rs);
            }
        }
    }

    public void updateStatus(long reservationId, String status) throws Exception {
        String sql = "UPDATE reservations SET status = ? WHERE id = ?";
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setLong(2, reservationId);
            ps.executeUpdate();
        }
    }

    private static List<Reservation> mapList(ResultSet rs) throws Exception {
        List<Reservation> list = new ArrayList<>();
        while (rs.next()) {
            list.add(mapDetailRow(rs));
        }
        return list;
    }

    private static Reservation mapDetailRow(ResultSet rs) throws Exception {
        Reservation r = new Reservation();
        r.setId(rs.getLong("id"));
        r.setUserId(rs.getLong("user_id"));
        r.setRoomId(rs.getLong("room_id"));
        r.setCheckIn(rs.getDate("check_in").toLocalDate());
        r.setCheckOut(rs.getDate("check_out").toLocalDate());
        r.setGuestCount(rs.getInt("guest_count"));
        r.setSpecialRequests(rs.getString("special_requests"));
        r.setStatus(rs.getString("status"));
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) {
            r.setCreatedAt(ts.toLocalDateTime());
        }
        r.setGuestEmail(rs.getString("guest_email"));
        r.setGuestName(rs.getString("guest_name"));
        r.setRoomName(rs.getString("room_name"));
        BigDecimal p = rs.getBigDecimal("price_per_night");
        r.setPricePerNight(p);
        return r;
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }
}
