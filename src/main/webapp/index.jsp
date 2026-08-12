<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <title>VOLTMETER · Electricity Bill Calculator</title>
    <meta name="description" content="Slab-based electricity bill calculator with a dark glassmorphic meter design.">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="glow glow-a"></div>
<div class="glow glow-b"></div>
<div class="grid-overlay"></div>

<header class="site-nav">
    <div class="brand">
        <span class="brand-mark"><i class="bi bi-lightning-charge-fill"></i></span>
        <span class="brand-text">VOLT<span class="brand-accent">METER</span></span>
    </div>

    <nav class="pill-nav d-none d-lg-flex" id="pillNav">
        <a href="#meter" class="pill-link active" data-section="meter"><i class="bi bi-speedometer2"></i><span>Meter</span></a>
        <a href="#tariff" class="pill-link" data-section="tariff"><i class="bi bi-layers-half"></i><span>Tariff</span></a>
        <a href="#about" class="pill-link" data-section="about"><i class="bi bi-info-circle"></i><span>About</span></a>
        <span class="pill-indicator"></span>
    </nav>

    <button class="hamburger d-lg-none" id="hamburgerBtn" aria-label="Toggle menu" aria-expanded="false">
        <span></span><span></span><span></span>
    </button>
</header>

<nav class="mobile-menu" id="mobileMenu">
    <a href="#meter" class="mobile-link" data-section="meter"><i class="bi bi-speedometer2"></i> Meter</a>
    <a href="#tariff" class="mobile-link" data-section="tariff"><i class="bi bi-layers-half"></i> Tariff</a>
    <a href="#about" class="mobile-link" data-section="about"><i class="bi bi-info-circle"></i> About</a>
</nav>

<main>
    <section id="meter" class="section meter-section">
        <div class="container">
            <div class="section-eyebrow"><i class="bi bi-cpu"></i> Live Java-powered reading</div>
            <h1 class="section-title">Read your meter.<br>Know your bill.</h1>
            <p class="section-lead">Enter your units — the reading is calculated against the slab tariff and presented in a dark glassmorphic utility panel.</p>

            <div class="meter-layout">
                <div class="meter-box glass-panel">
                    <div class="meter-box-header">
                        <div class="meter-plate">
                            <span class="meter-plate-title">UTILITY&nbsp;METER</span>
                            <span class="meter-plate-sub">MODEL VM-350 · SINGLE PHASE</span>
                        </div>
                        <div class="meter-status">
                            <span class="status-dot live"></span>
                            <span>LIVE</span>
                        </div>
                    </div>

                    <div class="meter-glass">
                        <div class="reel-block">
                            <span class="reel-caption">UNITS CONSUMED · kWh</span>
                            <div class="odometer readout" id="unitsOdometer">${unitsValue}</div>
                        </div>

                        <div class="reel-divider"></div>

                        <div class="reel-block">
                            <span class="reel-caption">AMOUNT PAYABLE · ₹</span>
                            <div class="odometer odometer-cost readout" id="costOdometer"><span class="rupee-sign">₹</span>${totalAmount}</div>
                        </div>

                        <div class="meter-sheen"></div>
                    </div>

                    <div class="meter-footer">
                        <div class="led-row">
                            <span class="led led-a on"></span>
                            <span class="led led-b"></span>
                            <span class="led led-c"></span>
                        </div>
                        <span class="meter-serial">SN&nbsp;204-771-093</span>
                    </div>
                </div>

                <div class="control-panel glass-panel">
                    <label for="unitsInput" class="control-label">Units consumed this cycle</label>
                    <form id="billForm" action="calculate" method="post" class="input-form">
                        <div class="input-row">
                            <input type="number" id="unitsInput" class="units-input" min="0" max="999999" step="1" name="units" value="${fn:escapeXml(previousUnits)}" inputmode="numeric" placeholder="e.g. 180">
                            <span class="input-suffix">kWh</span>
                        </div>
                        <input type="range" id="unitsSlider" class="units-slider" min="0" max="600" step="1" value="${empty previousUnits ? 180 : previousUnits}">

                        <div class="control-hint">Calculated live by the Java servlet</div>

                        <hr class="control-hr">

                        <div class="breakdown" id="breakdownList" aria-live="polite">
                            <c:if test="${not empty breakdown}">
                                <c:forEach var="row" items="${breakdown}">
                                    <div class="breakdown-row">
                                        <div class="breakdown-row-top">
                                            <span class="breakdown-label">${fn:escapeXml(row)}</span>
                                            <span class="breakdown-amount">${fn:escapeXml(row)}</span>
                                        </div>
                                        <div class="breakdown-bar"><div class="breakdown-bar-fill" style="width:100%"></div></div>
                                        <div class="breakdown-row-sub">Included in total</div>
                                    </div>
                                </c:forEach>
                            </c:if>
                            <c:if test="${empty breakdown}">
                                <div class="breakdown-row-sub">No consumption recorded yet.</div>
                            </c:if>
                        </div>

                        <div class="total-row">
                            <span>Total payable</span>
                            <span id="totalPayable">₹${totalAmount}</span>
                        </div>

                        <button type="submit" class="submit-btn">Calculate Bill</button>
                    </form>
                </div>
            </div>
        </div>
    </section>

    <section id="tariff" class="section tariff-section">
        <div class="container">
            <div class="section-eyebrow"><i class="bi bi-layers-half"></i> Slab structure</div>
            <h2 class="section-title">The tariff card</h2>
            <p class="section-lead">Charges are calculated progressively — each slab only taxes the units that fall inside it, not the whole reading.</p>

            <div class="tariff-grid">
                <div class="tariff-card glass-panel">
                    <div class="tariff-icon"><i class="bi bi-1-circle"></i></div>
                    <div class="tariff-range">0 - 50 units</div>
                    <div class="tariff-rate">₹3.50<span>/unit</span></div>
                </div>
                <div class="tariff-card glass-panel">
                    <div class="tariff-icon"><i class="bi bi-2-circle"></i></div>
                    <div class="tariff-range">51 - 150 units</div>
                    <div class="tariff-rate">₹4.00<span>/unit</span></div>
                </div>
                <div class="tariff-card glass-panel">
                    <div class="tariff-icon"><i class="bi bi-3-circle"></i></div>
                    <div class="tariff-range">151 - 250 units</div>
                    <div class="tariff-rate">₹5.20<span>/unit</span></div>
                </div>
                <div class="tariff-card glass-panel tariff-card-peak">
                    <div class="tariff-icon"><i class="bi bi-lightning-fill"></i></div>
                    <div class="tariff-range">Above 250 units</div>
                    <div class="tariff-rate">₹6.50<span>/unit</span></div>
                </div>
            </div>

            <div class="glass-panel tariff-table-wrap">
                <table class="table tariff-table mb-0">
                    <thead>
                    <tr>
                        <th>Slab</th>
                        <th>Unit range</th>
                        <th>Rate</th>
                        <th class="text-end">Max charge in slab</th>
                    </tr>
                    </thead>
                    <tbody>
                    <tr>
                        <td>Slab 1</td>
                        <td>0 - 50 units</td>
                        <td>₹3.50 / unit</td>
                        <td class="text-end">₹175.00</td>
                    </tr>
                    <tr>
                        <td>Slab 2</td>
                        <td>51 - 150 units</td>
                        <td>₹4.00 / unit</td>
                        <td class="text-end">₹400.00</td>
                    </tr>
                    <tr>
                        <td>Slab 3</td>
                        <td>151 - 250 units</td>
                        <td>₹5.20 / unit</td>
                        <td class="text-end">₹520.00</td>
                    </tr>
                    <tr>
                        <td>Slab 4</td>
                        <td>Above 250 units</td>
                        <td>₹6.50 / unit</td>
                        <td class="text-end">—</td>
                    </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <section id="about" class="section about-section">
        <div class="container">
            <div class="section-eyebrow"><i class="bi bi-info-circle"></i> How it works</div>
            <h2 class="section-title">About this meter</h2>

            <div class="about-grid">
                <div class="glass-panel about-card">
                    <div class="about-card-icon"><i class="bi bi-hdd-network"></i></div>
                    <h3>Server-side calculation</h3>
                    <p>Each reading is submitted to the Java servlet, where the tariff is applied and the exact bill is returned to the page without any fake browser-side math.</p>
                </div>
                <div class="glass-panel about-card">
                    <div class="about-card-icon"><i class="bi bi-arrow-repeat"></i></div>
                    <h3>Responsive layout</h3>
                    <p>The interface adapts smoothly between desktop and mobile with a floating nav, glass cards, and a utility-style form built from Bootstrap and custom CSS.</p>
                </div>
                <div class="glass-panel about-card">
                    <div class="about-card-icon"><i class="bi bi-phone"></i></div>
                    <h3>Built for every screen</h3>
                    <p>The layout remains legible on any device while preserving the modern utility-meter aesthetic from the previous design.</p>
                </div>
            </div>

            <div class="glass-panel about-note">
                <i class="bi bi-quote"></i>
                <p>Built as a Java servlet-based slab calculator, styled as a dark, glassmorphic control panel with a clean meter-inspired readout.</p>
            </div>
        </div>
    </section>
</main>

<footer class="site-footer">
    <div class="container">
        <span>© 2026 VoltMeter · Java Servlet + Bootstrap demo</span>
    </div>
</footer>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const $hamburger = $('#hamburgerBtn');
    const $mobileMenu = $('#mobileMenu');
    $hamburger.on('click', function () {
        const isOpen = $mobileMenu.hasClass('open');
        $mobileMenu.toggleClass('open', !isOpen);
        $hamburger.toggleClass('open', !isOpen);
        $hamburger.attr('aria-expanded', String(!isOpen));
    });
    $('.mobile-link, .pill-link').on('click', function () {
        $mobileMenu.removeClass('open');
        $hamburger.removeClass('open');
        $hamburger.attr('aria-expanded', 'false');
    });
</script>
</body>
</html>
