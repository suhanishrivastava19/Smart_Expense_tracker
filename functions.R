# ============================================================
# functions.R — Smart Expense Tracker & Budget Analyzer
# Updated: Signup/Login support, Alerts, QR code helpers
# ============================================================

library(dplyr)
library(ggplot2)
library(lubridate)
library(scales)

# ─────────────────────────────────────────────
# CONSTANTS
# ─────────────────────────────────────────────

CATEGORIES <- c("Food", "Travel", "Bills", "Shopping", "Others")

KEYWORD_MAP <- list(
  Food     = c("pizza","food","restaurant","cafe","zomato","swiggy","groceri","grocery",
               "lunch","dinner","breakfast","snack","coffee","tea","meal","burger",
               "biryani","dine","eatery","bakery","canteen","hotel","tiffin"),
  Travel   = c("uber","ola","taxi","cab","petrol","fuel","train","bus","flight","metro",
               "auto","rickshaw","bike","toll","travel","trip","ticket","fare","lyft"),
  Bills    = c("electric","electricity","water","gas","internet","wifi","mobile","phone",
               "bill","subscription","ott","netflix","amazon","hotstar","rent","emi",
               "insurance","dth","broadband","recharge"),
  Shopping = c("shop","shopping","amazon","flipkart","myntra","cloth","shoes","fashion",
               "apparel","electronics","gadget","book","stationary","cosmetic","jewel",
               "furniture","decor","online","purchase","order"),
  Others   = c("gym","medical","doctor","hospital","medicine","sport","game","movie",
               "theatre","concert","event","donation","gift","misc","other","fee","course")
)

# ─────────────────────────────────────────────
# FILE HELPERS
# ─────────────────────────────────────────────

get_user_file <- function(username, data_dir = "data") {
  if (!dir.exists(data_dir)) dir.create(data_dir, recursive = TRUE)
  file.path(data_dir, paste0("expenses_", tolower(trimws(username)), ".csv"))
}

get_users_db <- function(data_dir = "data") {
  if (!dir.exists(data_dir)) dir.create(data_dir, recursive = TRUE)
  file.path(data_dir, "users_db.csv")
}

load_users <- function(data_dir = "data") {
  path <- get_users_db(data_dir)
  if (file.exists(path)) {
    read.csv(path, stringsAsFactors = FALSE)
  } else {
    data.frame(username = character(), password = character(), stringsAsFactors = FALSE)
  }
}

save_users <- function(users_df, data_dir = "data") {
  path <- get_users_db(data_dir)
  write.csv(users_df, path, row.names = FALSE)
}

register_user <- function(username, password, confirm_password, data_dir = "data") {
  uname <- tolower(trimws(username))
  if (nchar(uname) < 3)         return(list(success = FALSE, msg = "Username must be at least 3 characters."))
  if (password != confirm_password) return(list(success = FALSE, msg = "Passwords do not match."))
  if (nchar(password) < 4)      return(list(success = FALSE, msg = "Password must be at least 4 characters."))
  if (uname == "demo")          return(list(success = FALSE, msg = "'demo' is a reserved username."))
  users <- load_users(data_dir)
  if (uname %in% tolower(users$username)) return(list(success = FALSE, msg = "Username already taken."))
  new_row <- data.frame(username = uname, password = password, stringsAsFactors = FALSE)
  save_users(bind_rows(users, new_row), data_dir)
  list(success = TRUE, msg = "Account created! You can now log in.")
}

verify_login <- function(username, password, data_dir = "data") {
  uname <- tolower(trimws(username))
  # Special demo user — no password required or use "demo"
  if (uname == "demo") return(password == "demo" || password == "")
  users <- load_users(data_dir)
  row   <- users[tolower(users$username) == uname, ]
  if (nrow(row) == 0) return(FALSE)
  row$password[1] == password
}

load_expenses <- function(username, data_dir = "data") {
  path      <- get_user_file(username, data_dir)
  demo_path <- file.path(data_dir, "expenses_demo.csv")
  if (tolower(trimws(username)) == "demo" && !file.exists(path) && file.exists(demo_path)) {
    file.copy(demo_path, path)
  }
  if (file.exists(path)) {
    df          <- read.csv(path, stringsAsFactors = FALSE)
    df$date     <- as.Date(df$date)
    df$amount   <- as.numeric(df$amount)
    return(df)
  }
  data.frame(date = as.Date(character()), amount = numeric(),
             category = character(), description = character(),
             user = character(), stringsAsFactors = FALSE)
}

save_expenses <- function(df, username, data_dir = "data") {
  write.csv(df, get_user_file(username, data_dir), row.names = FALSE)
}

# ─────────────────────────────────────────────
# AUTO-CATEGORY SUGGESTION
# ─────────────────────────────────────────────

suggest_category <- function(description) {
  desc_lower <- tolower(description)
  for (cat in names(KEYWORD_MAP)) {
    for (kw in KEYWORD_MAP[[cat]]) {
      if (grepl(kw, desc_lower, fixed = TRUE)) return(cat)
    }
  }
  "Others"
}

# ─────────────────────────────────────────────
# BUDGET STATUS
# ─────────────────────────────────────────────

budget_status <- function(df, budget, selected_month = NULL) {
  if (is.null(selected_month) || selected_month == "")
    selected_month <- format(Sys.Date(), "%Y-%m")
  monthly_df <- df %>% filter(format(date, "%Y-%m") == selected_month)
  total     <- sum(monthly_df$amount, na.rm = TRUE)
  remaining <- budget - total
  pct       <- if (budget > 0) round(total / budget * 100, 1) else 0
  status    <- dplyr::case_when(pct >= 100 ~ "critical", pct >= 80 ~ "warning", TRUE ~ "ok")
  list(total = total, remaining = remaining, pct = pct, status = status)
}

# ─────────────────────────────────────────────
# ALERTS GENERATOR
# ─────────────────────────────────────────────

get_all_alerts <- function(df, budget, income) {
  alerts <- list()
  if (nrow(df) == 0) return(alerts)

  # --- Budget alerts per month ---
  if (budget > 0) {
    months <- sort(unique(format(df$date, "%Y-%m")), decreasing = TRUE)
    for (m in months) {
      bs <- budget_status(df, budget, m)
      month_label <- format(as.Date(paste0(m, "-01")), "%B %Y")
      if (bs$status == "critical") {
        alerts[[length(alerts)+1]] <- list(
          type    = "critical",
          icon    = "🔴",
          title   = paste("Budget Exceeded —", month_label),
          message = paste0("You spent ₹", comma(bs$total), " against a budget of ₹",
                           comma(budget), ". Overspent by ₹", comma(abs(bs$remaining)),
                           " (", bs$pct, "% of budget used).")
        )
      } else if (bs$status == "warning") {
        alerts[[length(alerts)+1]] <- list(
          type    = "warning",
          icon    = "⚠️",
          title   = paste("Budget Warning —", month_label),
          message = paste0("You've used ", bs$pct, "% of your budget. ₹",
                           comma(bs$remaining), " remaining for this month.")
        )
      }
    }
  }

  # --- Savings alerts per month ---
  if (income > 0) {
    monthly_exp <- df %>%
      mutate(YearMonth = format(date, "%Y-%m")) %>%
      group_by(YearMonth) %>%
      summarise(total = sum(amount), .groups = "drop") %>%
      arrange(desc(YearMonth))

    for (i in seq_len(nrow(monthly_exp))) {
      m           <- monthly_exp$YearMonth[i]
      exp         <- monthly_exp$total[i]
      savings     <- income - exp
      rate        <- round(savings / income * 100)
      month_label <- format(as.Date(paste0(m, "-01")), "%B %Y")

      if (savings < 0) {
        alerts[[length(alerts)+1]] <- list(
          type    = "critical",
          icon    = "💸",
          title   = paste("Negative Savings —", month_label),
          message = paste0("Expenses (₹", comma(exp), ") exceeded income (₹", comma(income),
                           "). Overspent by ₹", comma(abs(savings)), " this month!")
        )
      } else if (rate < 20) {
        alerts[[length(alerts)+1]] <- list(
          type    = "warning",
          icon    = "💰",
          title   = paste("Low Savings Rate —", month_label),
          message = paste0("Savings rate is only ", rate, "% (₹", comma(savings),
                           " saved). Aim for at least 20% for financial health.")
        )
      } else {
        alerts[[length(alerts)+1]] <- list(
          type    = "ok",
          icon    = "✅",
          title   = paste("Good Savings —", month_label),
          message = paste0("You saved ₹", comma(savings), " (", rate, "% rate). Great job!")
        )
      }
    }
  }

  # --- High single-category (last 30 days) ---
  recent <- df %>% filter(date >= Sys.Date() - 30)
  if (nrow(recent) > 0) {
    cat_totals <- recent %>%
      group_by(category) %>%
      summarise(t = sum(amount), .groups = "drop") %>%
      arrange(desc(t))
    total_30 <- sum(cat_totals$t)
    if (total_30 > 0 && nrow(cat_totals) > 0) {
      top <- cat_totals[1, ]
      pct <- round(top$t / total_30 * 100)
      if (pct > 50) {
        alerts[[length(alerts)+1]] <- list(
          type    = "info",
          icon    = "📊",
          title   = "Category Imbalance — Last 30 Days",
          message = paste0(top$category, " accounts for ", pct, "% of your recent spending (₹",
                           comma(top$t), "). Consider balancing across categories.")
        )
      }
    }
  }

  alerts
}

# ─────────────────────────────────────────────
# SMART SUGGESTIONS
# ─────────────────────────────────────────────

generate_suggestions <- function(df, budget, income) {
  suggestions <- character(0)
  if (nrow(df) == 0) return("Add some expenses to get personalised suggestions!")

  recent <- df %>% filter(date >= Sys.Date() - 30)
  if (nrow(recent) == 0) recent <- df
  cat_totals  <- recent %>% group_by(category) %>%
    summarise(total = sum(amount), .groups = "drop") %>% arrange(desc(total))
  total_spent <- sum(cat_totals$total)

  if (nrow(cat_totals) >= 1) {
    top <- cat_totals[1, ]; pct <- round(top$total / total_spent * 100)
    if (pct > 40) suggestions <- c(suggestions,
      sprintf("⚠️  %s accounts for %d%% of your spending — consider cutting back.", top$category, pct))
  }
  food_total <- cat_totals %>% filter(category == "Food") %>% pull(total)
  if (length(food_total) && food_total > 3000)
    suggestions <- c(suggestions, "🍕  You spent heavily on Food. Cooking at home could save ₹500–₹1000/month.")
  travel_total <- cat_totals %>% filter(category == "Travel") %>% pull(total)
  if (length(travel_total) && travel_total > 2000)
    suggestions <- c(suggestions, "🚗  Travel expenses are high. Try carpooling or public transport.")
  shop_total <- cat_totals %>% filter(category == "Shopping") %>% pull(total)
  if (length(shop_total) && shop_total > 3000)
    suggestions <- c(suggestions, "🛍️  Shopping spend is elevated. A 48-hour rule before purchases can help.")
  if (budget > 0) {
    bs <- budget_status(df, budget)
    if (bs$pct >= 80) suggestions <- c(suggestions,
      sprintf("🔴  You've used %.1f%% of your budget. Tighten discretionary spends.", bs$pct))
  }
  if (income > 0) {
    monthly_exp <- recent %>%
      group_by(month = format(date, "%Y-%m")) %>%
      summarise(total = sum(amount), .groups = "drop")
    avg_monthly  <- mean(monthly_exp$total)
    savings_rate <- round((income - avg_monthly) / income * 100)
    if (savings_rate < 20)
      suggestions <- c(suggestions,
        sprintf("💰  Your estimated savings rate is ~%d%%. Aim for at least 20%%.", savings_rate))
    else
      suggestions <- c(suggestions,
        sprintf("✅  Great job! Your estimated savings rate is ~%d%%.", savings_rate))
  }
  if (length(suggestions) == 0) suggestions <- "✅  Your spending looks balanced. Keep it up!"
  paste(suggestions, collapse = "\n\n")
}

# ─────────────────────────────────────────────
# SUMMARY HELPERS
# ─────────────────────────────────────────────

monthly_summary <- function(df) {
  if (nrow(df) == 0)
    return(data.frame(Month = character(), `Total Spent (Rs)` = numeric(),
                      Transactions = integer(), stringsAsFactors = FALSE))
  df %>%
    mutate(Month = format(date, "%b %Y")) %>%
    group_by(Month) %>%
    summarise(`Total Spent (Rs)` = sum(amount), Transactions = n(), .groups = "drop") %>%
    arrange(desc(Month))
}

category_summary <- function(df) {
  if (nrow(df) == 0)
    return(data.frame(Category = character(), `Total (Rs)` = numeric(),
                      `Pct Share` = character(), stringsAsFactors = FALSE))
  total <- sum(df$amount)
  df %>%
    group_by(Category = category) %>%
    summarise(`Total (Rs)` = sum(amount), .groups = "drop") %>%
    mutate(`Pct Share` = paste0(round(`Total (Rs)` / total * 100, 1), "%")) %>%
    arrange(desc(`Total (Rs)`))
}

# ─────────────────────────────────────────────
# VISUALIZATIONS
# ─────────────────────────────────────────────

theme_expense <- function(dark = TRUE) {
  if (dark) {
    theme_minimal(base_size = 13) +
      theme(
        plot.background   = element_rect(fill = "#0d1117", color = NA),
        panel.background  = element_rect(fill = "#0d1117", color = NA),
        panel.grid.major  = element_line(color = "#1e2535"),
        panel.grid.minor  = element_blank(),
        text              = element_text(color = "#e2e8f0"),
        axis.text         = element_text(color = "#94a3b8"),
        axis.title        = element_text(color = "#cbd5e1"),
        plot.title        = element_text(color = "#f1f5f9", face = "bold", size = 15),
        plot.subtitle     = element_text(color = "#94a3b8", size = 11),
        legend.background = element_rect(fill = "#0d1117", color = NA),
        legend.text       = element_text(color = "#cbd5e1"),
        legend.title      = element_text(color = "#e2e8f0"),
        strip.text        = element_text(color = "#e2e8f0")
      )
  } else {
    theme_minimal(base_size = 13) +
      theme(
        plot.background  = element_rect(fill = "#f8fafc", color = NA),
        panel.background = element_rect(fill = "#f8fafc", color = NA),
        panel.grid.major = element_line(color = "#e2e8f0"),
        panel.grid.minor = element_blank(),
        plot.title       = element_text(face = "bold", size = 15, color = "#1e293b"),
        plot.subtitle    = element_text(color = "#64748b", size = 11)
      )
  }
}

CATEGORY_COLORS <- c(
  Food = "#f97316", Travel = "#3b82f6", Bills = "#a855f7",
  Shopping = "#ec4899", Others = "#14b8a6"
)

plot_pie <- function(df, dark = TRUE) {
  if (nrow(df) == 0) return(ggplot() + labs(title = "No data") + theme_expense(dark))
  cat_df <- df %>%
    group_by(Category = category) %>%
    summarise(Total = sum(amount), .groups = "drop") %>%
    mutate(Pct = round(Total / sum(Total) * 100, 1))
  ggplot(cat_df, aes(x = "", y = Total, fill = Category)) +
    geom_col(width = 1, color = if (dark) "#0d1117" else "#ffffff", linewidth = 0.8) +
    coord_polar(theta = "y", start = 0) +
    scale_fill_manual(values = CATEGORY_COLORS) +
    geom_text(aes(label = paste0(Pct, "%")), position = position_stack(vjust = 0.5),
              color = "white", fontface = "bold", size = 4) +
    labs(title = "Spending by Category", fill = "Category") +
    theme_expense(dark) +
    theme(axis.text = element_blank(), axis.title = element_blank(), panel.grid = element_blank())
}

plot_monthly_bar <- function(df, dark = TRUE) {
  if (nrow(df) == 0) return(ggplot() + labs(title = "No data") + theme_expense(dark))
  monthly <- df %>%
    mutate(Month = format(date, "%b %Y"),
           MonthDate = as.Date(paste0(format(date, "%Y-%m"), "-01"))) %>%
    group_by(Month, MonthDate) %>%
    summarise(Total = sum(amount), .groups = "drop") %>%
    arrange(MonthDate)
  ggplot(monthly, aes(x = reorder(Month, MonthDate), y = Total)) +
    geom_col(fill = "#3b82f6", alpha = 0.85, width = 0.65) +
    geom_text(aes(label = paste0("Rs", comma(Total))), vjust = -0.5,
              color = if (dark) "#94a3b8" else "#475569", size = 3.5) +
    scale_y_continuous(labels = comma) +
    labs(title = "Monthly Expenses", x = "Month", y = "Total Spent (Rs)") +
    theme_expense(dark)
}

plot_trend <- function(df, dark = TRUE) {
  if (nrow(df) == 0) return(ggplot() + labs(title = "No data") + theme_expense(dark))
  daily <- df %>% group_by(date) %>% summarise(Total = sum(amount), .groups = "drop") %>% arrange(date)
  ggplot(daily, aes(x = date, y = Total)) +
    geom_line(color = "#22d3ee", linewidth = 1.2) +
    geom_point(color = "#22d3ee", size = 2.5, alpha = 0.8) +
    geom_smooth(method = "loess", se = TRUE, color = "#f97316", fill = "#f97316",
                alpha = 0.12, linewidth = 0.8) +
    scale_y_continuous(labels = comma) +
    scale_x_date(date_labels = "%d %b", date_breaks = "1 week") +
    labs(title = "Daily Expense Trend", subtitle = "Orange band = smoothed trend",
         x = "Date", y = "Amount (Rs)") +
    theme_expense(dark) +
    theme(axis.text.x = element_text(angle = 40, hjust = 1))
}

plot_savings_trend <- function(df, income, dark = TRUE) {
  if (nrow(df) == 0 || income <= 0)
    return(ggplot() + labs(title = "Set income to see savings") + theme_expense(dark))
  monthly <- df %>%
    mutate(YearMonth = format(date, "%Y-%m"),
           MonthDate = as.Date(paste0(format(date, "%Y-%m"), "-01"))) %>%
    group_by(YearMonth, MonthDate) %>%
    summarise(Expenses = sum(amount), .groups = "drop") %>%
    mutate(Savings = income - Expenses, Month = format(MonthDate, "%b %Y")) %>%
    arrange(MonthDate)
  ggplot(monthly, aes(x = reorder(Month, MonthDate))) +
    geom_col(aes(y = Expenses, fill = "Expenses"), alpha = 0.8, width = 0.4,
             position = position_nudge(x = -0.22)) +
    geom_col(aes(y = Savings,  fill = "Savings"),  alpha = 0.8, width = 0.4,
             position = position_nudge(x =  0.22)) +
    geom_hline(yintercept = 0, color = "#ef4444", linewidth = 0.6, linetype = "dashed") +
    scale_fill_manual(values = c(Expenses = "#ef4444", Savings = "#22c55e")) +
    scale_y_continuous(labels = comma) +
    labs(title = "Income vs Expenses vs Savings", x = "Month", y = "Amount (Rs)", fill = "") +
    theme_expense(dark)
}
