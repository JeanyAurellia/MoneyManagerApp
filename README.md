# Money Manager 💰

<p align="center">
  <img src="./docs/preview/money-manager-banner.svg" alt="Money Manager project banner" width="100%" />
</p>

<p align="center">
  <strong>A simple, modern iOS personal finance app built with SwiftUI and SwiftData.</strong>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#technology-stack">Tech Stack</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#installation-guide">Installation</a> •
  <a href="#usage-guide">Usage</a>
</p>

## Project Description

**Money Manager** is a personal finance management application for iOS designed to help users track income, record expenses, manage wallets, organize categories, plan budgets, monitor debts, and understand their financial condition through clear summaries.

The app focuses on a simple and practical workflow: users can record financial activity, categorize transactions, assign them to wallets, compare spending against budgets, and review monthly financial performance from one place.

This project is suitable as a portfolio project, recruiter-facing iOS sample, or open-source foundation for a personal finance product.

## Features ✨

| Feature | Description |
| --- | --- |
| Dashboard Summary | Displays high-level financial information such as total wallet balance, total income, total expenses, active debt, and budget snapshots. |
| Income Tracking | Records incoming money and links it to income categories and wallets. |
| Expense Tracking | Tracks spending by amount, date, category, wallet, note, and payment source. |
| Category Management | Supports income, expense, and debt-related categories with custom names and SF Symbol-style icons. |
| Wallet Management | Manages multiple wallets or accounts, each with its own balance and icon. |
| Budget Planning | Creates monthly or weekly budgets and compares actual spending against available limits. |
| Budget Rollover | Carries unused or overspent budget amounts into the next budgeting period when enabled. |
| Budget Transfer | Supports budget adjustments between categories for weekly budget periods. |
| Income Source Planning | Allows planned monthly income sources to be included in budget planning before the actual income transaction is received. |
| Debt and Receivable Tracking | Tracks money owed by the user or owed to the user, including remaining amount, status, due date, and payment progress. |
| Monthly Reports | Summarizes monthly income, monthly expense, and daily spending patterns. |
| Local Persistence | Stores app data locally using SwiftData models. |

## Screenshots Section 📱

The screenshots below show the current dark-mode iOS interface captured from the app.

| Dashboard | Wallet |
| --- | --- |
| <img src="./docs/screenshots/dashboard.png" alt="Money Manager dashboard screenshot" width="220" /> | <img src="./docs/screenshots/wallet.png" alt="Money Manager wallet screenshot" width="220" /> |

| Report | More |
| --- | --- |
| <img src="./docs/screenshots/report.png" alt="Money Manager report screenshot" width="220" /> | <img src="./docs/screenshots/more.png" alt="Money Manager more menu screenshot" width="220" /> |

Additional screenshots to add later:

- Transactions screen
- Budget screen
- Debt screen

Screenshot folder:

```text
docs/
└── screenshots/
    ├── dashboard.png
    ├── wallet.png
    ├── report.png
    └── more.png
```

## Technology Stack 🛠️

| Technology | Purpose |
| --- | --- |
| Swift | Main programming language for the iOS application. |
| SwiftUI | Declarative UI framework for building modern, responsive Apple platform interfaces. |
| SwiftData | Local data persistence framework used to model and store app data. |
| Observation | State observation for view models using `@Observable`. |
| Foundation | Date handling, formatting, data structures, and core utilities. |
| Xcode | Development environment for building, testing, and running the app. |

### Why SwiftUI?

SwiftUI was chosen because it provides a declarative and state-driven way to build iOS interfaces. This makes the app easier to reason about, especially for screens that react to changing financial data such as wallet balances, transaction lists, budget progress, and monthly summaries.

SwiftUI also helps reduce boilerplate compared to imperative UI approaches and works naturally with Apple platform features such as navigation, lists, forms, previews, SF Symbols, and adaptive layouts.

### Why SwiftData?

SwiftData was chosen because the app needs local persistence for user-owned financial records such as transactions, wallets, categories, budgets, debts, and income plans. It integrates well with SwiftUI and uses strongly typed Swift models, making the persistence layer easier to maintain and safer to evolve.

For a personal finance app, local-first persistence is useful because users can manage their data without requiring a remote backend by default.

## Architecture 🧱

Money Manager uses a SwiftUI-friendly architecture with a clear separation between models, view models, services, and views.

| Layer | Responsibility |
| --- | --- |
| Models | Define persistent SwiftData entities such as transactions, wallets, categories, budgets, debts, and income plans. |
| ViewModels | Contain presentation logic and calculations used by SwiftUI views. |
| Services | Provide reusable business logic such as budget calculation, date handling, formatting, and seed data. |
| Views | Build the user interface using SwiftUI screens and reusable components. |

The project follows an **MVVM-inspired structure**:

- **Model:** SwiftData entities such as `MoneyTransaction`, `Budget`, `Wallet`, `MoneyCategory`, `DebtRecord`, and `IncomeSourcePlan`.
- **View:** SwiftUI screens such as `DashboardView`, `TransactionListView`, `BudgetListView`, `WalletListView`, and `ReportView`.
- **ViewModel:** Observable classes such as `DashboardViewModel`, `ReportViewModel`, `BudgetViewModels`, and related feature view models.
- **Service:** Stateless helpers such as `BudgetCalculator`, `MoneyCalendar`, and `MoneyFormat`.

## How the Budgeting System Works 📊

The budgeting system is designed to support both monthly and weekly financial planning.

| Budget Mode | Behavior |
| --- | --- |
| Monthly | Uses the configured limit for the full month. |
| Weekly From Monthly | Takes a monthly limit and maps it into weekly allocations based on calendar days. |
| Weekly Fixed | Treats the configured limit as a fixed amount for each week. |

A budget is connected to a spending category. Expense transactions in that category are counted against the budget for the current period. The app calculates a budget snapshot containing:

- Base budget limit
- Rollover amount from previous periods
- Manual budget adjustment or transfer amount
- Effective available limit
- Amount spent
- Remaining amount
- Progress percentage

When rollover is enabled, unused budget can carry forward into the next period. If a previous period was overspent, the negative balance can reduce the next effective limit. Budget adjustments allow money to be transferred between budget categories for a specific period.

## Folder Structure 📁

```text
MoneyManagerApp/
├── MoneyManagerApp/
│   ├── Assets.xcassets
│   ├── MoneyManagerApp.swift
│   ├── Models/
│   │   ├── Budget.swift
│   │   ├── DebtPayment.swift
│   │   ├── DebtRecord.swift
│   │   ├── IncomeSourcePlan.swift
│   │   ├── MoneyCategory.swift
│   │   ├── MoneyEnums.swift
│   │   ├── MoneyTransaction.swift
│   │   └── Wallet.swift
│   ├── Services/
│   │   ├── AppDataSeeder.swift
│   │   ├── BudgetCalculator.swift
│   │   ├── MoneyCalendar.swift
│   │   └── MoneyFormat.swift
│   ├── ViewModels/
│   │   ├── AddTransactionViewModel.swift
│   │   ├── BudgetViewModels.swift
│   │   ├── DashboardViewModel.swift
│   │   ├── DebtViewModels.swift
│   │   ├── IncomeSourceViewModels.swift
│   │   ├── ReportViewModel.swift
│   │   └── WalletViewModels.swift
│   └── Views/
│       ├── Budget/
│       ├── Components/
│       ├── Debt/
│       ├── Report/
│       ├── Settings/
│       ├── Transactions/
│       ├── Wallet/
│       ├── DashboardView.swift
│       └── RootTabView.swift
└── Products/
    └── MoneyManagerApp.app
```

## Installation Guide 🚀

1. Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/MoneyManagerApp.git
```

2. Open the project in Xcode:

```bash
cd MoneyManagerApp
open MoneyManagerApp.xcodeproj
```

> If this project uses an `.xcworkspace` instead of `.xcodeproj`, open the workspace file instead.

3. Select a simulator or connected iPhone.

4. Build and run the app using `Cmd + R`.

## Requirements ✅

| Requirement | Version |
| --- | --- |
| macOS | `TODO: Add minimum macOS version` |
| Xcode | `TODO: Add Xcode version` |
| iOS Deployment Target | `TODO: Add minimum iOS version` |
| Swift | `TODO: Add Swift version` |

Recommended setup:

- Xcode 15 or later for SwiftData support
- iOS 17 or later when using SwiftData-based persistence

## Usage Guide 📖

1. **Create or review wallets**  
   Add wallets such as cash, bank account, e-wallet, or savings account.

2. **Set up categories**  
   Organize transactions using income, expense, and debt categories.

3. **Record income**  
   Add income transactions and assign them to the correct wallet and category.

4. **Record expenses**  
   Add expense transactions with amount, date, category, wallet, payment source, and optional notes.

5. **Create budgets**  
   Define spending limits for selected categories using monthly, weekly fixed, or weekly-from-monthly modes.

6. **Monitor financial summary**  
   Use the dashboard to review total balance, income, expenses, active debts, and budget progress.

7. **Review monthly reports**  
   Check monthly income, monthly expenses, and daily spending trends.

8. **Track debts and receivables**  
   Add debt records, monitor remaining amounts, and update payment status over time.

## Future Improvements 🔮

- Add iCloud sync across devices.
- Add biometric lock for privacy.
- Add recurring transactions for subscriptions and salary.
- Add export to CSV or PDF.
- Add charts for category-based spending analytics.
- Add currency customization and multi-currency support.
- Add widget support for quick financial summaries.
- Add unit tests and UI tests for critical financial flows.
- Add onboarding screens for first-time users.
- Add dark mode screenshot assets to the README.

## Contributing 🤝

Contributions are welcome. If you would like to improve this project, please follow these steps:

1. Fork the repository.
2. Create a new feature branch:

```bash
git checkout -b feature/your-feature-name
```

3. Commit your changes:

```bash
git commit -m "Add your feature"
```

4. Push the branch:

```bash
git push origin feature/your-feature-name
```

5. Open a pull request.

Before submitting a pull request, make sure the project builds successfully in Xcode and that your changes are scoped, readable, and documented where necessary.

## License 📄

`TODO: Add license information`

Suggested license for open-source portfolio projects: **MIT License**.

If you choose MIT, create a `LICENSE` file and update this section:

```text
This project is licensed under the MIT License. See the LICENSE file for details.
```

## Author Information 👤

**Author:** `TODO: Add your name`  
**GitHub:** `TODO: Add your GitHub profile URL`  
**LinkedIn:** `TODO: Add your LinkedIn profile URL`  
**Portfolio:** `TODO: Add your portfolio website`  
**Email:** `TODO: Add contact email`

---

<p align="center">
  Built with SwiftUI, SwiftData, and a focus on practical personal finance management.
</p>
