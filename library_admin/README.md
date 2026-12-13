# Kitabi Admin (Flutter Web)
```
flutter pub get
flutter run -d chrome
flutter build web
```
Requires the same Flutter SDK as the mobile app (Dart ^3.13).

- `lib/core`, `lib/models`, `lib/data`, `assets`: copied from branch `feature/auth-books`.
- `lib/services/store.dart`: the only data layer. Connect Laravel here.
- Data is in memory: a page reload resets it.
- Added to the copied models: order approval, one-time stock deduction flag, editable book/category fields.
- Added a copy of the cover under `grokking_algorithms.jpg`, the name mock_data expects.
- Users and orders are sample data (the mobile project has none).
- Reports count by order date.
