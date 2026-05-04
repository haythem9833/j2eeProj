<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
  String ctx = request.getContextPath();
  String err = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Create account — Grand Horizon Hotel</title>
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;600;700&family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="<%= ctx %>/css/grand-horizon.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/fragments/nav.jsp"/>
<div class="auth-shell dashboard-shell">
  <div class="auth-card reveal visible">
    <div class="section-tag" style="text-align:center;">Join Grand Horizon</div>
    <h1 class="auth-title">Create guest account</h1>
    <p class="auth-sub">Reservations tie to your email so returning visits stay effortless.</p>
    <% if ("fields".equals(err)) { %>
      <p class="field-error">Please fill in name, email, and password.</p>
    <% } else if ("taken".equals(err)) { %>
      <p class="field-error">That email is already registered.</p>
    <% } %>
    <form action="<%= ctx %>/register" method="post">
      <div class="form-row">
        <div class="form-group">
          <label for="firstName">First name</label>
          <input id="firstName" name="firstName" required>
        </div>
        <div class="form-group">
          <label for="lastName">Last name</label>
          <input id="lastName" name="lastName" required>
        </div>
      </div>
      <div class="form-group">
        <label for="email">Email</label>
        <input id="email" name="email" type="email" autocomplete="username" required>
      </div>
      <div class="form-group">
        <label for="password">Password</label>
        <input id="password" name="password" type="password" autocomplete="new-password" required>
      </div>
      <div class="form-group">
        <label for="phone">Phone</label>
        <input id="phone" name="phone" type="tel" placeholder="+1 (555) 000-0000">
      </div>
      <button type="submit" class="btn-reserve">Create account</button>
      <div class="link-muted">Already have an account? <a href="<%= ctx %>/login">Sign in</a>.</div>
    </form>
    <div class="link-muted"><a href="<%= ctx %>/home">&#8592; Back to hotel site</a></div>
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
