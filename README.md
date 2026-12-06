# Apna Mart (simple version)

This is the same Apna Mart app: same screens, same design, same Firebase
(Auth + Firestore). The code is written in a simple way:
Row, Column, Container, Stack, Expanded, ListView.builder, InkWell,
simple models, and controllers with Provider (ChangeNotifier).

## Folders

| Folder | What is inside |
|---|---|
| `lib/main.dart` | starts Firebase, makes the controllers, starts the app |
| `lib/models/` | data classes (Product, CartItem, AppOrder ...). Each has `fromFirestore` and `toMap` |
| `lib/services/` | the ONLY place that talks to Firebase (Auth and Firestore) |
| `lib/controllers/` | keep the app data and call the services. Screens use `context.watch<...>()` |
| `lib/view/screens/` | the 24 screens |
| `lib/view/widgets/` | small reusable parts (product card, banner, bottom bar ...) |
| `lib/view/components/` | buttons and text fields |
| `lib/utils/` | colors, picture paths, routes, validators, formatters |
| `lib/data/dummy_data.dart` | small fixed lists that are not in Firestore |

## How data moves

Screen → Controller → Service → Firestore, and back:
Firestore stream → Service → Controller (`notifyListeners()`) → Screen builds again.

## Firestore collections

`users/{uid}`, `users/{uid}/addresses`, `carts/{uid}`, `orders`, `counters/orders`,
`couponUsage`, `products`, `categories`, `banners`, `coupons`.
Placing an order is one Firestore **transaction** (`services/order_service.dart`):
it reads the prices and stock again, checks the coupon, makes the order number,
lowers the stock, saves the order and empties the cart.

## Run

```bash
flutter pub get
flutter analyze
flutter run
```

The Firebase project, `firestore.rules` and the seed scripts are the same as before
(steps below).

---


# Apna Mart – smart grocery shopping (Flutter + Firebase)

Apna Mart is the original Flutter app (same screens, design, colours and
navigation) with **Firebase Authentication** and **Cloud Firestore** as its
backend. It runs on **Android** and **Web (Chrome)**.

| Module | Before | Now |
|---|---|---|
| Login / signup / forgot password | fake accounts in SharedPreferences (plain-text passwords) | Firebase Auth (email + password), real reset email |
| Session | JSON in SharedPreferences | Firebase's persistent session (auto-restored on start) |
| Profile | local | `users/{uid}` in Firestore (name, email, phone, createdAt) |
| Products, categories, banners, coupons | hard-coded in `dummy_data.dart` | live Firestore collections |
| Search | dummy list | live catalog (name, sub-category, category) |
| Cart | local | `carts/{uid}`, restored after login, one cart per user |
| Addresses | local | `users/{uid}/addresses` |
| Checkout / orders | fake 1.6 s delay, local list | Firestore **transaction** that re-prices from Firestore, checks stock and coupon, writes the order |

---

## 1. What you need

* Flutter **3.44 or newer** (the project's `pubspec.lock` was created with it) and Dart 3.12+
* Node.js **22+** (only for the seed / admin scripts and the Firebase CLI)
* A Google account for the Firebase console
* An Android emulator / phone (API 24+) and/or Chrome

## 2. Firebase setup (one time, about 10 minutes)

You do everything below in your own Firebase console. Never send anyone your
passwords or service-account keys.

1. **Create the project** – https://console.firebase.google.com → *Add project* → name it (e.g. `apna-mart`). Google Analytics is optional.
2. **Enable sign-in** – *Build → Authentication → Get started → Sign-in method → Email/Password → Enable → Save*.
   Optional: *Authentication → Templates* to customise the password-reset email.
3. **Create Firestore** – *Build → Firestore Database → Create database* → pick a location close to your users (e.g. `asia-south1`) → start in **production mode** (the real rules are deployed in step 5).
4. **Connect the app** (creates `lib/firebase_options.dart` and `android/app/google-services.json`):
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   cd apna_mart
   flutterfire configure --platforms=android,web
   ```
   Choose the project from step 1. Accept the Android package name `com.example.apna_mart` (or change `applicationId` in `android/app/build.gradle.kts` first if you want your own).
5. **Deploy the security rules**:
   ```bash
   cp .firebaserc.example .firebaserc      # then put your project id inside
   firebase deploy --only firestore:rules,firestore:indexes
   ```
6. **Load the catalog** (24 products, 7 categories, 3 banners, 2 coupons – the app's original sample data, from `tool/firebase/seed_data.json`):
   1. Firebase console → ⚙ *Project settings → Service accounts → Generate new private key*. Save the JSON file **outside** the project folder. It is a secret; it is never needed by the app.
   2. Run:
      ```bash
      cd tool/firebase
      npm install
      # macOS / Linux
      export GOOGLE_APPLICATION_CREDENTIALS="$HOME/keys/apna-mart-admin.json"
      # Windows PowerShell
      # $env:GOOGLE_APPLICATION_CREDENTIALS="C:\keys\apna-mart-admin.json"
      node seed_firestore.js --project YOUR_PROJECT_ID --dry-run   # preview
      node seed_firestore.js --project YOUR_PROJECT_ID             # write
      ```
   Re-running is safe: documents are merged, and the order counter is never reset. Use `--keep-stock` to keep current stock numbers, `--only coupons,banners` to seed a subset.
7. **(Optional) make yourself admin** so you can manage the shop data with your own account:
   ```bash
   node set_admin.js --project YOUR_PROJECT_ID you@example.com
   ```

## 3. Run

```bash
flutter pub get
flutter run -d chrome          # Web
flutter run -d <android-id>    # Android  (flutter devices lists ids)
flutter test                   # unit tests for models / coupon / parsing logic
```
In VS Code: open the folder, run *Flutter: Select Device*, then **F5**.

If you skip step 4 the app does not crash – it opens a **"Finish Firebase setup"** screen that lists the steps.

### Local testing without touching the real project (optional)
```bash
firebase emulators:start --project demo-apna-mart
node tool/firebase/seed_firestore.js --project demo-apna-mart --emulator
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATORS=true
```
(The emulator needs Java 11+. Android emulators reach it through `10.0.2.2`, which the app handles.)

## 4. Firestore structure

```
users/{uid}                        name, email, phone, uid, createdAt, updatedAt
users/{uid}/addresses/{addressId}  label, street, area, city, province, postalCode, note, phone, isDefault
users/{uid}/couponUsage/{CODE}     orderId, usedAt        (one-time coupons already used)
carts/{uid}                        userId, items[{productId, packLabel, quantity}], couponCode, updatedAt
orders/{orderId}                   userId, number, status, items[...], itemCount, subtotal, discount,
                                   deliveryFee, total, couponCode, paymentMethod, deliverySlot,
                                   customer{...}, deliveryAddress{...}, createdAt, updatedAt
products/{productId}               name, unit, categoryId, subCategory, price, oldPrice, badge, rating,
                                   reviews, image, tint, packs[{label, multiplier}], description,
                                   nutrition{}, stock, isActive, isDealOfTheDay, sortOrder
categories/{categoryId}            name, image, tint, subCategories[], sortOrder, isActive
banners/{bannerId}                 tag, title, buttonLabel, categoryId, imageBack, imageFront,
                                   isActive, sortOrder, startsAt?, endsAt?
coupons/{CODE}                     code, title, description, badgeTop, badgeBottom, type (flat|freeDelivery),
                                   value, minSubtotal, isActive, expiresAt?, oneTimePerUser
counters/orders                    value   (last order number, e.g. 10481 → next order #AM-10482)
```
* Prices are whole rupees. `image` is a bundled asset path (`lib/assets/images/tomato.png`) **or** an `https://` URL (e.g. Firebase Storage / any CDN). `tint` is `#RRGGBB`.
* Product IDs `p1`…`p24` and category IDs (`vegetables`, `dairy`, …) are kept from the original app.
* `stock` counts units: each cart line quantity uses one unit regardless of pack size.
* All queries are single-field (`isActive == true`, `userId == uid`), so **no composite indexes** are needed; sorting happens in the app.

## 5. Security (firestore.rules)

* Users can read/write **only their own** profile, addresses, coupon usage and cart (path `{uid}` must equal their login UID).
* Products, categories, banners and coupons are **readable by everyone, writable only by admins** (`admin: true` custom claim, set with `set_admin.js`). There is no "admin" field a user could set on their own profile.
* Orders: readable only by their owner (and admins); only admins can change status or delete.
* A new order is accepted only if: it belongs to the caller, status is `inProgress`, the timestamp is the server time, `total = subtotal − discount + deliveryFee`, the delivery fee follows the Rs. 2,000 / Rs. 150 rule, the coupon exists, is active, not expired, meets its minimum and (for one-time coupons) has not been used before, and the order number is the next counter value.
* Customers may only **reduce** a product's `stock`, never change prices or anything else.
* Everything not listed is denied. There are no open `allow read, write: if true` rules.

### Order security – what is and is not guaranteed
`OrderService.placeOrder` runs one Firestore **transaction**: it reads every ordered product, the coupon and the counter **from Firestore**, recalculates every price, the discount and the delivery fee from that data (prices held by the app are ignored), checks stock, and then writes the order, reduces stock, records the coupon use, increments the order number and clears the cart – all or nothing.

The rules re-check the totals, coupon, delivery fee and order number. What **client-side rules cannot do** is loop over the `items` list to prove that each unit price equals the product's Firestore price. So a person who builds their **own modified client** could write an order with fake item prices. The real app can't do this, and every order stores the item prices it used, so a mismatch shows up when you review the order before dispatch (orders are Cash on Delivery).

**Full server-side enforcement needs Cloud Functions**, which I have **not** enabled:
* Cloud Functions only run on the **Blaze (pay-as-you-go) plan**, which needs a billing account (card) on the Google Cloud project.
* Firebase's pricing page (checked Nov 2026) lists 2M invocations/month at no cost, then $0.40 per million, plus no-cost GB-second / CPU-second quotas; deployments also use Cloud Build and Artifact Registry (first 500 MB at no cost). A small shop usually stays within the free usage, but anything above it is billed. Check https://firebase.google.com/pricing and set a **budget alert** before upgrading.
* To switch later: move the transaction logic from `lib/services/order_service.dart` into a callable function (`placeOrder`), call it from the app with the `cloud_functions` package, and change `allow create` under `match /orders/{orderId}` and the customer stock rule under `match /products/{productId}` to `false`.

## 6. Managing products, categories, coupons and banners

There is no admin panel in the original project, so none was added. Manage the shop data in one of these ways:

* **Firebase console → Firestore Database** – edit any field. Changes appear in the running app immediately (live listeners). Examples:
  * price change: edit `products/p1.price`
  * hide a product: `isActive = false`; out of stock: `stock = 0`
  * new product: add a document in `products` with at least `name, price, categoryId, subCategory, unit, image, tint, packs, stock, isActive = true`
  * disable a banner: `banners/banner2.isActive = false`, or set `startsAt` / `endsAt` (Timestamp)
  * coupon expiry: `coupons/FRESH100.expiresAt` (**Timestamp** type, not a string)
  * order status: `orders/{id}.status` = `inProgress`, `onTheWay`, `delivered` or `cancelled` (needs an admin account, or just use the console)
* **Bulk changes** – edit `tool/firebase/seed_data.json` and run `node seed_firestore.js --project ... --keep-stock`.

## 7. What stays on the device (SharedPreferences)

* **Recent searches** – a device preference, not personal account data.
* On first start the app **deletes** the keys the old demo build left behind (`accounts` – which held plain-text passwords – `session_user`, `cart`, `cart_coupon`, `addresses`, `orders`).
* Firestore's own offline cache (on by default on Android) keeps the catalog and the user's data readable without a connection.
* The demo option that pre-filled every new install with sample cart, addresses and orders was removed: it would have written fake orders into real accounts. Sample catalog data is now loaded once with the seed script.

## 8. Project structure (new / changed files)

```
lib/main.dart                         Firebase init, providers, optional emulator mode
lib/firebase_options.dart             placeholder – replaced by `flutterfire configure`
lib/controllers/auth_controller.dart  Firebase Auth state, login/register/reset/profile
lib/controllers/session_binder.dart   loads / clears per-user data on login / logout
lib/controllers/catalog_controller.dart, cart_controller.dart, address_controller.dart,
               order_controller.dart, product_search_controller.dart
lib/services/auth_service.dart, profile_service.dart, catalog_service.dart, cart_service.dart,
             address_service.dart, order_service.dart, firestore_paths.dart
lib/models/*                          + fromFirestore() mapping
lib/utils/firestore_parse.dart        tolerant readers for hand-edited Firestore data
lib/view/screens/firebase_setup_screen.dart
firestore.rules, firestore.indexes.json, firebase.json, .firebaserc.example
tool/firebase/seed_firestore.js, set_admin.js, seed_data.json, package.json
test/widget_test.dart                 unit tests (replaces the broken counter test)
```
Screens keep their layouts; the only visible additions are loading / empty / error states, a real "Change password" (sends a reset email) and messages when an email change needs confirmation.

## 9. Troubleshooting

| Symptom | Fix |
|---|---|
| "Finish Firebase setup" screen | Run step 4, then stop and restart the app (hot reload is not enough). |
| Home shows "You are offline" with internet on | Usually `permission-denied`: deploy the rules (step 5). Check the debug console for `Catalog stream error`. |
| Home shows "No products yet" | Run the seed script (step 6). |
| Login says sign-in is not enabled | Enable Email/Password (step 2). |
| Order fails with "could not be verified" | Rules not deployed, or the coupon document has `expiresAt` as a string instead of a Timestamp. |
| Android build error mentioning `minSdk` | Already set to 24 in `android/app/build.gradle.kts`; run `flutter clean`. |
| Android build error from `com.google.gms.google-services` after `flutterfire configure` | Auth and Firestore do not need that Gradle plugin (the app passes options from `firebase_options.dart`). Remove the plugin lines FlutterFire added to `android/settings.gradle.kts` and `android/app/build.gradle.kts`, or update its version. |
| Password reset email not arriving | Check spam; the sender is `noreply@<project>.firebaseapp.com`. |
