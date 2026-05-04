<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.jdbcproject.model.Reservation" %>
<%@ page import="java.time.temporal.ChronoUnit" %>
<%
  @SuppressWarnings("unchecked")
  List<Reservation> reservations = (List<Reservation>) request.getAttribute("reservations");
  if (reservations == null) {
    reservations = java.util.Collections.emptyList();
  }
  String ctx = request.getContextPath();
  Boolean welcome = (Boolean) request.getAttribute("flashWelcome");
  Boolean booked = (Boolean) request.getAttribute("flashReserved");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My bookings — Grand Horizon Hotel</title>
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;600;700&family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="<%= ctx %>/css/grand-horizon.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/fragments/nav.jsp"/>
<div class="dashboard-shell">
  <div class="page-intro">
    <h1>Your stays</h1>
    <p>Track confirmations and estimates for reservations made from the main site.</p>
  </div>
  <% if (Boolean.TRUE.equals(welcome)) { %>
    <div class="banner-notice"><div class="banner-notice-inner flash">Welcome aboard — your traveler profile is ready.</div></div>
  <% } %>
  <% if (Boolean.TRUE.equals(booked)) { %>
    <div class="banner-notice"><div class="banner-notice-inner flash">Reservation saved — awaiting admin confirmation.</div></div>
  <% } %>
  <% if (reservations.isEmpty()) { %>
    <div class="banner-notice"><div class="banner-notice-inner">You haven’t booked a stay yet. <a href="<%= ctx %>/home#reservation">Reserve a room</a>.</div></div>
  <% } %>
  <% if (!reservations.isEmpty()) { %>
    <div class="table-wrap">
      <table class="data-table">
        <thead>
          <tr>
            <th>Room</th>
            <th>Dates</th>
            <th>Guests</th>
            <th>Est. stay total</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
        <% for (Reservation r : reservations) {
             long nights = ChronoUnit.DAYS.between(r.getCheckIn(), r.getCheckOut());
             if (nights < 1) nights = 1;
             java.math.BigDecimal total = java.math.BigDecimal.ZERO;
             if (r.getPricePerNight() != null) {
               total = r.getPricePerNight().multiply(java.math.BigDecimal.valueOf(nights)).setScale(2, java.math.RoundingMode.HALF_UP);
             }
             String st = r.getStatus() != null ? r.getStatus() : "";
             String statusCls;
             if ("CONFIRMED".equals(st)) {
               statusCls = "confirmed";
             } else if ("CANCELLED".equals(st)) {
               statusCls = "cancelled";
             } else {
               statusCls = "pending";
             }
        %>
          <tr>
            <td><%= r.getRoomName() != null ? r.getRoomName() : ("Room #" + r.getRoomId()) %></td>
            <td><%= r.getCheckIn() %> &#8594; <%= r.getCheckOut() %>
              <div style="color:#777;font-size:0.8rem;"><%= nights %> nights</div>
            </td>
            <td><%= r.getGuestCount() %></td>
            <td>$<%= total.stripTrailingZeros().toPlainString() %></td>
            <td><span class="status-pill <%= statusCls %>"><%= r.getStatus() %></span></td>
          </tr>
        <% } %>
        </tbody>
      </table>
    </div>
  <% } %>
</div>
<script>
window.addEventListener('scroll', () => {
  const el=document.getElementById('navbar');
  if(el) el.classList.toggle('scrolled', window.scrollY>60);
});
</script>
</body>
</html>
