# Pawmate

Responsible pet matching. The specs in `docs/` use the earlier working name PawGen.

## API
Requires PHP 8.3+ with GD, Composer, and PostgreSQL 15+ with PostGIS.

```sh
createdb pawmate && createdb pawmate_test
cd api
composer install
cp .env.example .env   # then set DB_USERNAME
php artisan key:generate
php artisan migrate --seed   # seeds species and breeds
php artisan serve
php artisan test
```

For sample pets around Baguio, run `php artisan db:seed --class=DemoSeeder` and sign in as `demo@example.com`. Rerun it after activating your own pet so some demo pets like it. The password is in `api/database/seeders/DemoSeeder.php`.

To review health records, run `php artisan verification:review` for open requests, then `php artisan verification:review <id> verified --reviewer=reviewer@example.com --reason="Matches the record." --expires=2027-12-31`. Other decisions are `rejected` and `revoked`.

To moderate reports, run `php artisan reports:review`, then `php artisan reports:review <id> suspend_pet --moderator=moderator@example.com --reason="Misleading profile."`. Other actions are `dismiss`, `suspend_account`, `ban_account`, and `restore`, which undoes that report's action.

Locally, verification and reset codes are written to `api/storage/logs/laravel.log`.

## Mobile

```sh
cd mobile
flutter run
flutter test
dart run build_runner build   # after changing Freezed classes
```

Config: `--dart-define=APP_ENV=development|staging|production --dart-define=API_BASE_URL=https://host/api/v1`.
The default API is `localhost:8000`, or `10.0.2.2:8000` on the Android emulator.

## Push notifications
The app is connected to the Firebase project `pawmate-7c52a`. Its client config is in `mobile/lib/core/config/firebase_options.dart`, generated with `flutterfire configure`.

For the API to send push, generate a private key under Project settings > Service accounts in the Firebase console and save it as `api/storage/app/private/fcm.json`, which git ignores. Set `FCM_CREDENTIALS` to use another path. Without the key, the app still shows in-app alerts.

iOS also needs the Push Notifications capability in Xcode and an APNs key uploaded to Firebase.

See `docs/api.md` for the API contract and `docs/decisions.md` for assumptions and open items.
