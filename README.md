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

For sample pets around Baguio, run `php artisan db:seed --class=DemoSeeder` and sign in as `demo@example.com`. It also fills the admin queues with sample reports, pending photos, and verification requests. Rerun it after activating your own pet so some demo pets like it. The password is in `api/database/seeders/DemoSeeder.php`.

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

## Public site

```sh
cd web
npm install
npm run dev   # http://localhost:3200
```

## Admin dashboard

```sh
cd admin
npm install
npm run dev   # http://localhost:3000
```

`DemoSeeder` adds `admin@example.com`, `moderator@example.com`, and `reviewer@example.com`. To give an existing, verified account access, run `php artisan staff:role you@example.com admin`. Other roles are `moderator`, `reviewer`, and `owner`, which removes access.

Urgent reports email moderators and admins a link to the report. Set `ADMIN_URL` in `api/.env` to the dashboard's address (default `http://localhost:3000`).

Config: `API_URL` (default `http://127.0.0.1:8000/api/v1`) and `NEXT_PUBLIC_TIME_ZONE` (default `Asia/Manila`, set before building). Local uploads skip review unless `PHOTO_AUTO_APPROVE=false` is set in `api/.env`.

The same decisions also work from the command line:

```sh
php artisan verification:review   # lists open requests
php artisan verification:review <id> verified --reviewer=reviewer@example.com --reason="Matches the record." --expires=2027-12-31
php artisan reports:review        # lists open reports
php artisan reports:review <id> suspend_pet --moderator=moderator@example.com --reason="Misleading profile."
```

Other decisions are `rejected` and `revoked`. Other report actions are `dismiss`, `suspend_account`, `ban_account`, and `restore`, which undoes that report's action.

## Push notifications
The app is connected to the Firebase project `pawmate-7c52a`. Its client config is in `mobile/lib/core/config/firebase_options.dart`, generated with `flutterfire configure`.

For the API to send push, generate a private key under Project settings > Service accounts in the Firebase console and save it as `api/storage/app/private/fcm.json`, which git ignores. Set `FCM_CREDENTIALS` to use another path. Without the key, the app still shows in-app alerts.

iOS also needs the Push Notifications capability in Xcode and an APNs key uploaded to Firebase.

## CI
`.github/workflows/ci.yml` runs the API tests, Flutter checks, and the admin and public-site builds on every pull request and push to `main`.

See `docs/api.md` for the API contract and `docs/decisions.md` for assumptions and open items.
