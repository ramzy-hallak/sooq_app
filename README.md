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
| UI polish to match Figma design | ⏳ Planned |

## 🏗️ Architecture

- **Clean Architecture** with domain use cases and strict layer separation
  (data / domain / presentation).
- **Feature-First** folder structure.
- **State management:** `flutter_bloc` (Cubit).
- **Error handling:** `Either<Failure, T>` with `fpdart`.
- **Networking:** `dio`.
- **Dependency injection:** constructor injection.
- **Localization:** Arabic RTL using `.arb` files and the Noto Sans Arabic font.

## 🛠️ Tech Stack

| Category | Package | Purpose |
|---|---|---|
| Framework | Flutter & Dart | UI |
| State management | flutter_bloc | Cubit-based state |
| Networking | dio | HTTP client |
| Functional errors | fpdart | `Either<Failure, T>` |

## 🚀 Getting Started

```bash
git clone https://github.com/ramzy-hallak/sooq_app.git
cd sooq_app
flutter pub get
flutter run --dart-define=API_BASE_URL=https://test-frontend-student.vercel.app
```

The API base URL is passed at build time with `--dart-define`, so nothing is hard-coded.

## 🔌 API

- `GET /api/categories`
- `GET /api/products`
- `POST /api/products`
- `PUT /api/products/:id`
- `DELETE /api/products/:id`

## 🧪 Testing

```bash
flutter test
```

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
