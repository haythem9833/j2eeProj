<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.jdbcproject.model.Room" %>
<%@ page import="com.example.jdbcproject.model.User" %>
<%
  @SuppressWarnings("unchecked")
  List<Room> rooms = (List<Room>) request.getAttribute("rooms");
  if (rooms == null) {
    rooms = java.util.Collections.emptyList();
  }
  Boolean canBook = (Boolean) request.getAttribute("canBookReservation");
  String notice = (String) request.getAttribute("reservationNotice");
  User current = (User) session.getAttribute("currentUser");
  String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Grand Horizon Hotel — Reservation</title>
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;600;700&family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="<%= ctx %>/css/grand-horizon.css">
</head>
<body>

<jsp:include page="/WEB-INF/jsp/fragments/nav.jsp"/>

<% if (notice != null) { %>
  <div class="banner-notice" style="padding-top:88px;">
    <div class="banner-notice-inner"><%= notice %></div>
  </div>
<% } %>

<section class="hero">
  <div class="hero-bg"></div>
  <div class="hero-content">
    <div class="hero-tag">Luxury Redefined</div>
    <h1 class="hero-title">Where Every Stay<br>Becomes a Story</h1>
    <p class="hero-sub">Experience world-class hospitality at Grand Horizon. Nestled between ocean and skyline, your perfect escape awaits.</p>
  </div>
  <div class="hero-scroll">
    Scroll to explore
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#d4c4a8" stroke-width="2"><path d="M12 5v14M19 12l-7 7-7-7"/></svg>
  </div>
</section>

<div class="booking-widget">
  <div class="booking-card">
    <div class="field-group">
      <label>Check-in</label>
      <input type="date" id="checkin">
    </div>
    <div class="field-group">
      <label>Check-out</label>
      <input type="date" id="checkout">
    </div>
    <div class="field-group">
      <label>Guests</label>
      <select id="guests">
        <option>1 Guest</option>
        <option>2 Guests</option>
        <option>3 Guests</option>
        <option>4 Guests</option>
        <option>5+ Guests</option>
      </select>
    </div>
    <div class="field-group">
      <label>Room Type</label>
      <select id="roomtype">
        <option>Any Room</option>
        <option>Deluxe Suite</option>
        <option>Ocean View</option>
        <option>Presidential</option>
        <option>Family Room</option>
      </select>
    </div>
    <div class="field-group">
      <label>Rooms</label>
      <select id="rooms-count">
        <option>1 Room</option>
        <option>2 Rooms</option>
        <option>3 Rooms</option>
      </select>
    </div>
    <button type="button" class="btn-search" onclick="searchRooms()">Search</button>
  </div>
</div>

<section class="section" id="rooms">
  <div class="section-header reveal">
    <div class="section-tag">Accommodations</div>
    <h2 class="section-title">Our Rooms &amp; Suites</h2>
    <div class="section-divider"></div>
  </div>
  <div class="rooms-grid">
    <% for (Room room : rooms) {
          String badge = room.getBadge();
          String img = room.getImageUrl() != null ? room.getImageUrl()
              : "https://images.unsplash.com/photo-1590490360182-c33d57733427?w=600&q=80";
          String priceLabel = room.getPricePerNight() == null ? "—"
              : room.getPricePerNight().stripTrailingZeros().toPlainString();
          String escapedName = room.getName().replace("'", "\\'");
    %>
    <div class="room-card reveal">
      <div class="room-img" style="background-image:url('<%= img %>')">
        <% if (badge != null && !badge.isBlank()) { %>
          <div class="room-badge"><%= badge %></div>
        <% } %>
      </div>
      <div class="room-body">
        <div class="room-type"><%= room.getCategory() %></div>
        <h3 class="room-name"><%= room.getName() %></h3>
        <p class="room-desc"><%= room.getDescription() %></p>
        <div class="room-amenities">
          <span class="amenity"><svg viewBox="0 0 24 24"><path d="M3 12h1m8-9v1m8 8h1M5.6 5.6l.7.7m12.1-.7l-.7.7M8 16a4 4 0 108 0 4 4 0 00-8 0z"/></svg> Spacious</span>
          <span class="amenity"><svg viewBox="0 0 24 24"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/></svg> Comfort</span>
          <span class="amenity"><svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg> Wi‑Fi</span>
        </div>
        <div class="room-footer">
          <div class="room-price">$<%= priceLabel %> <span>/ night</span></div>
          <button type="button" class="btn-book" onclick="selectRoom('<%= escapedName %>', <%= priceLabel %>)">Book</button>
        </div>
      </div>
    </div>
    <% } %>
  </div>
</section>

<section class="features" id="features">
  <div class="features-grid">
    <div class="reveal">
      <div class="feature-icon">
        <svg viewBox="0 0 24 24"><path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/></svg>
      </div>
      <div class="feature-title">World-Class Spa</div>
      <div class="feature-text">Rejuvenate body and mind with our signature treatments and thermal circuits.</div>
    </div>
    <div class="reveal">
      <div class="feature-icon">
        <svg viewBox="0 0 24 24"><path d="M3 3h18v18H3zM12 8v8M8 12h8"/></svg>
      </div>
      <div class="feature-title">Fine Dining</div>
      <div class="feature-text">Restaurant experiences offering global flavors and local delicacies.</div>
    </div>
    <div class="reveal">
      <div class="feature-icon">
        <svg viewBox="0 0 24 24"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75"/></svg>
      </div>
      <div class="feature-title">Concierge 24/7</div>
      <div class="feature-text">Dedicated concierge team ready to fulfill your requests, day or night.</div>
    </div>
    <div class="reveal">
      <div class="feature-icon">
        <svg viewBox="0 0 24 24"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/><circle cx="12" cy="10" r="3"/></svg>
      </div>
      <div class="feature-title">Prime Location</div>
      <div class="feature-text">Steps away from beaches, nightlife, and cultural landmarks.</div>
    </div>
  </div>
</section>

<section class="section reservation-section" id="reservation">
  <div class="section-header reveal">
    <div class="section-tag">Reserve Your Stay</div>
    <h2 class="section-title">Make a Reservation</h2>
    <div class="section-divider"></div>
  </div>
  <div class="reservation-grid">
    <div class="res-info reveal">
      <h3>Your Dream Stay, One Step Away</h3>
      <p>Complete the form and our reservations team will confirm your booking status. Signed-in guests track progress from the client portal; administrators manage every booking from the admin console.</p>
      <ul class="res-details">
        <li>
          <svg viewBox="0 0 24 24"><path d="M22 16.92v3a2 2 0 01-2.18 2 19.79 19.79 0 01-8.63-3.07 19.5 19.5 0 01-6-6A19.79 19.79 0 012.12 4.18 2 2 0 014.11 2h3a2 2 0 012 1.72c.127.96.361 1.903.7 2.81a2 2 0 01-.45 2.11L8.09 9.91a16 16 0 006 6l1.27-1.27a2 2 0 012.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0122 16.92z"/></svg>
          +1 (800) 555-HORIZON
        </li>
        <li>
          <svg viewBox="0 0 24 24"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
          reservations@grandhorizon.com
        </li>
        <li>
          <svg viewBox="0 0 24 24"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/><circle cx="12" cy="10" r="3"/></svg>
          100 Ocean Drive, Miami Beach, FL 33139
        </li>
        <li>
          <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
          Check-in: 3:00 PM &bull; Check-out: 11:00 AM
        </li>
      </ul>
    </div>

    <% if (Boolean.TRUE.equals(canBook)) { %>
    <form class="res-form reveal" id="reservationForm" action="<%= ctx %>/reserve" method="post">
      <div class="form-row">
        <div class="form-group">
          <label>Check-in Date</label>
          <input type="date" name="checkIn" id="res-checkin" required>
        </div>
        <div class="form-group">
          <label>Check-out Date</label>
          <input type="date" name="checkOut" id="res-checkout" required>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>Room</label>
          <select name="roomId" id="roomId" required>
            <option value="">Select a room</option>
            <% for (Room r : rooms) {
                 String lbl = r.getName() + " — $" + r.getPricePerNight().stripTrailingZeros().toPlainString() + "/night";
            %>
            <option value="<%= r.getId() %>"><%= lbl %></option>
            <% } %>
          </select>
        </div>
        <div class="form-group">
          <label>Guests</label>
          <select name="guestCount" id="guestCount" required>
            <% for (int i = 1; i <= 8; i++) { %>
              <option value="<%= i %>"><%= i %> guest<%= i > 1 ? "s" : "" %></option>
            <% } %>
          </select>
        </div>
      </div>
      <div class="form-group">
        <label>Special Requests</label>
        <textarea name="specialRequests" placeholder="Late check-in, dietary requirements, celebrations..."></textarea>
      </div>
      <button type="submit" class="btn-reserve">Complete Reservation</button>
      <p style="margin-top:.75rem;color:#777;font-size:.82rem;text-align:center;">Signed in as <%= current != null ? current.getEmail() : "" %></p>
    </form>
    <% } else { %>
    <div class="res-form reveal">
      <h3 style="font-family:'Playfair Display',serif;margin-bottom:.75rem;">Guest access required</h3>
      <p style="color:#666;margin-bottom:1rem;">Online reservations use your guest account so you can revisit your booking status anytime.</p>
      <% if (current != null && current.getRole() == User.Role.ADMIN) { %>
        <p style="color:#666;">You are logged in as an administrator. Switch to a client account to reserve a stay, or browse rooms on behalf of guests from the reservations console.</p>
        <div style="display:flex;gap:.6rem;margin-top:1rem;flex-wrap:wrap;">
          <a class="nav-cta" style="display:inline-block;" href="<%= ctx %>/admin/dashboard">Go to Admin</a>
          <a class="btn-nav" style="background:#f2ede6;border-radius:8px;display:inline-block;" href="<%= ctx %>/logout">Switch account</a>
        </div>
      <% } else { %>
        <div style="display:flex;gap:.6rem;flex-wrap:wrap;">
          <a class="nav-cta" href="<%= ctx %>/register">Create guest account</a>
          <a class="btn-nav" href="<%= ctx %>/login" style="background:#eee;border-radius:8px;display:inline-block;">Already registered? Sign in</a>
        </div>
      <% } %>
    </div>
    <% } %>
  </div>
</section>

<section class="section" id="testimonials">
  <div class="section-header reveal">
    <div class="section-tag">Guest Stories</div>
    <h2 class="section-title">What Our Guests Say</h2>
    <div class="section-divider"></div>
  </div>
  <div class="testimonials-grid">
    <div class="testimonial-card reveal">
      <div class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
      <p class="testimonial-text">An absolutely magical experience. From the moment we arrived, every detail was perfect.</p>
      <div class="testimonial-author">
        <div class="author-avatar">SM</div>
        <div>
          <div class="author-name">Sarah Mitchell</div>
          <div class="author-loc">New York, USA</div>
        </div>
      </div>
    </div>
    <div class="testimonial-card reveal">
      <div class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
      <p class="testimonial-text">Impeccable service, elevated dining — this is how hospitality should feel.</p>
      <div class="testimonial-author">
        <div class="author-avatar">JT</div>
        <div>
          <div class="author-name">James Thornton</div>
          <div class="author-loc">London, UK</div>
        </div>
      </div>
    </div>
    <div class="testimonial-card reveal">
      <div class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
      <p class="testimonial-text">We celebrated our anniversary here — unforgettable sunsets and spa afternoons.</p>
      <div class="testimonial-author">
        <div class="author-avatar">AK</div>
        <div>
          <div class="author-name">Akiko Kawamura</div>
          <div class="author-loc">Tokyo, Japan</div>
        </div>
      </div>
    </div>
  </div>
</section>

<footer class="footer">
  <div class="footer-grid">
    <div>
      <div class="footer-brand">Grand Horizon</div>
      <p class="footer-text">A five-star sanctuary where luxury meets the horizon. Every stay is crafted to create memories that last a lifetime.</p>
    </div>
    <div>
      <h4>Explore</h4>
      <ul class="footer-links">
        <li><a href="<%= ctx %>/home#rooms">Rooms &amp; Suites</a></li>
        <li><a href="<%= ctx %>/home#features">Amenities</a></li>
        <li><a href="<%= ctx %>/home#reservation">Reservations</a></li>
        <li><a href="<%= ctx %>/home#testimonials">Reviews</a></li>
      </ul>
    </div>
    <div>
      <h4>Guest hub</h4>
      <ul class="footer-links">
        <li><a href="<%= ctx %>/register">Join</a></li>
        <li><a href="<%= ctx %>/login">Sign in</a></li>
        <li><a href="<%= ctx %>/client/dashboard">My bookings</a></li>
      </ul>
    </div>
    <div>
      <h4>Support</h4>
      <ul class="footer-links">
        <li><a href="mailto:reservations@grandhorizon.com">Contact</a></li>
      </ul>
    </div>
  </div>
  <div class="footer-bottom">
    &copy; 2026 Grand Horizon Hotel. All rights reserved.
  </div>
</footer>

<div class="toast" id="toast"></div>

<script>
  (function initDates() {
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    const nextWeek = new Date(today);
    nextWeek.setDate(nextWeek.getDate() + 7);
    const fmt = d => d.toISOString().split('T')[0];

    const ci = document.getElementById('checkin');
    const co = document.getElementById('checkout');
    if (ci && co) {
      ci.value = fmt(tomorrow);
      co.value = fmt(nextWeek);
      ci.min = fmt(today);
      co.min = fmt(tomorrow);
    }
    const rci = document.getElementById('res-checkin');
    const rco = document.getElementById('res-checkout');
    if (rci && rco) {
      rci.value = fmt(tomorrow);
      rco.value = fmt(nextWeek);
      rci.min = fmt(today);
      rco.min = fmt(tomorrow);
    }
  })();

  window.addEventListener('scroll', () => {
    document.getElementById('navbar').classList.toggle('scrolled', window.scrollY > 60);
  });

  function scrollTo(selector) {
    document.querySelector(selector).scrollIntoView({ behavior: 'smooth' });
  }

  function searchRooms() {
    const checkin = document.getElementById('checkin').value;
    const checkout = document.getElementById('checkout').value;
    if (!checkin || !checkout) {
      showToast('Please select check-in and check-out dates.');
      return;
    }
    if (new Date(checkout) <= new Date(checkin)) {
      showToast('Check-out date must be after check-in date.');
      return;
    }
    const nights = Math.ceil((new Date(checkout) - new Date(checkin)) / 86400000);
    showToast('Found availability for ' + nights + ' night' + (nights > 1 ? 's' : '') + '. Scroll down to browse.');
    document.getElementById('rooms').scrollIntoView({ behavior: 'smooth' });
  }

  function selectRoom(name, price) {
    const roomSelect = document.getElementById('roomId');
    if (!roomSelect) return;
    for (let i = 0; i < roomSelect.options.length; i++) {
      if (roomSelect.options[i].text.includes(name)) {
        roomSelect.selectedIndex = i;
        break;
      }
    }
    document.getElementById('reservation').scrollIntoView({ behavior: 'smooth' });
    showToast(name + ' selected — $' + price + '/night. Complete the form below.');
  }

  function showToast(msg) {
    const t = document.getElementById('toast');
    t.textContent = msg;
    t.classList.add('show');
    setTimeout(() => t.classList.remove('show'), 3500);
  }

  const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.classList.add('visible');
      }
    });
  }, { threshold: 0.12 });

  document.querySelectorAll('.reveal').forEach(el => observer.observe(el));
</script>

</body>
</html>
