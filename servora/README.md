# Servora — Customer-Only Multi-Service Marketplace

Single Flutter app (Android + iOS), **customer-facing only**. Vendor
functionality lives in the separate Admin Operations Panel — bookings land
there for manual provider assignment.

## Stack

- Flutter + Dart · Riverpod · GoRouter · Dio
- Backend: NestJS + PostgreSQL/PostGIS + Redis (separate repo)
- Firebase (OTP/FCM), Google Maps, Razorpay, S3/Cloudinary

## Structure

```
lib/
  app/        theme, router, app shell
  core/       config, Dio client, secure storage, geolocator wrapper
  features/
    auth/         OTP + email login, register, forgot password, session
    catalog/      categories, services, search, nearby, service detail
    customer/     shell (Home/Bookings/Alerts/Profile) + screens
    booking/      booking wizard, list, status timeline, Razorpay pay
    addresses/    saved addresses CRUD + GPS fill
    payments/     history + invoices
    notifications/ notification centre
    profile/      customer profile + theme toggle
```

## Flows

- **Auth**: phone OTP (`/auth/otp/*`) or email+password (`/auth/login/email`),
  forgot-password link, register with optional password.
- **Discover**: location bar (GPS / manual search / saved addresses) →
  dynamic categories → popular / recommended / nearby rails → search.
- **Book**: service detail → address → date+slot → instructions/photos →
  cash or online (Razorpay) → confirmation with unique booking ID.
  Booking enters admin ops queue for provider assignment.
- **Track**: 9-status timeline (requested → completed/cancelled/disputed).

## Backend contract

Auth: `/auth/otp/request`, `/auth/otp/verify`, `/auth/register`,
`/auth/login/email`, `/auth/password/forgot`, `/auth/me`, `/auth/logout`.

Catalog: `GET /catalog/categories`, `GET /catalog/services`
(`?categoryId&q&lat&lng&popular&recommended&page&limit`),
`GET /catalog/services/:id`, `GET /catalog/coverage`.

Bookings: `GET/POST /bookings`, `GET /bookings/:id`,
`POST /bookings/:id/cancel`.

Payments: `POST /payments/orders`, `POST /payments/verify`,
`GET /payments`, `GET /payments/:bookingId/invoice`.

Addresses: `GET/POST /addresses`, `PUT/DELETE /addresses/:id`.
Geo: `GET /geo/reverse?lat&lng`, `GET /geo/search?q=`.
Misc: `GET /favorites`, `GET /reviews/mine`, `GET /notifications`.

## Run

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
cd servora
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1  # Android emulator
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api/v1   # iOS simulator
```

Platform notes: Android location/media permissions and iOS
location/photo usage descriptions are already declared.
Razorpay needs `keyId` returned by `/payments/orders` (server-side key).
