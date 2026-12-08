# 021 Trading App – Flutter Assignment

A Flutter-based mock trading application that simulates a stock market experience with live price updates, watchlists, Buy/Sell orders, portfolio tracking and order history.

## Features

### 1. Watchlist
- Displays the supported stocks.
- Create, rename and delete watchlists.
- Add and remove stocks.
- Reorder stocks within a watchlist.
- Persists watchlists locally using Hive.
- Displays live stock prices.

### 2. Live Market Feed
- Supports 10 predefined stocks.
- Simulates continuous stock price changes.
- Updates each stock approximately 5 times per second.
- Uses independent streams for individual stock symbols.
- Displays price movement with green/red flash animations.

### 3. Buy/Sell Orders
- Buy stocks using the available wallet balance.
- Sell stocks from existing holdings.
- Validates quantity and available funds.
- Executes orders using the latest available mock market price.
- Calculates average purchase price when buying the same stock multiple times.
- Maintains order records.

### 4. Holdings / Portfolio
- Displays owned stocks and quantities.
- Shows average purchase price.
- Calculates invested value and current market value.
- Displays individual and overall profit/loss.
- Supports sorting by P&L, stock symbol and current value.
- Updates portfolio values with live market prices.

### 5. Order History
- Displays completed Buy and Sell orders.
- Shows execution price, quantity, transaction amount and timestamp.
- Persists order history locally.

## Supported Stocks

| Symbol | Company |
|---|---|
| RELIANCE | Reliance Industries |
| TCS | Tata Consultancy Services |
| INFY | Infosys |
| HDFCBANK | HDFC Bank |
| ICICIBANK | ICICI Bank |
| SBIN | State Bank of India |
| ITC | ITC Limited |
| LT | Larsen & Toubro |
| BHARTIARTL | Bharti Airtel |
| AXISBANK | Axis Bank |

## Technology Stack

- Flutter
- Dart
- Riverpod – state management
- Hive CE – local persistence
- GoRouter – navigation dependency, if used by the application
- Intl – currency and date formatting
- UUID – unique order and watchlist identifiers

## Project Architecture

```text
lib/
├── app/
│   └── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── data/
│   ├── models/
│   └── services/
└── features/
    ├── home/
    ├── market/
    ├── watchlist/
    │   ├── controllers/
    │   ├── screens/
    │   └── widgets/
    ├── trading/
    │   ├── controllers/
    │   └── screens/
    └── holdings/
        ├── screens/
        └── widgets/

test/
├── data/
└── features/
    └── trading/
```

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK compatible with the Flutter SDK
- Android Studio or VS Code
- Android emulator, iOS simulator or physical device

### Installation

Clone the repository:

```bash
git clone YOUR_PUBLIC_GITHUB_REPOSITORY_URL
```

Navigate to the project:

```bash
cd YOUR_PROJECT_FOLDER
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Testing

Run all automated tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

Run the market feed test:

```bash
flutter test test/data/mock_market_feed_test.dart
```

Run the trading controller tests:

```bash
flutter test test/features/trading/trading_controller_test.dart
```

## Trading Simulation Assumptions

- This application uses a mock market feed, not a real stock exchange API.
- Stock prices are represented internally as integer paise to avoid floating-point errors in monetary calculations.
- The initial wallet balance is ₹10,00,000.
- Orders execute immediately at the latest available mock market price.
- Only whole-share quantities are supported.
- Brokerage, taxes, exchange charges and slippage are not included.
- Portfolio profit/loss is calculated using average purchase cost versus current mock market price.
- Watchlists, wallet balance, holdings and order history are stored locally.

## Performance Considerations

- Individual stocks use symbol-specific price streams.
- Price updates are emitted independently to subscribed stock widgets.
- The mock feed updates all 10 stocks every 200 milliseconds.
- Stable widget keys are used for holding and watchlist rows.
- Holdings sorting subscribes to live prices only when the selected sort order requires them.

## Screenshots

Add application screenshots here before submission.

Suggested screenshots:

1. Market screen
2. Watchlist screen
3. Buy/Sell ticket
4. Order confirmation
5. Holdings screen
6. Order history screen

## Walkthrough Video

Add your public walkthrough video link here:

`YOUR_WALKTHROUGH_VIDEO_URL`

## Repository

Public GitHub repository:

`YOUR_PUBLIC_GITHUB_REPOSITORY_URL`

---

**Note:** This is a demonstration trading application intended for assignment evaluation. It does not place real stock market orders or provide live exchange prices.
