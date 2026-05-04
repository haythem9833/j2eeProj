package com.example.jdbcproject.dao;

import com.example.jdbcproject.config.SingletonConnexion;
import com.example.jdbcproject.model.Room;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class RoomDAO {

    public List<Room> findAll() throws Exception {
        String sql = "SELECT id, name, category, description, price_per_night, badge, image_url FROM rooms ORDER BY id";
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<Room> rooms = new ArrayList<>();
            while (rs.next()) {
                rooms.add(mapRow(rs));
            }
            return rooms;
        }
    }

    public Optional<Room> findById(long id) throws Exception {
        String sql = """
                SELECT id, name, category, description, price_per_night, badge, image_url
                FROM rooms WHERE id = ?
                """;
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
                return Optional.empty();
            }
        }
    }

    private static Room mapRow(ResultSet rs) throws Exception {
        Room r = new Room();
        r.setId(rs.getLong("id"));
        r.setName(rs.getString("name"));
        r.setCategory(rs.getString("category"));
        r.setDescription(rs.getString("description"));
        BigDecimal price = rs.getBigDecimal("price_per_night");
        r.setPricePerNight(price);
        r.setBadge(rs.getString("badge"));
        r.setImageUrl(rs.getString("image_url"));
        return r;
    }
}
