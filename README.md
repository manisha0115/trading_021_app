# Trading App (Flutter)

Simulated trading app: Market overview, Watchlists, Buy/Sell ticket, Holdings.
No backend - a mock market-data feed powers everything.

## Run

```bash
flutter pub get
flutter run
```

Tests: `flutter test`

## Architecture

```
lib/
  core/utils/        money formatting (integer paise only)
  data/              mock feed, local storage (SharedPreferences), repositories
  domain/            entities + repository contracts
  features/          market, watchlist, orders (ticket), portfolio (holdings), auth (PIN)
    shared/widgets/  LiveQuoteBuilder + PriceFlash (per-row live price binding)
  di/                get_it wiring
```

- **Single feed**: `MockPriceFeed` is the only source of prices. Rows bind to a
  per-symbol `ValueListenable`, so only the affected row rebuilds on a tick, and
  reorder/remove/scroll cannot attach a tick to the wrong row.
- **Money**: all amounts are integer paise; no floating point in calculations.
- **Orders**: executed one at a time (serialised) at the LTP read at submit.
- **Tick rate**: speed icon on the Market screen (1 / 5 / 10 / 20 ticks per
  second per stock) or `MockPriceFeed.defaultTicksPerSecondPerStock`.
- **PIN screen**: first launch asks you to set a 4-digit PIN. Set
  `kEnablePinLock = false` in `lib/app/app.dart` to skip it.
