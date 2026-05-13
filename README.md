# Highest Wash (Flutter Customer App)

This is a Flutter iOS-first customer app for **Highest Wash** with a web-preview friendly UI.

## Run

```bash
flutter pub get
flutter run -d chrome
```

## Included
- Onboarding
- Home with trending-services carousel (`functions/v1/trending-services`)
- Services grid from Supabase `services`
- Service details + add to cart
- Bottom navigation (home/services/orders/profile)
- Auth page with email/password + OTP function calls
- Placeholders for checkout, orders, tracking, messages, notifications, profile

## Backend
Supabase credentials are wired in `lib/main.dart` per provided contract.
