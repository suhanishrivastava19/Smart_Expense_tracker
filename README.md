# 💸 Smart Expense Tracker v2.0
### A production-level R Shiny application — Updated Edition

---

## 📁 Project Structure

```
SmartExpenseTracker/
├── app.R            ← Main Shiny app (UI + Server)
├── functions.R      ← All helper functions
├── data/
│   ├── expenses_demo.csv   ← Sample dataset (demo user)
│   └── users_db.csv        ← Auto-created user registry
└── README.md
```

---

## ⚙️ Install Packages (run once)

```r
install.packages(c(
  "shiny", "shinyWidgets", "DT",
  "ggplot2", "dplyr", "lubridate", "scales"
))
```

---

## 🚀 How to Run

```r
# Option 1 — RStudio: open app.R → click "Run App"

# Option 2 — Console
setwd("path/to/SmartExpenseTracker")
shiny::runApp(".")

# Option 3 — Direct
shiny::runApp("path/to/SmartExpenseTracker")
```

---

## 🔑 Login

| Username | Password | Description |
|----------|----------|-------------|
| `demo`   | `demo`   | 30 pre-built sample expenses |
| any name | your password | Sign up for a fresh account |

---

## ✨ What's New in v2.0

| Feature | Details |
|---------|---------|
| **Sign Up / Sign In** | Full account registration with username + password. Passwords stored locally. |
| **Sign Out Button** | Top-right ⏻ button on the navbar |
| **🔔 Alerts Page** | Dedicated page showing budget overflow, low savings, negative savings, and category imbalance alerts with badge count |
| **Horizontal Navbar** | Scrollable top navigation — page names slide in from left to right, mobile-friendly |
| **App Logo** | 💸 SmartTrack branding in navbar and auth screens |
| **QR Code** | Shareable QR code in Settings page |
| **Visualizations Removed** | Simplified to Dashboard charts + Savings chart |
| **Mobile Responsive** | Adapts to phones, tablets, and desktops |
| **Better UI** | Glassmorphism navbar, gradient cards, animated alerts |

---

## 📊 Pages

| Page | Description |
|------|-------------|
| **Dashboard** | KPI cards, budget bar, recent table, 2 charts |
| **Add Expense** | Smart form with auto-category suggestions |
| **Expenses** | Full filterable table + summaries |
| **Savings** | Income vs expenses vs savings chart |
| **Smart Suggestions** | Rule-based AI tips |
| **Export** | CSV download for expenses and reports |
| **Settings** | Budget, income, theme, QR code, sign out |
| **🔔 Alerts** | All budget overflow + savings alerts |

---

## 🔔 Alert Types

| Alert | Trigger |
|-------|---------|
| 🔴 Budget Exceeded | Monthly spending ≥ 100% of budget |
| ⚠️ Budget Warning   | Monthly spending ≥ 80% of budget |
| 💸 Negative Savings | Expenses > Income |
| 💰 Low Savings Rate | Savings rate < 20% |
| ✅ Good Savings     | Savings rate ≥ 20% |
| 📊 Category Imbalance | One category > 50% of 30-day spend |

---

## 💡 Notes

- Data stored locally in `data/` folder as CSV files
- Demo account uses `expenses_demo.csv` seed data
- QR code in Settings links to a shareable URL
- Navbar scrolls horizontally on mobile — swipe to see all tabs
- Dark/Light mode toggle in top-right of navbar
