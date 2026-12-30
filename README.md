# Pawmate

Responsible pet matching. The specs in `docs/` use the earlier working name PawGen.

## Run

```sh
cd mobile
flutter run
flutter test
dart run build_runner build   # after changing Freezed classes
```

Config: `--dart-define=APP_ENV=development|staging|production --dart-define=API_BASE_URL=https://host/api/v1`.

In debug builds, the phone icon on the welcome screen opens the main tab preview.

See `docs/decisions.md` for assumptions and open items.
