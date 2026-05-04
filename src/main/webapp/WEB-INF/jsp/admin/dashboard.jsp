<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.jdbcproject.model.Reservation" %>
<%@ page import="java.time.temporal.ChronoUnit" %>
<%
  @SuppressWarnings("unchecked")
  List<Reservation> rows = (List<Reservation>) request.getAttribute("reservations");
  if (rows == null) {
    rows = java.util.Collections.emptyList();
  }
  String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin reservations — Grand Horizon Hotel</title>
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;600;700&family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="<%= ctx %>/css/grand-horizon.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/fragments/nav.jsp"/>
<div class="dashboard-shell">
  <div class="page-intro">
    <h1>Reservations overview</h1>
    <p>Review inbound stays from every signed-in guest, then advance each booking toward confirmation.</p>
  </div>
  <% if (rows.isEmpty()) { %>
    <div class="banner-notice" style="max-width:1200px;margin:0 auto 1rem;padding:0;">
      <div class="banner-notice-inner">Nothing on the calendar yet — encourage guests to reserve from the public site.</div>
    </div>
  <% } %>
  <div class="table-wrap">
    <table class="data-table">
      <thead>
        <tr>
          <th>Guest</th>
          <th>Room</th>
          <th>Stay</th>
          <th>Guests</th>
          <th>Estimate</th>
          <th>Status</th>
          <th>Notes</th>
          <th>Update</th>
        </tr>
      </thead>
      <tbody>
      <% for (Reservation r : rows) {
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
          <td><%= r.getGuestName() %><div style="color:#777;font-size:0.8rem;"><%= r.getGuestEmail() %></div></td>
          <td><%= r.getRoomName() %></td>
          <td><%= r.getCheckIn() %> &#8594; <%= r.getCheckOut() %><div style="color:#777;font-size:0.8rem;"><%= nights %> nights</div></td>
          <td><%= r.getGuestCount() %></td>
          <td>$<%= total.stripTrailingZeros().toPlainString() %></td>
          <td><span class="status-pill <%= statusCls %>"><%= r.getStatus() %></span></td>
          <td style="font-size:0.85rem;color:#666;"><%= r.getSpecialRequests() != null ? r.getSpecialRequests() : "—" %></td>
          <td style="white-space:nowrap;">
            <form method="post" action="<%= ctx %>/admin/dashboard" class="inline-actions">
              <input type="hidden" name="reservationId" value="<%= r.getId() %>"/>
              <select name="newStatus">
                <% for (String option : java.util.Arrays.asList("PENDING", "CONFIRMED", "CANCELLED")) { %>
                  <option value="<%= option %>" <%= option.equals(r.getStatus()) ? "selected" : "" %>><%= option.toLowerCase() %></option>
                <% } %>
              </select>
              <button type="submit">Save</button>
            </form>
          </td>
        </tr>
      <% } %>
      </tbody>
    </table>
  </div>
</div>
<script>
window.addEventListener('scroll', () => {
  const el=document.getElementById('navbar');
  if(el) el.classList.toggle('scrolled', window.scrollY>60);
});
</script>
</body>
</html>
