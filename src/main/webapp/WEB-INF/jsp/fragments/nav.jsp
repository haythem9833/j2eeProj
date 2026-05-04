<%@ page pageEncoding="UTF-8" %>
<%@ page import="com.example.jdbcproject.model.User" %>
<%
  User navUser = (User) session.getAttribute("currentUser");
  String ctx = request.getContextPath();
%>
<nav class="navbar" id="navbar">
  <a href="<%= ctx %>/home" class="nav-brand">Grand Horizon</a>
  <ul class="nav-links">
    <li><a href="<%= ctx %>/home#rooms">Rooms</a></li>
    <li><a href="<%= ctx %>/home#features">Amenities</a></li>
    <li><a href="<%= ctx %>/home#reservation">Reserve</a></li>
    <li><a href="<%= ctx %>/home#testimonials">Reviews</a></li>
  </ul>
  <div class="nav-cta-group">
    <% if (navUser == null) { %>
      <a class="btn-nav btn-nav-muted" href="<%= ctx %>/login">Sign in</a>
      <a class="nav-cta" href="<%= ctx %>/register">Register</a>
    <% } else if (navUser.getRole() == User.Role.ADMIN) { %>
      <a class="btn-nav btn-nav-muted" href="<%= ctx %>/admin/dashboard">Admin</a>
      <a class="btn-nav btn-nav-muted" href="<%= ctx %>/home">Site</a>
      <a class="nav-cta" href="<%= ctx %>/logout">Sign out</a>
    <% } else { %>
      <a class="btn-nav btn-nav-muted" href="<%= ctx %>/client/dashboard">My stays</a>
      <a class="nav-cta" href="<%= ctx %>/logout">Sign out</a>
    <% } %>
  </div>
</nav>
