package com.example.jdbcproject.dao;

import com.example.jdbcproject.config.SingletonConnexion;
import com.example.jdbcproject.model.User;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.Optional;

public class UserDAO {

    public Optional<User> findByEmail(String email) throws Exception {
        String sql = "SELECT id, email, password, first_name, last_name, phone, role FROM users WHERE email = ?";
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
                return Optional.empty();
            }
        }
    }

    public User insert(User user) throws Exception {
        String sql = """
                INSERT INTO users (email, password, first_name, last_name, phone, role)
                VALUES (?,?,?,?,?,?)
                """;
        try (Connection conn = SingletonConnexion.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, user.getEmail());
            ps.setString(2, user.getPassword());
            ps.setString(3, user.getFirstName());
            ps.setString(4, user.getLastName());
            ps.setString(5, emptyToNull(user.getPhone()));
            ps.setString(6, user.getRole().name());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    user.setId(keys.getLong(1));
                }
            }
            return user;
        }
    }

    private static User mapRow(ResultSet rs) throws Exception {
        User u = new User();
        u.setId(rs.getLong("id"));
        u.setEmail(rs.getString("email"));
        u.setPassword(rs.getString("password"));
        u.setFirstName(rs.getString("first_name"));
        u.setLastName(rs.getString("last_name"));
        u.setPhone(rs.getString("phone"));
        u.setRole(User.Role.valueOf(rs.getString("role")));
        return u;
    }

    private static String emptyToNull(String s) {
        return (s != null && s.isBlank()) ? null : s;
    }

}
