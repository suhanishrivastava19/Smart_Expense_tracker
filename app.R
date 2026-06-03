# ============================================================
# app.R — Smart Expense Tracker & Budget Analyzer
# Updated: Signup/Signin, Alerts Page, Horizontal Nav,
#          App Logo, QR Code, Responsive UI
# Run: shiny::runApp("SmartExpenseTracker")
# ============================================================

# ── 1. PACKAGES ─────────────────────────────────────────────
required_packages <- c("shiny","shinyWidgets","DT","ggplot2",
                        "dplyr","lubridate","scales")
for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) install.packages(pkg)
}
library(shiny); library(shinyWidgets); library(DT)
library(ggplot2); library(dplyr); library(lubridate); library(scales)

source("functions.R")

# ── 2. CSS ──────────────────────────────────────────────────
APP_CSS <- "
@import url('https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap');

:root {
  --bg:        #070b14;
  --bg2:       #0d1117;
  --card:      #111827;
  --border:    #1f2937;
  --accent:    #6366f1;
  --acc2:      #06b6d4;
  --acc3:      #f97316;
  --success:   #22c55e;
  --warning:   #f59e0b;
  --danger:    #ef4444;
  --text:      #f1f5f9;
  --muted:     #94a3b8;
  --font:      'Outfit', sans-serif;
  --mono:      'JetBrains Mono', monospace;
  --r:         14px;
  --nav-h:     64px;
}
body.light-mode {
  --bg:      #f0f4f8;
  --bg2:     #ffffff;
  --card:    #ffffff;
  --border:  #e2e8f0;
  --text:    #0f172a;
  --muted:   #475569;
}

*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html, body {
  background: var(--bg) !important;
  color: var(--text) !important;
  font-family: var(--font) !important;
  min-height: 100vh;
  overflow-x: hidden;
}

/* ── AUTH SCREENS ── */
.auth-root {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: var(--bg);
  padding: 20px;
  position: relative;
  overflow: hidden;
}
.auth-root::before {
  content: '';
  position: absolute;
  width: 600px; height: 600px;
  border-radius: 50%;
  background: radial-gradient(circle, rgba(99,102,241,0.15), transparent 70%);
  top: -200px; right: -200px;
  pointer-events: none;
}
.auth-root::after {
  content: '';
  position: absolute;
  width: 400px; height: 400px;
  border-radius: 50%;
  background: radial-gradient(circle, rgba(6,182,212,0.1), transparent 70%);
  bottom: -100px; left: -100px;
  pointer-events: none;
}
.auth-wrap {
  display: flex;
  gap: 40px;
  align-items: flex-start;
  z-index: 1;
  flex-wrap: wrap;
  justify-content: center;
  max-width: 900px;
  width: 100%;
}
.auth-left {
  flex: 1; min-width: 260px; max-width: 320px;
  padding-top: 20px;
}
.auth-logo {
  font-size: 40px; margin-bottom: 12px;
}
.auth-brand {
  font-size: 32px; font-weight: 800; line-height: 1.1;
  background: linear-gradient(135deg, var(--accent), var(--acc2));
  -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;
  margin-bottom: 8px;
}
.auth-tagline {
  color: var(--muted); font-size: 15px; margin-bottom: 28px; line-height: 1.6;
}
.auth-feat {
  display: flex; flex-direction: column; gap: 12px;
}
.auth-feat-item {
  display: flex; align-items: center; gap: 10px;
  color: var(--muted); font-size: 14px;
}
.auth-feat-icon {
  width: 30px; height: 30px; border-radius: 8px;
  background: rgba(99,102,241,0.15); display: flex;
  align-items: center; justify-content: center; font-size: 15px; flex-shrink: 0;
}
.auth-box {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 20px;
  padding: 36px 32px;
  width: 380px;
  box-shadow: 0 24px 80px rgba(0,0,0,0.5);
  flex-shrink: 0;
}
.auth-tab-row {
  display: flex; gap: 0; margin-bottom: 28px;
  background: var(--bg2); border-radius: 10px; padding: 4px;
}
.auth-tab {
  flex: 1; text-align: center; padding: 9px;
  border-radius: 8px; cursor: pointer;
  font-size: 14px; font-weight: 600; color: var(--muted);
  transition: all 0.2s; border: none; background: transparent; font-family: var(--font);
}
.auth-tab.active { background: var(--accent); color: #fff; }
.auth-title { font-size: 20px; font-weight: 700; margin-bottom: 4px; }
.auth-sub   { color: var(--muted); font-size: 13px; margin-bottom: 22px; }
.auth-field { margin-bottom: 16px; }
.auth-label { font-size: 12px; font-weight: 600; color: var(--muted);
  text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 6px; display: block; }
.auth-input {
  width: 100%; padding: 11px 14px;
  background: var(--bg2); border: 1px solid var(--border);
  border-radius: 10px; color: var(--text); font-family: var(--font);
  font-size: 14px; transition: border-color 0.2s, box-shadow 0.2s; outline: none;
}
.auth-input:focus { border-color: var(--accent); box-shadow: 0 0 0 3px rgba(99,102,241,0.18); }
.auth-btn {
  width: 100%; padding: 12px;
  background: linear-gradient(135deg, var(--accent), #818cf8);
  border: none; border-radius: 10px; color: #fff;
  font-family: var(--font); font-size: 15px; font-weight: 700;
  cursor: pointer; margin-top: 8px; transition: all 0.2s; letter-spacing: 0.3px;
}
.auth-btn:hover { opacity: 0.9; transform: translateY(-1px); box-shadow: 0 6px 20px rgba(99,102,241,0.4); }
.auth-msg {
  margin-top: 12px; padding: 10px 14px; border-radius: 8px;
  font-size: 13px; font-weight: 500; text-align: center;
}
.auth-msg.ok  { background: rgba(34,197,94,0.12); border:1px solid rgba(34,197,94,0.3); color:#4ade80; }
.auth-msg.err { background: rgba(239,68,68,0.12);  border:1px solid rgba(239,68,68,0.3);  color:#f87171; }

.demo-hint {
  margin-top: 16px; padding: 10px 14px; border-radius: 8px;
  background: rgba(99,102,241,0.08); border: 1px solid rgba(99,102,241,0.2);
  font-size: 12px; color: var(--muted); text-align: center;
}

/* ── TOP NAVBAR ── */
.topnav {
  position: fixed; top: 0; left: 0; right: 0; height: var(--nav-h);
  background: rgba(7,11,20,0.92);
  backdrop-filter: blur(16px);
  border-bottom: 1px solid var(--border);
  display: flex; align-items: center;
  padding: 0 20px; gap: 0; z-index: 200;
}
body.light-mode .topnav { background: rgba(240,244,248,0.92); }
.nav-logo {
  font-size: 20px; font-weight: 800; white-space: nowrap;
  background: linear-gradient(135deg, var(--accent), var(--acc2));
  -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;
  margin-right: 12px; flex-shrink: 0;
}
.nav-logo-icon { font-size: 22px; margin-right: 6px; -webkit-text-fill-color: initial; }
.nav-scroll {
  flex: 1; display: flex; align-items: center; gap: 2px;
  overflow-x: auto; scrollbar-width: none; -ms-overflow-style: none;
  padding: 0 8px;
}
.nav-scroll::-webkit-scrollbar { display: none; }
.nav-btn {
  white-space: nowrap; padding: 8px 14px;
  border: none; background: transparent;
  color: var(--muted); font-family: var(--font); font-size: 13.5px;
  font-weight: 500; cursor: pointer; border-radius: 8px;
  transition: all 0.18s; display: flex; align-items: center; gap: 6px; flex-shrink: 0;
}
.nav-btn:hover  { background: rgba(99,102,241,0.12); color: var(--text); }
.nav-btn.active { background: rgba(99,102,241,0.2); color: var(--accent); font-weight: 600; }
.nav-badge {
  background: var(--danger); color: #fff; font-size: 10px; font-weight: 700;
  border-radius: 99px; padding: 1px 6px; min-width: 18px; text-align: center;
}
.nav-right {
  display: flex; align-items: center; gap: 8px; flex-shrink: 0; margin-left: 8px;
}
.nav-user {
  font-size: 13px; color: var(--muted); white-space: nowrap;
  background: var(--card); border: 1px solid var(--border);
  border-radius: 20px; padding: 5px 12px;
}
.nav-icon-btn {
  width: 36px; height: 36px; border-radius: 10px;
  background: var(--card); border: 1px solid var(--border);
  color: var(--text); cursor: pointer; font-size: 16px;
  display: flex; align-items: center; justify-content: center;
  transition: all 0.18s;
}
.nav-icon-btn:hover { border-color: var(--accent); color: var(--accent); }

/* ── MAIN AREA ── */
.main-area {
  padding: calc(var(--nav-h) + 24px) 20px 30px;
  max-width: 1280px; margin: 0 auto; min-height: 100vh;
}

/* ── STAT CARDS ── */
.stat-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; margin-bottom: 20px; }
@media (max-width: 1100px) { .stat-row { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 600px)  { .stat-row { grid-template-columns: 1fr; } }
.stat-card {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--r); padding: 20px;
  position: relative; overflow: hidden; transition: transform 0.18s, box-shadow 0.18s;
}
.stat-card:hover { transform: translateY(-2px); box-shadow: 0 8px 30px rgba(0,0,0,0.3); }
.stat-card::after {
  content: ''; position: absolute; bottom: -20px; right: -20px;
  width: 80px; height: 80px; border-radius: 50%;
  opacity: 0.07;
}
.sc1::after { background: var(--accent); }
.sc2::after { background: var(--acc2); }
.sc3::after { background: var(--acc3); }
.sc4::after { background: var(--success); }
.stat-card::before { content:''; position:absolute; top:0; left:0; right:0; height:3px; }
.sc1::before { background: linear-gradient(90deg, var(--accent), #818cf8); }
.sc2::before { background: linear-gradient(90deg, var(--acc2), #22d3ee); }
.sc3::before { background: linear-gradient(90deg, var(--acc3), #fb923c); }
.sc4::before { background: linear-gradient(90deg, var(--success), #4ade80); }
.stat-ico   { font-size: 22px; margin-bottom: 10px; }
.stat-label { font-size: 11px; font-weight: 600; letter-spacing: 1px; text-transform: uppercase; color: var(--muted); margin-bottom: 6px; }
.stat-val   { font-size: 26px; font-weight: 700; font-family: var(--mono); color: var(--text); }
.stat-sub   { font-size: 12px; color: var(--muted); margin-top: 4px; }

/* ── CARDS ── */
.panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--r); padding: 22px; margin-bottom: 18px;
}
.panel-h {
  font-size: 15px; font-weight: 700; color: var(--text);
  margin-bottom: 16px; padding-bottom: 12px;
  border-bottom: 1px solid var(--border);
  display: flex; align-items: center; gap: 8px;
}
.grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
@media (max-width: 800px) { .grid2 { grid-template-columns: 1fr; } }
.grid3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }
@media (max-width: 900px) { .grid3 { grid-template-columns: 1fr 1fr; } }
@media (max-width: 600px) { .grid3 { grid-template-columns: 1fr; } }

/* ── PAGE HEADER ── */
.page-hdr { display:flex; align-items:center; justify-content:space-between; margin-bottom:20px; flex-wrap:wrap; gap:10px; }
.page-hdr h2 { font-size:22px; font-weight:800; color:var(--text); }
.page-hdr .page-sub { color:var(--muted); font-size:14px; }

/* ── BUDGET BAR ── */
.bbar-wrap { margin: 10px 0 4px; }
.bbar-bg { background: var(--border); border-radius: 99px; height: 8px; overflow: hidden; }
.bbar-fill { height: 100%; border-radius: 99px; transition: width 0.6s ease; }

/* ── ALERT CARDS ── */
.alert-card {
  border-radius: 12px; padding: 16px 18px; margin-bottom: 14px;
  display: flex; align-items: flex-start; gap: 14px;
  border: 1px solid; transition: transform 0.18s;
}
.alert-card:hover { transform: translateX(3px); }
.alert-card.critical { background: rgba(239,68,68,0.08); border-color: rgba(239,68,68,0.25); }
.alert-card.warning  { background: rgba(245,158,11,0.08); border-color: rgba(245,158,11,0.25); }
.alert-card.ok       { background: rgba(34,197,94,0.08);  border-color: rgba(34,197,94,0.25); }
.alert-card.info     { background: rgba(99,102,241,0.08); border-color: rgba(99,102,241,0.25); }
.alert-icon { font-size: 22px; flex-shrink: 0; margin-top: 1px; }
.alert-title { font-weight: 700; font-size: 15px; margin-bottom: 4px; }
.alert-card.critical .alert-title { color: #f87171; }
.alert-card.warning  .alert-title { color: #fbbf24; }
.alert-card.ok       .alert-title { color: #4ade80; }
.alert-card.info     .alert-title { color: #a5b4fc; }
.alert-msg { font-size: 13.5px; color: var(--muted); line-height: 1.6; }
.no-alerts {
  text-align: center; padding: 60px 20px;
  color: var(--muted); font-size: 15px;
}
.no-alerts-icon { font-size: 48px; margin-bottom: 12px; display: block; }

/* ── INLINE ALERT BOXES (dashboard) ── */
.inline-alert {
  padding: 12px 16px; border-radius: 10px; margin-bottom: 16px;
  font-size: 14px; font-weight: 500; display: flex; align-items: center; gap: 10px;
}
.ia-warn { background:rgba(245,158,11,0.12); border:1px solid rgba(245,158,11,0.3); color:#fbbf24; }
.ia-crit { background:rgba(239,68,68,0.12);  border:1px solid rgba(239,68,68,0.3);  color:#f87171; }
.ia-info { background:rgba(99,102,241,0.12); border:1px solid rgba(99,102,241,0.3); color:#a5b4fc; }
.ia-ok   { background:rgba(34,197,94,0.12);  border:1px solid rgba(34,197,94,0.3);  color:#4ade80; }

/* ── BUTTONS ── */
.btn-p {
  background: linear-gradient(135deg, var(--accent), #818cf8);
  border: none; color: #fff; border-radius: 10px;
  padding: 11px 22px; font-size: 14px; font-weight: 600;
  cursor: pointer; font-family: var(--font); transition: all 0.2s; width: 100%;
}
.btn-p:hover { opacity: 0.9; transform: translateY(-1px); box-shadow: 0 4px 14px rgba(99,102,241,0.4); }
.btn-s {
  background: var(--bg2); border: 1px solid var(--border);
  color: var(--text); border-radius: 10px;
  padding: 10px 18px; font-size: 13px; font-weight: 500;
  cursor: pointer; font-family: var(--font); transition: all 0.18s;
}
.btn-s:hover { border-color: var(--accent); color: var(--accent); }
.btn-d {
  background: rgba(239,68,68,0.1); border: 1px solid rgba(239,68,68,0.3);
  color: #f87171; border-radius: 10px; padding: 10px 18px;
  font-size: 13px; font-weight: 600; cursor: pointer; font-family: var(--font);
  transition: all 0.18s; width: 100%;
}
.btn-d:hover { background: rgba(239,68,68,0.2); }

/* ── INPUTS ── */
.form-control, .selectize-input, select, input[type=text], input[type=number], input[type=date] {
  background: var(--bg2) !important; border: 1px solid var(--border) !important;
  border-radius: 10px !important; color: var(--text) !important;
  font-family: var(--font) !important; font-size: 14px !important;
  padding: 10px 13px !important; transition: border-color 0.18s !important;
}
.form-control:focus { border-color: var(--accent) !important; outline: none !important;
  box-shadow: 0 0 0 3px rgba(99,102,241,0.15) !important; }
label { color: var(--muted) !important; font-size: 13px !important; font-weight: 500 !important; }

/* ── DT TABLES ── */
.dataTables_wrapper, .dataTables_wrapper * {
  font-family: var(--font) !important;
  color: var(--text) !important;
  background: transparent !important;
}
table.dataTable thead th { border-bottom: 1px solid var(--border) !important; }
table.dataTable tbody tr { border-bottom: 1px solid var(--border) !important; }
table.dataTable tbody tr:hover td { background: rgba(99,102,241,0.06) !important; }
.dataTables_filter input, .dataTables_length select {
  background: var(--bg2) !important; border: 1px solid var(--border) !important;
  color: var(--text) !important; border-radius: 8px !important; padding: 5px 10px !important;
}

/* ── QR SECTION ── */
.qr-wrap {
  text-align: center; padding: 20px;
}
.qr-img { width: 140px; height: 140px; border-radius: 12px;
  border: 2px solid var(--border); padding: 8px; background: #fff; }
.qr-label { color: var(--muted); font-size: 12px; margin-top: 8px; }

/* ── SUGGESTIONS ── */
.sugg-box {
  background: var(--bg2); border: 1px solid var(--border);
  border-radius: var(--r); padding: 20px;
  white-space: pre-wrap; line-height: 2; font-size: 14px; color: var(--text);
}

/* ── SCROLLBAR ── */
::-webkit-scrollbar { width: 5px; height: 5px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: var(--border); border-radius: 99px; }

/* ── FILTER BAR ── */
.filter-bar {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--r); padding: 14px 18px; margin-bottom: 18px;
  display: flex; gap: 12px; align-items: flex-end; flex-wrap: wrap;
}
.filter-bar > * { flex: 1; min-width: 160px; }

/* ── RESPONSIVE ── */
@media (max-width: 600px) {
  .main-area { padding: calc(var(--nav-h) + 14px) 12px 24px; }
  .auth-box  { width: 100%; padding: 28px 20px; }
  .auth-left { display: none; }
  .topnav    { padding: 0 12px; }
  .nav-logo  { font-size: 17px; }
}

/* ── LOGO BADGE ── */
.logo-badge {
  display: inline-flex; align-items: center; gap: 6px;
  background: linear-gradient(135deg, rgba(99,102,241,0.15), rgba(6,182,212,0.1));
  border: 1px solid rgba(99,102,241,0.3);
  border-radius: 99px; padding: 4px 12px; font-size: 12px;
  color: var(--accent); font-weight: 600; margin-bottom: 16px;
}
"

# ── 3. UI ────────────────────────────────────────────────────
ui <- fluidPage(
  tags$head(
    tags$style(HTML(APP_CSS)),
    tags$script(HTML("
      Shiny.addCustomMessageHandler('addClass',    function(d){ document.querySelector(d.el).classList.add(d.cls); });
      Shiny.addCustomMessageHandler('removeClass', function(d){ document.querySelector(d.el).classList.remove(d.cls); });
      Shiny.addCustomMessageHandler('showMsg', function(d){
        var el = document.getElementById(d.id);
        if(el){ el.innerHTML = d.msg; el.className = 'auth-msg ' + d.cls; el.style.display='block'; }
      });
    ")),
    tags$meta(name="viewport", content="width=device-width, initial-scale=1")
  ),
  uiOutput("ui_root")
)

# ── 4. SERVER ────────────────────────────────────────────────
server <- function(input, output, session) {

  rv <- reactiveValues(
    page       = "login",   # login | signup | app
    username   = "",
    expenses   = NULL,
    tab        = "dashboard",
    dark_mode  = TRUE,
    edit_row   = NULL,
    auth_msg   = "",
    auth_cls   = ""
  )

  # ── Dark mode sync ──────────────────────────────────────
  observe({
    if (rv$dark_mode) session$sendCustomMessage("removeClass", list(el="body", cls="light-mode"))
    else              session$sendCustomMessage("addClass",    list(el="body", cls="light-mode"))
  })

  # ── Computed: alert count ────────────────────────────────
  alert_count <- reactive({
    req(rv$expenses)
    budget <- input$budget %||% 0; income <- input$income %||% 0
    alerts <- get_all_alerts(rv$expenses, budget, income)
    sum(sapply(alerts, function(a) a$type %in% c("critical","warning")))
  })

  # ── Filtered data ────────────────────────────────────────
  filtered_data <- reactive({
    req(rv$expenses)
    df <- rv$expenses
    if (nrow(df) == 0) return(df)
    if (!is.null(input$fd1) && !is.null(input$fd2))
      df <- df %>% filter(date >= input$fd1, date <= input$fd2)
    if (!is.null(input$fcat) && !"All" %in% input$fcat && length(input$fcat) > 0)
      df <- df %>% filter(category %in% input$fcat)
    df
  })

  # ====================================================
  # ROOT UI
  # ====================================================
  output$ui_root <- renderUI({
    if (rv$page == "login")  return(ui_login())
    if (rv$page == "signup") return(ui_signup())
    ui_app()
  })

  # ====================================================
  # AUTH: LOGIN PAGE
  # ====================================================
  ui_login <- function() {
    div(class = "auth-root",
      div(class = "auth-wrap",

        # Left branding
        div(class = "auth-left",
          div(class = "auth-logo", "💸"),
          div(class = "auth-brand", "Smart", br(), "Expense", br(), "Tracker"),
          div(class = "auth-tagline", "Track smarter. Save more.\nYour personal finance companion."),
          div(class = "auth-feat",
            div(class="auth-feat-item", div(class="auth-feat-icon","📊"), "Live budget tracking"),
            div(class="auth-feat-item", div(class="auth-feat-icon","🔔"), "Smart spend alerts"),
            div(class="auth-feat-item", div(class="auth-feat-icon","💡"), "AI suggestions"),
            div(class="auth-feat-item", div(class="auth-feat-icon","📤"), "Export & reports")
          )
        ),

        # Login box
        div(class = "auth-box",
          # Tab row
          div(class = "auth-tab-row",
            tags$button("Sign In", class = "auth-tab active",
              onclick = "Shiny.setInputValue('goto_page','login',{priority:'event'})"),
            tags$button("Sign Up", class = "auth-tab",
              onclick = "Shiny.setInputValue('goto_page','signup',{priority:'event'})")
          ),
          div(class = "auth-title", "Welcome back 👋"),
          div(class = "auth-sub",  "Sign in to your account"),

          div(class = "auth-field",
            tags$label(class="auth-label","Username"),
            tags$input(id="login_user", type="text", class="auth-input",
                       placeholder="your username or 'demo'",
                       oninput="Shiny.setInputValue('login_user',this.value)")
          ),
          div(class = "auth-field",
            tags$label(class="auth-label","Password"),
            tags$input(id="login_pass", type="password", class="auth-input",
                       placeholder="your password",
                       oninput="Shiny.setInputValue('login_pass',this.value)",
                       onkeydown="if(event.key==='Enter') Shiny.setInputValue('do_login',Math.random(),{priority:'event'})")
          ),

          tags$button("Sign In →", class="auth-btn",
            onclick="Shiny.setInputValue('do_login',Math.random(),{priority:'event'})"),

          div(id="login_msg", style="display:none;"),

          div(class="demo-hint",
            "🎯 Try demo account: ", tags$strong("username: demo"), " | ", tags$strong("password: demo")
          )
        )
      )
    )
  }

  # ====================================================
  # AUTH: SIGNUP PAGE
  # ====================================================
  ui_signup <- function() {
    div(class = "auth-root",
      div(class = "auth-wrap",

        div(class = "auth-left",
          div(class = "auth-logo", "💸"),
          div(class = "auth-brand", "Create", br(), "Your", br(), "Account"),
          div(class = "auth-tagline", "Join thousands managing their finances smarter with SmartTrack."),
          div(class = "auth-feat",
            div(class="auth-feat-item", div(class="auth-feat-icon","🔒"), "Private & secure data"),
            div(class="auth-feat-item", div(class="auth-feat-icon","📱"), "Works on all devices"),
            div(class="auth-feat-item", div(class="auth-feat-icon","⚡"), "Real-time insights"),
            div(class="auth-feat-item", div(class="auth-feat-icon","🆓"), "100% free to use")
          )
        ),

        div(class = "auth-box",
          div(class = "auth-tab-row",
            tags$button("Sign In", class = "auth-tab",
              onclick = "Shiny.setInputValue('goto_page','login',{priority:'event'})"),
            tags$button("Sign Up", class = "auth-tab active",
              onclick = "Shiny.setInputValue('goto_page','signup',{priority:'event'})")
          ),
          div(class = "auth-title", "Create account ✨"),
          div(class = "auth-sub",  "Start your financial journey"),

          div(class = "auth-field",
            tags$label(class="auth-label","Username"),
            tags$input(id="su_user", type="text", class="auth-input", placeholder="choose a username",
                       oninput="Shiny.setInputValue('su_user',this.value)")
          ),
          div(class = "auth-field",
            tags$label(class="auth-label","Password"),
            tags$input(id="su_pass", type="password", class="auth-input", placeholder="min. 4 characters",
                       oninput="Shiny.setInputValue('su_pass',this.value)")
          ),
          div(class = "auth-field",
            tags$label(class="auth-label","Confirm Password"),
            tags$input(id="su_pass2", type="password", class="auth-input", placeholder="repeat password",
                       oninput="Shiny.setInputValue('su_pass2',this.value)",
                       onkeydown="if(event.key==='Enter') Shiny.setInputValue('do_signup',Math.random(),{priority:'event'})")
          ),

          tags$button("Create Account →", class="auth-btn",
            onclick="Shiny.setInputValue('do_signup',Math.random(),{priority:'event'})"),

          div(id="signup_msg", style="display:none;")
        )
      )
    )
  }

  # ====================================================
  # AUTH: HANDLERS
  # ====================================================
  observeEvent(input$goto_page, { rv$page <- input$goto_page })

  observeEvent(input$do_login, {
    uname <- tolower(trimws(input$login_user %||% ""))
    pass  <- input$login_pass %||% ""
    if (nchar(uname) == 0) {
      session$sendCustomMessage("showMsg", list(id="login_msg", msg="Please enter a username.", cls="err"))
      return()
    }
    if (verify_login(uname, pass)) {
      rv$username  <- uname
      rv$expenses  <- load_expenses(uname)
      rv$page      <- "app"
    } else {
      session$sendCustomMessage("showMsg", list(id="login_msg", msg="Invalid username or password.", cls="err"))
    }
  })

  observeEvent(input$do_signup, {
    uname <- tolower(trimws(input$su_user %||% ""))
    pass  <- input$su_pass %||% ""
    pass2 <- input$su_pass2 %||% ""
    result <- register_user(uname, pass, pass2)
    if (result$success) {
      session$sendCustomMessage("showMsg", list(id="signup_msg", msg=result$msg, cls="ok"))
      Sys.sleep(0.5)
      rv$page <- "login"
    } else {
      session$sendCustomMessage("showMsg", list(id="signup_msg", msg=result$msg, cls="err"))
    }
  })

  observeEvent(input$do_logout, {
    rv$page      <- "login"
    rv$username  <- ""
    rv$expenses  <- NULL
    rv$tab       <- "dashboard"
    rv$edit_row  <- NULL
  })

  # ====================================================
  # MAIN APP SHELL
  # ====================================================
  ui_app <- function() {
    n_alerts <- tryCatch(alert_count(), error = function(e) 0)

    tagList(
      # ── Top Navbar ───────────────────────────────────────
      div(class = "topnav",
        # Logo
        span(class = "nav-logo",
          tags$span(class="nav-logo-icon", "💸"), "SmartTrack"),

        # Scrollable nav tabs
        div(class = "nav-scroll",
          navBtn("dashboard", "📊", "Dashboard",  rv$tab),
          navBtn("add",       "➕", "Add Expense", rv$tab),
          navBtn("expenses",  "📋", "Expenses",    rv$tab),
          navBtn("savings",   "💰", "Savings",     rv$tab),
          navBtn("suggest",   "🤖", "Suggestions", rv$tab),
          navBtn("export",    "📤", "Export",      rv$tab),
          navBtn("settings",  "⚙️", "Settings",    rv$tab),

          # Alerts button with badge
          tags$button(
            tags$span("🔔"),
            if (n_alerts > 0) tags$span(class="nav-badge", n_alerts),
            "Alerts",
            class = paste("nav-btn", if(rv$tab=="alerts") "active"),
            onclick = "Shiny.setInputValue('nav','alerts',{priority:'event'})"
          )
        ),

        # Right controls
        div(class = "nav-right",
          tags$span(class="nav-user", paste0("@", rv$username)),
          tags$button(if(rv$dark_mode) "☀️" else "🌙", class="nav-icon-btn",
            title = "Toggle theme",
            onclick="Shiny.setInputValue('toggle_mode',Math.random(),{priority:'event'})"),
          tags$button("⏻", class="nav-icon-btn",
            title = "Sign out",
            onclick="Shiny.setInputValue('do_logout',Math.random(),{priority:'event'})")
        )
      ),

      # ── Page content ─────────────────────────────────────
      div(class = "main-area",
        uiOutput("page_content")
      )
    )
  }

  # Helper to build nav buttons
  navBtn <- function(tab_id, icon, label, active_tab) {
    tags$button(
      tags$span(icon), label,
      class = paste("nav-btn", if(active_tab == tab_id) "active"),
      onclick = sprintf("Shiny.setInputValue('nav','%s',{priority:'event'})", tab_id)
    )
  }

  observeEvent(input$nav,         { rv$tab <- input$nav })
  observeEvent(input$toggle_mode, { rv$dark_mode <- !rv$dark_mode })

  # ====================================================
  # PAGE ROUTER
  # ====================================================
  output$page_content <- renderUI({
    switch(rv$tab,
      dashboard = pg_dashboard(),
      add       = pg_add_expense(),
      expenses  = pg_expenses(),
      savings   = pg_savings(),
      suggest   = pg_suggestions(),
      export    = pg_export(),
      settings  = pg_settings(),
      alerts    = pg_alerts(),
      pg_dashboard()
    )
  })

  # ====================================================
  # PAGE: DASHBOARD
  # ====================================================
  pg_dashboard <- function() {
    df     <- filtered_data()
    budget <- input$budget %||% 0
    income <- input$income %||% 0
    fmonth <- input$fmonth %||% format(Sys.Date(), "%Y-%m")
    bs     <- budget_status(rv$expenses, budget, fmonth)
    bar_color <- switch(bs$status, ok="#22c55e", warning="#f59e0b", critical="#ef4444")

    alert_ui <- switch(bs$status,
      warning  = div(class="inline-alert ia-warn", "⚠️  You've used 80%+ of your monthly budget! Check the Alerts tab."),
      critical = div(class="inline-alert ia-crit", "🔴  CRITICAL: Monthly budget exceeded! View Alerts for details."),
      NULL
    )

    savings_val <- if (income > 0) income - bs$total else NA

    top_cat <- if (nrow(df) > 0) {
      df %>% group_by(category) %>% summarise(t=sum(amount)) %>% arrange(desc(t)) %>% slice(1)
    } else NULL

    tagList(
      div(class="page-hdr", h2("Dashboard"),
        div(class="page-sub", paste("Welcome back,", rv$username, "👋"))),

      if (!is.null(alert_ui)) alert_ui,

      # Filter bar
      div(class="filter-bar",
        dateRangeInput("fd1_fd2", NULL, start=Sys.Date()-90, end=Sys.Date(), separator=" → "),
        selectInput("fcat","Category", choices=c("All",CATEGORIES), selected="All", multiple=TRUE),
        selectInput("fmonth","Budget Month",
          choices = if(!is.null(rv$expenses) && nrow(rv$expenses)>0)
            sort(unique(format(rv$expenses$date,"%Y-%m")),decreasing=TRUE)
          else format(Sys.Date(),"%Y-%m"),
          selected=format(Sys.Date(),"%Y-%m"))
      ),

      # Stat cards
      div(class="stat-row",
        statCard("sc1","📊","TOTAL SPENT", paste0("₹",comma(bs$total)), paste0(nrow(df)," transactions")),
        div(class="stat-card sc2",
          div(class="stat-ico","💳"),
          div(class="stat-label","BUDGET LEFT"),
          div(class="stat-val", style=paste0("color:",bar_color,";"),
            if(budget>0) paste0("₹",comma(bs$remaining)) else "—"),
          div(class="stat-sub", if(budget>0) paste0(bs$pct,"% used") else "Set in Settings"),
          if(budget>0) div(class="bbar-wrap",
            div(class="bbar-bg", div(class="bbar-fill",
              style=paste0("width:",min(bs$pct,100),"%;background:",bar_color))))
        ),
        div(class="stat-card sc3",
          div(class="stat-ico","💰"),
          div(class="stat-label","SAVINGS"),
          div(class="stat-val",
            style=if(!is.na(savings_val) && savings_val>=0) "color:#22c55e;" else "color:#ef4444;",
            if(!is.na(savings_val)) paste0("₹",comma(savings_val)) else "—"),
          div(class="stat-sub",
            if(!is.na(savings_val)) paste0(round(savings_val/income*100),"% savings rate")
            else "Set income in Settings")
        ),
        statCard("sc4","🏆","TOP CATEGORY",
          if(!is.null(top_cat)) top_cat$category else "—",
          if(!is.null(top_cat)) paste0("₹",comma(top_cat$t)) else "No data")
      ),

      # Charts
      div(class="grid2",
        div(class="panel", div(class="panel-h","🍕 Category Breakdown"),
          plotOutput("dash_pie", height="280px")),
        div(class="panel", div(class="panel-h","📊 Monthly Expenses"),
          plotOutput("dash_bar", height="280px"))
      ),

      # Recent table
      div(class="panel",
        div(class="panel-h","🕐 Recent Transactions"),
        DT::dataTableOutput("recent_tbl")
      )
    )
  }

  # ── dateRangeInput workaround: separate selectors ─────────
  observe({
    req(input$fd1_fd2)
    rv$fd1 <- input$fd1_fd2[1]
    rv$fd2 <- input$fd1_fd2[2]
  })
  filtered_data <- reactive({
    req(rv$expenses)
    df <- rv$expenses
    if (nrow(df) == 0) return(df)
    if (!is.null(input$fd1_fd2) && length(input$fd1_fd2)==2)
      df <- df %>% filter(date >= input$fd1_fd2[1], date <= input$fd1_fd2[2])
    if (!is.null(input$fcat) && !"All" %in% input$fcat && length(input$fcat)>0)
      df <- df %>% filter(category %in% input$fcat)
    df
  })

  statCard <- function(cls, ico, label, val, sub) {
    div(class=paste("stat-card",cls),
      div(class="stat-ico",ico),
      div(class="stat-label",label),
      div(class="stat-val",val),
      div(class="stat-sub",sub))
  }

  # ====================================================
  # PAGE: ADD EXPENSE
  # ====================================================
  pg_add_expense <- function() {
    is_edit  <- !is.null(rv$edit_row)
    row_data <- if(is_edit) rv$expenses[rv$edit_row,] else NULL
    tagList(
      div(class="page-hdr", h2(if(is_edit) "Edit Expense" else "Add Expense"),
        if(is_edit) tags$button("← Cancel", class="btn-s",
          onclick="Shiny.setInputValue('cancel_edit',Math.random(),{priority:'event'})")),
      div(class="panel", style="max-width:560px;",
        div(class="panel-h", if(is_edit) "✏️ Update Expense" else "➕ New Expense"),
        dateInput("exp_date","Date", value=if(is_edit) row_data$date else Sys.Date()),
        numericInput("exp_amount","Amount (₹)", value=if(is_edit) row_data$amount else NULL, min=0, step=1),
        selectInput("exp_category","Category", choices=CATEGORIES, selected=if(is_edit) row_data$category else "Food"),
        textInput("exp_desc","Description", value=if(is_edit) row_data$description else "", placeholder="e.g., Pizza with friends"),
        div(class="inline-alert ia-info", style="margin:10px 0;",
          "💡 Auto-suggest: ", textOutput("cat_sug", inline=TRUE)),
        tags$button(
          if(is_edit) "💾 Update Expense" else "➕ Add Expense",
          class="btn-p",
          onclick="Shiny.setInputValue('save_expense',Math.random(),{priority:'event'})")
      )
    )
  }

  output$cat_sug <- renderText({
    d <- input$exp_desc
    if(is.null(d)||nchar(trimws(d))==0) return("type a description above")
    paste0("→ ", suggest_category(d))
  })

  observeEvent(input$exp_desc, {
    if(!is.null(input$exp_desc) && nchar(trimws(input$exp_desc))>0)
      updateSelectInput(session,"exp_category", selected=suggest_category(input$exp_desc))
  })

  observeEvent(input$save_expense, {
    req(input$exp_date, input$exp_amount, input$exp_category)
    new_row <- data.frame(
      date=as.Date(input$exp_date), amount=as.numeric(input$exp_amount),
      category=input$exp_category,
      description=if(is.null(input$exp_desc)||input$exp_desc=="") "—" else input$exp_desc,
      user=rv$username, stringsAsFactors=FALSE
    )
    if(!is.null(rv$edit_row)) { rv$expenses[rv$edit_row,] <- new_row; rv$edit_row <- NULL }
    else rv$expenses <- bind_rows(rv$expenses, new_row)
    save_expenses(rv$expenses, rv$username)
    rv$tab <- "expenses"
  })

  observeEvent(input$cancel_edit, { rv$edit_row <- NULL; rv$tab <- "expenses" })

  # ====================================================
  # PAGE: EXPENSES
  # ====================================================
  pg_expenses <- function() {
    tagList(
      div(class="page-hdr", h2("All Expenses"), div(class="page-sub", paste(nrow(filtered_data()), "records"))),
      div(class="filter-bar",
        dateRangeInput("fd1_fd2", NULL, start=Sys.Date()-90, end=Sys.Date(), separator=" → "),
        selectInput("fcat","Category",choices=c("All",CATEGORIES),selected="All",multiple=TRUE)
      ),
      div(class="panel",
        div(class="panel-h","📋 Transactions"),
        DT::dataTableOutput("full_tbl")
      ),
      div(class="grid2",
        div(class="panel", div(class="panel-h","By Category"), DT::dataTableOutput("cat_tbl")),
        div(class="panel", div(class="panel-h","By Month"),    DT::dataTableOutput("mon_tbl"))
      )
    )
  }

  # ====================================================
  # PAGE: ALERTS
  # ====================================================
  pg_alerts <- function() {
    budget  <- input$budget %||% 0
    income  <- input$income %||% 0
    alerts  <- get_all_alerts(rv$expenses, budget, income)
    n_crit  <- sum(sapply(alerts, function(a) a$type == "critical"))
    n_warn  <- sum(sapply(alerts, function(a) a$type == "warning"))
    n_ok    <- sum(sapply(alerts, function(a) a$type == "ok"))

    tagList(
      div(class="page-hdr", h2("🔔 Alerts & Notifications"),
        div(class="page-sub", paste(length(alerts), "total alerts"))),

      # Summary row
      div(class="grid3", style="margin-bottom:18px;",
        statCard("sc1","🔴","CRITICAL", n_crit, "Requires immediate attention"),
        statCard("sc3","⚠️","WARNINGS", n_warn, "Approaching limits"),
        statCard("sc4","✅","POSITIVE",  n_ok,   "Good financial signals")
      ),

      if(budget == 0 || income == 0)
        div(class="inline-alert ia-info",
          "ℹ️ Set your monthly budget and income in Settings to unlock all alerts."),

      div(class="panel",
        div(class="panel-h","🔔 All Alerts"),
        if(length(alerts) == 0)
          div(class="no-alerts",
            tags$span(class="no-alerts-icon","✅"),
            div("No alerts! Your finances look great.", style="font-weight:600;color:var(--text);"),
            div(style="margin-top:6px;","Keep tracking to stay on top of your spending.")
          )
        else
          tagList(lapply(alerts, function(a) {
            div(class=paste("alert-card", a$type),
              div(class="alert-icon", a$icon),
              div(
                div(class="alert-title", a$title),
                div(class="alert-msg",   a$message)
              )
            )
          }))
      )
    )
  }

  # ====================================================
  # PAGE: SAVINGS
  # ====================================================
  pg_savings <- function() {
    income <- input$income %||% 0
    df     <- rv$expenses
    monthly_exp <- if(nrow(df)>0 && income>0)
      df %>% mutate(Month=format(date,"%Y-%m")) %>%
        group_by(Month) %>% summarise(Expenses=sum(amount),.groups="drop") %>%
        mutate(Income=income, Savings=income-Expenses,
               `Rate`=paste0(round(pmax(Savings,0)/pmax(income,1)*100),"%"))
    else NULL

    tagList(
      div(class="page-hdr", h2("💰 Savings Tracker")),
      if(income<=0) div(class="inline-alert ia-warn","⚙️ Set your monthly income in Settings first."),
      div(class="grid3",
        statCard("sc4","💵","MONTHLY INCOME",
          if(income>0) paste0("₹",comma(income)) else "Not Set", "Gross monthly income"),
        statCard("sc2","📉","AVG EXPENSES",
          if(nrow(df)>0){
            avg <- df %>% mutate(m=format(date,"%Y-%m")) %>%
              group_by(m) %>% summarise(t=sum(amount)) %>% pull(t) %>% mean()
            paste0("₹",comma(round(avg)))
          } else "—", "Monthly average"),
        statCard("sc1","📈","AVG SAVINGS",
          if(income>0 && nrow(df)>0){
            avg_e <- df %>% mutate(m=format(date,"%Y-%m")) %>%
              group_by(m) %>% summarise(t=sum(amount)) %>% pull(t) %>% mean()
            paste0("₹",comma(round(income-avg_e)))
          } else "—", "Income minus expenses")
      ),
      div(class="panel",
        div(class="panel-h","📈 Savings vs Expenses by Month"),
        plotOutput("savings_plot", height="320px")
      ),
      if(!is.null(monthly_exp))
        div(class="panel",
          div(class="panel-h","📅 Monthly Breakdown"),
          DT::dataTableOutput("savings_tbl")
        )
    )
  }

  # ====================================================
  # PAGE: SUGGESTIONS
  # ====================================================
  pg_suggestions <- function() {
    tagList(
      div(class="page-hdr", h2("🤖 Smart Suggestions")),
      div(class="inline-alert ia-info","AI-powered rule-based analysis of your spending patterns."),
      div(class="panel",
        div(class="panel-h","💡 Spending Insights"),
        div(class="sugg-box", textOutput("sugg_text"))
      )
    )
  }

  # ====================================================
  # PAGE: EXPORT
  # ====================================================
  pg_export <- function() {
    tagList(
      div(class="page-hdr", h2("📤 Export & Reports")),
      div(class="grid2",
        div(class="panel",
          div(class="panel-h","📥 Expenses CSV"),
          tags$p(style="color:var(--muted);font-size:14px;margin-bottom:16px;",
            "Export all expense records as a CSV file."),
          downloadButton("dl_exp","Download Expenses CSV", class="btn-p", style="width:100%;")
        ),
        div(class="panel",
          div(class="panel-h","📄 Summary Report"),
          tags$p(style="color:var(--muted);font-size:14px;margin-bottom:16px;",
            "Monthly and category totals in one file."),
          downloadButton("dl_report","Download Summary CSV", class="btn-p", style="width:100%;")
        )
      ),
      div(class="grid2",
        div(class="panel", div(class="panel-h","By Month"),    DT::dataTableOutput("ex_mon")),
        div(class="panel", div(class="panel-h","By Category"), DT::dataTableOutput("ex_cat"))
      )
    )
  }

  # ====================================================
  # PAGE: SETTINGS + QR CODE
  # ====================================================
  pg_settings <- function() {
    tagList(
      div(class="page-hdr", h2("⚙️ Settings")),
      div(class="grid2",
        div(class="panel",
          div(class="panel-h","💳 Budget & Income"),
          numericInput("budget","Monthly Budget (₹)", value=15000, min=0, step=500),
          tags$br(),
          numericInput("income","Monthly Income (₹)", value=50000, min=0, step=1000),
          tags$br(),
          tags$button("💾 Save Settings", class="btn-p",
            onclick="Shiny.setInputValue('save_settings',Math.random(),{priority:'event'})")
        ),
        div(class="panel",
          div(class="panel-h","🎨 Appearance"),
          tags$p(style="color:var(--muted);font-size:14px;margin-bottom:14px;",
            "Choose your preferred display theme."),
          tags$button(
            if(rv$dark_mode) "☀️ Switch to Light Mode" else "🌙 Switch to Dark Mode",
            class="btn-s", style="width:100%;",
            onclick="Shiny.setInputValue('toggle_mode',Math.random(),{priority:'event'})")
        )
      ),
      div(class="grid2",
        div(class="panel",
          div(class="panel-h","👤 Account"),
          div(class="inline-alert ia-info", paste0("Signed in as: @",rv$username)),
          tags$br(),
          tags$button("⏻ Sign Out", class="btn-d",
            onclick="Shiny.setInputValue('do_logout',Math.random(),{priority:'event'})")
        ),
        div(class="panel",
          div(class="panel-h","📱 QR Code — Quick Access"),
          div(class="qr-wrap",
            tags$img(
              src="https://api.qrserver.com/v1/create-qr-code/?size=140x140&data=SmartExpenseTracker-R-Shiny-App",
              class="qr-img", alt="QR Code"
            ),
            div(class="qr-label","Scan to share this app"),
            tags$br(),
            div(style="margin-top:4px;",
              div(class="logo-badge","💸 SmartTrack v2.0"))
          )
        )
      )
    )
  }

  observeEvent(input$save_settings, {
    showNotification("✅ Settings saved!", type="message", duration=2)
  })

  # ====================================================
  # RENDERS: TABLES
  # ====================================================
  mk_dt <- function(df, page=10) {
    datatable(df, rownames=FALSE,
      options=list(pageLength=page, scrollX=TRUE, dom="ftp"),
      style="default")
  }

  output$recent_tbl <- DT::renderDataTable({
    df <- rv$expenses %>% arrange(desc(date)) %>% head(8) %>%
      select(Date=date, Amount=amount, Category=category, Description=description) %>%
      mutate(Amount=paste0("₹",comma(Amount)))
    mk_dt(df, 8)
  })

  output$full_tbl <- DT::renderDataTable({
    df <- filtered_data() %>% arrange(desc(date)) %>%
      select(Date=date, Amount=amount, Category=category, Description=description) %>%
      mutate(Amount=paste0("₹",comma(Amount)))
    datatable(df, rownames=FALSE, selection="single",
      options=list(pageLength=15,scrollX=TRUE,dom="ftp"))
  })

  observeEvent(input$full_tbl_rows_selected, {
    row <- input$full_tbl_rows_selected
    if(!is.null(row)) {
      fd <- filtered_data() %>% arrange(desc(date))
      sr <- fd[row,]
      idx <- which(rv$expenses$date==sr$date & rv$expenses$amount==sr$amount &
                   rv$expenses$category==sr$category & rv$expenses$description==sr$description)[1]
      rv$edit_row <- idx; rv$tab <- "add"
    }
  })

  output$cat_tbl <- DT::renderDataTable({ mk_dt(category_summary(filtered_data())) })
  output$mon_tbl <- DT::renderDataTable({ mk_dt(monthly_summary(filtered_data())) })
  output$ex_mon  <- DT::renderDataTable({ mk_dt(monthly_summary(rv$expenses)) })
  output$ex_cat  <- DT::renderDataTable({ mk_dt(category_summary(rv$expenses)) })

  output$savings_tbl <- DT::renderDataTable({
    income <- input$income %||% 0
    df     <- rv$expenses
    if(nrow(df)==0||income<=0) return(mk_dt(data.frame()))
    tbl <- df %>% mutate(Month=format(date,"%Y-%m")) %>%
      group_by(Month) %>% summarise(Expenses=sum(amount),.groups="drop") %>%
      mutate(
        Savings      = paste0("₹",comma(income - Expenses)),
        Expenses     = paste0("₹",comma(Expenses)),
        `Rate`       = paste0(round(pmax(income-as.numeric(gsub("[^0-9.]","",
                               gsub("₹","",Savings,fixed=TRUE))),0)/income*100),"%")
      )
    mk_dt(tbl)
  })

  # ====================================================
  # RENDERS: PLOTS
  # ====================================================
  dark <- reactive(rv$dark_mode)

  output$dash_pie    <- renderPlot({ plot_pie(filtered_data(), dark()) }, bg="transparent")
  output$dash_bar    <- renderPlot({ plot_monthly_bar(filtered_data(), dark()) }, bg="transparent")
  output$savings_plot<- renderPlot({ plot_savings_trend(rv$expenses, input$income %||% 0, dark()) }, bg="transparent")

  # ====================================================
  # RENDERS: TEXT
  # ====================================================
  output$sugg_text <- renderText({
    req(rv$expenses)
    generate_suggestions(rv$expenses, input$budget %||% 0, input$income %||% 0)
  })

  # ====================================================
  # DOWNLOADS
  # ====================================================
  output$dl_exp <- downloadHandler(
    filename = function() paste0("expenses_",rv$username,"_",Sys.Date(),".csv"),
    content  = function(file) write.csv(rv$expenses, file, row.names=FALSE)
  )
  output$dl_report <- downloadHandler(
    filename = function() paste0("summary_",rv$username,"_",Sys.Date(),".csv"),
    content  = function(file) {
      con <- file(file, open="w")
      writeLines("=== MONTHLY SUMMARY ===", con)
      write.csv(monthly_summary(rv$expenses), con, row.names=FALSE)
      writeLines("\n=== CATEGORY SUMMARY ===", con)
      write.csv(category_summary(rv$expenses), con, row.names=FALSE)
      close(con)
    }
  )

} # end server

# ── Null-coalescing ──────────────────────────────────────────
`%||%` <- function(a, b) if(!is.null(a) && !is.na(a) && length(a)>0) a else b

# ── RUN ──────────────────────────────────────────────────────
shinyApp(ui = ui, server = server)
