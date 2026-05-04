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
  <title>Sign in — Grand Horizon Hotel</title>
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;600;700&family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="<%= ctx %>/css/grand-horizon.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/fragments/nav.jsp"/>
<div class="auth-shell dashboard-shell">
  <div class="auth-card reveal visible">
    <div class="section-tag" style="text-align:center;">Welcome back</div>
    <h1 class="auth-title">Sign in</h1>
    <p class="auth-sub">Guests reach their booking timeline; admins manage reservations.</p>
    <% if ("credentials".equals(err)) { %>
      <p class="field-error">Those credentials don’t match anyone on file.</p>
    <% } %>
    <form action="<%= ctx %>/login" method="post">
      <div class="form-group">
        <label for="email">Email</label>
        <input id="email" name="email" type="email" required autocomplete="username">
      </div>
      <div class="form-group">
        <label for="password">Password</label>
        <input id="password" name="password" type="password" required autocomplete="current-password">
      </div>
      <button type="submit" class="btn-reserve">Sign in</button>
      <div class="link-muted">Need an account? <a href="<%= ctx %>/register">Create one</a>.</div>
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
