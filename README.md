# Sooq App 🛒

A Flutter marketplace app for browsing product categories and products, built with
**Clean Architecture** and a **Feature-First** structure, with full **Arabic (RTL)** support.

## 📌 Status

| Feature | Status |
|---|---|
| Project setup & architecture | ✅ Done |
| Categories (list from API) | ✅ Done |
| Products (list & details) | ✅ Done |
| Search, filter & pagination | ✅ Done |
| Add / edit / delete products | ✅ Done |
| UI polish, responsive layout & accessibility | ✅ Done |

## 🏗️ Architecture

- **Clean Architecture** with domain use cases and strict layer separation
  (data / domain / presentation).
- **Feature-First** folder structure.
- **State management:** `flutter_bloc` (Cubit).
- **Error handling:** `Either<Failure, T>` with `fpdart`.
- **Networking:** `dio`.
- **Dependency injection:** constructor injection.
- **Localization:** Arabic RTL using `.arb` files and the Noto Sans Arabic font.
- `lib/core/` contains networking, failures, and theme; each feature has
  `data/`, `domain/`, and `presentation/` layers; `lib/l10n/` contains Arabic
  localization.

## 🛠️ Tech Stack

| Category | Package | Purpose |
|---|---|---|
| Framework | Flutter & Dart | UI |
| State management | flutter_bloc | Cubit-based state |
| Networking | dio | HTTP client |
| Material components | material_ui | App widgets and theming |
| Icons | cupertino_icons | Icon font set |
| Functional errors | fpdart | `Either<Failure, T>` |
| Localization | flutter_localizations | Flutter locale support |
| Number formatting | intl | Arabic number formatting |
| UI and unit tests | flutter_test | Widget, Cubit, and repository tests |

## 🚀 Getting Started

```bash
git clone https://github.com/ramzy-hallak/sooq_app.git
cd sooq_app
flutter pub get
flutter run --dart-define=API_BASE_URL=https://test-frontend-student.vercel.app
```

The API base URL is passed at build time with `--dart-define`, so nothing is hard-coded.
The default is `https://test-frontend-student.vercel.app`.

## 🧩 API contract

Successful responses use an envelope:

```json
{
  "success": true,
  "message": "Success",
  "data": {}
}
```

Category-list `data` is a list. Product-list `data` contains `items` and
`pagination` (`page`, `limit`, `totalItems`, `totalPages`). Product prices may
be numbers or numeric strings; the model normalizes them for display.

## 🔌 API routes and verification

| # | Method and path | Coverage |
|---:|---|---|
| 1 | `GET /api/categories` | Server read + mocked HTTP contract |
| 2 | `GET /api/categories/:id` | Server read + mocked HTTP contract |
| 3 | `POST /api/categories` | Mocked HTTP contract; live write deferred |
| 4 | `PUT /api/categories/:id` | Mocked HTTP contract; live write deferred |
| 5 | `DELETE /api/categories/:id` | Mocked HTTP contract; live write deferred |
| 6 | `GET /api/products` | Server read, search/filter/pagination + mocked HTTP contract |
| 7 | `GET /api/products/:id` | Server read + mocked HTTP contract |
| 8 | `POST /api/products` | Mocked HTTP contract; live write deferred |
| 9 | `PUT /api/products/:id` | Mocked HTTP contract; live write deferred |
| 10 | `DELETE /api/products/:id` | Mocked HTTP contract; live write deferred |

### cURL examples

```bash
curl --fail-with-body "https://test-frontend-student.vercel.app/api/categories"
curl --fail-with-body "https://test-frontend-student.vercel.app/api/products?page=1&limit=10"
curl --fail-with-body "https://test-frontend-student.vercel.app/api/products/PRODUCT_ID"
curl --fail-with-body "https://test-frontend-student.vercel.app/api/products?search=book&minPrice=1&maxPrice=100"
```

Example create requests (use only your authorized test records):

```bash
curl --fail-with-body -X POST "https://test-frontend-student.vercel.app/api/categories" \
  -H "Content-Type: application/json" \
  -d '{"name":"Books","description":"Reading"}'

curl --fail-with-body -X POST "https://test-frontend-student.vercel.app/api/products" \
  -H "Content-Type: application/json" \
  -d '{"name":"Sample book","price":12,"quantity":1,"categoryId":"CATEGORY_ID"}'

curl --fail-with-body -X PUT "https://test-frontend-student.vercel.app/api/categories/CATEGORY_ID" \
  -H "Content-Type: application/json" \
  -d '{"name":"Books","description":"Updated reading category"}'

curl --fail-with-body -X PUT "https://test-frontend-student.vercel.app/api/products/PRODUCT_ID" \
  -H "Content-Type: application/json" \
  -d '{"name":"Sample book","price":14,"quantity":2,"categoryId":"CATEGORY_ID"}'

curl --fail-with-body -X DELETE "https://test-frontend-student.vercel.app/api/categories/CATEGORY_ID"
curl --fail-with-body -X DELETE "https://test-frontend-student.vercel.app/api/products/PRODUCT_ID"
```

Write examples are documentation only. No live create, update, or delete was
sent during this verification: the server exposes shared sample records and
no isolated account-owned test records or cleanup authorization was available.
Live writes remain deferred until such records/environment are provided.

## 🧪 Testing

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

Tests use in-memory repository substitutes and a Dio interceptor; they do not
mutate the live API. Coverage includes category/product list states, product
details, form validation, filter controls, all ten HTTP method/path contracts,
stale search responses, and duplicate form submission.

## ✅ Task 9 verification

| Check | Result |
|---|---|
| `GET /api/categories` | HTTP 200; six categories returned |
| `GET /api/categories/:id` | HTTP 200 using an ID returned by the list |
| `GET /api/products?page=1&limit=2` and page 2 | HTTP 200; pagination metadata verified |
| `GET /api/products?search=...` | HTTP 200; empty result for a unique non-matching query |
| Product category/price filters | HTTP 200; category filter tested with a listed product's category |
| `GET /api/products/:id` | HTTP 200 using an ID returned by the list |
| Category/product create, update, delete | Not sent to shared server; mocked contract coverage only |
| Offline/error handling | `NetworkFailure` mapping and error-state widget tests pass; no device network toggle performed |
| Android build | `flutter build apk --debug` succeeded; APK at `build/app/outputs/flutter-apk/app-debug.apk` |
| Android device launch | App installed and launched on SM G990E; ADB/Flutter connection dropped after startup, so manual flows on device remain unverified |
| `dart format --output=none --set-exit-if-changed .` | Passed; 59 files, no changes |
| `flutter analyze` | 24 info-level notices, no warnings/errors; exits non-zero because of existing deprecation/style infos |
| `flutter test` | 28 tests passed |
| Collaborator invitation | Not sent; GitHub browser interaction was interrupted. Repository owner must invite `mohamad.adib.tawil@gmail.com` with Read access |

Live integration reads confirmed response envelopes and representative
list/detail/filter/pagination paths. Search, filters, and CRUD state behavior
are also covered by local tests. Shared server records were not modified.

## 📸 Screenshots

| Screen | Screenshot |
|---|---|
| Categories | ![Categories list](assets/screenshots/task-8/categories-list.png) |
| Products | ![Products list](assets/screenshots/task-8/products-list.png) |
| Products with enlarged text | ![Products list with enlarged text](assets/screenshots/task-8/products-list-large-text.png) |
| Add product | ![Add product form](assets/screenshots/task-8/add-product.png) |
| Product filters | ![Product filters](assets/screenshots/task-8/product-filters.png) |

## 👨‍💻 Author

**Ramzy Hallak** — Flutter Developer
GitHub: [@ramzy-hallak](https://github.com/ramzy-hallak)
Repository: [ramzy-hallak/sooq_app](https://github.com/ramzy-hallak/sooq_app)
Task 9 branch: [task-9](https://github.com/ramzy-hallak/sooq_app/tree/task-9)
Task 9 was pushed directly to `main` and `task-9`; no pull request was opened.
