# Shopping List App

A fast, minimal, and intuitive shopping list app built with Flutter.

## Features

- **Zero friction**: Opens directly to today's list
- **Fast item entry**: Minimal form with smart defaults
- **Persistent storage**: All data saved locally
- **Cart tracking**: Check items as you shop
- **Price tracking**: Optional price per item with totals
- **Swipe to delete**: Quick item removal
- **List management**: Rename lists, switch between lists

## Project Structure

```
lib/
├── main.dart              # App entry point
├── app.dart               # MaterialApp configuration
├── models/
│   ├── shopping_list.dart # List model with totals
│   └── shopping_item.dart # Item model
├── screens/
│   ├── list_screen.dart   # Main list view
│   └── add_item_screen.dart # Item entry form
├── widgets/
│   ├── item_tile.dart     # List item display
│   └── total_bar.dart     # Cart/list totals
├── services/
│   ├── list_service.dart  # Business logic & state
│   └── storage_service.dart # Local persistence
└── utils/
    ├── date_utils.dart    # Date formatting
    └── constants.dart     # App constants
```

## Getting Started

```bash
flutter pub get
flutter run
```
