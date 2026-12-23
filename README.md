# Product Explorer — Flutter Machine Test

A monochrome white-and-black **Flutter** application built with **BLoC** (`flutter_bloc` + `bloc_concurrency`) and **Clean Architecture (Feature-First)** to browse products, search/sort/filter, inspect full product details, and view carts using the **DummyJSON API**, complete with **offline caching**, **Dio request cancellation**, **responsive mobile & web layouts**, and **25 offline automated tests**.

---

## Features

- **Product Listing (`Home` & `Products`)**
  - Live data fetched via `Dio` from `https://dummyjson.com` (`GET /products`, `/products/search`, `/products/category/{category}`, `/products/category-list`) defined centrally in `lib/core/constants/api_endpoints.dart`.
  - Optimized queries using `select` field projection, `limit`/`skip` pagination (infinite scroll + Load More button), `sortBy`/`order` sorting, and `modifiedAfter`/`modifiedBefore` ISO 8601 date filtering.
  - **Search Optimization**: 500ms BLoC debounce (`restartable`), 2-character minimum query length, `Dio CancelToken` cancellation for superseded requests, duplicate request prevention, and non-destructive inline loading while preserving existing results.
  - Displays product image, title, category, rating, discount badge, brand, and price.
  - Includes **shimmer skeleton loading**, **empty** (with reset filters), and **custom error** (with retry) states, plus pull-to-refresh.
- **Product Details (`Overview`)**
  - Fetches live product details via `GET /products/{id}` (`ProductDetailBloc`).
  - Swipeable multi-image gallery (`PageView`) with counter pill and clickable thumbnail strip.
  - Displays title, rating, review count, discounted price, original price, discount percentage, brand, category, stock & availability status, shipping & warranty highlights, specifications (`SKU`, `weight`, `dimensions`, `barcode`, `returns`, `minimumOrderQuantity`), tags, and customer reviews.
  - Smooth `MaterialPageRoute` navigation, spring-animated **Add to cart** button, and top-right monochrome toast (`AppToast`).
- **Carts (`Cart` Tab & `CartDetailPage`)**
  - Displays locally added bag items (with `-`/`+` quantity controls and live subtotal) alongside paginated DummyJSON customer carts (`GET /carts` & `GET /carts/{id}`).
  - Floating glassmorphic bottom navigation bar (`Home`, `Shop`, `Cart` with live badge, `Profile`).
- **Offline Support & Caching**
  - 5-minute TTL in-memory query cache keyed by query, category, sort, date range, `select`, and pagination (`forceRefresh` invalidates cache).
  - Persistent disk cache via `SharedPreferences` so previously fetched products and categories remain accessible offline with an **Offline mode** banner and **Retry** action.
- **Design System & Responsive UI**
  - Monochrome white-and-black `AppColors` & `AppTheme`, 4dp-grid tokens (`AppSpacing`), `KSizedBox`, `KPadding` / `KPad`, and `AppResponsive` / `ResponsiveContainer` (1-column list on mobile, 2–3 column grid on tablet/web, 2-column detail view on wide screens).

---

## Architecture Overview

```text
lib/
├── main.dart                         # App entry point, RepositoryProvider & MultiBlocProvider
├── core/
│   ├── constants/                    # ApiEndpoints, AppConstants, AppSpacing, AppRadius, AppAssets
│   ├── error/                        # Exceptions & Failures (including cancellation)
│   ├── extensions/                   # BuildContext & Widget helpers
│   ├── theme/                        # Monochrome AppColors, AppTextStyles, AppTheme
│   ├── usecase/                      # UseCase<Output, Params> contract
│   ├── utils/                        # AppResponsive & ResponsiveContainer
│   └── widgets/                      # KSizedBox, KPadding, FloatingGlassBottomNav, AppShimmer, AppToast
└── features/
    ├── navigation/                   # NavBloc + MainShellPage
    ├── home/                         # HomePage + header, search bar, categories, promo banner
    ├── products/                     # Clean Architecture (data / domain / presentation)
    ├── cart/                         # CartBloc, CartDetailBloc, CartPage, CartDetailPage
    └── profile/                      # ProfilePage (bag count, favorites, offline cache controls)
```

---

## Setup Instructions

### Prerequisites
- Flutter SDK `>= 3.x` (tested with Flutter `3.47.1` / Dart `3.13.1`)
- Android Studio / Xcode / Chrome (for web)

### Steps
1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd machinetest
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Run the application**
   ```bash
   # Mobile / Emulator
   flutter run

   # Web (Chrome)
   flutter run -d chrome
   ```

---

## Running Automated Tests

All unit and widget tests run **100% offline** using fake repositories and mocked `Dio` adapters:

```bash
flutter analyze
flutter test
```

### Test Coverage (25 tests)
- `test/features/products/product_model_test.dart`: DummyJSON JSON parsing, `dimensions`/`weight`/`barcode`, `meta.updatedAt`, and fallback defaults.
- `test/features/products/product_remote_data_source_test.dart`: `Dio` endpoint URLs (`select`, `sortBy`, `order`, `modifiedAfter`, `limit`, `skip`, `/products/search`, `/products/{id}`) and `CancelToken` cancellation.
- `test/features/products/product_repository_test.dart`: Paginated fetch, TTL in-memory cache + `forceRefresh`, cancellation propagation, and offline cache fallback with sorting/date filtering.
- `test/features/products/products_bloc_test.dart`: 500ms search debounce, 2-char minimum length, duplicate request prevention, `CancelToken` superseding, sorting/date filters, pagination, error/retry, and `ProductDetailBloc`.
- `test/features/cart/cart_bloc_test.dart`: `/carts` & `/carts/{id}` data source, `CartBloc` local bag + pagination, and `CartDetailBloc`.
- `test/widget_test.dart`: Listing, floating bottom nav, `ProductOverviewPage` gallery & specs, animated Add-to-Cart & top-right toast, Cart navigation, Sort & Filter sheet, search & clear, shimmer skeleton, error/retry, and 1280×800 responsive web grid.

---

## Screenshots

| Home & Listing | Product Details (Overview) | Products & Sort/Filter |
| :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="240" alt="Home & Product Listing" /> | <img src="docs/screenshots/overview.png" width="240" alt="Product Details Overview" /> | <img src="docs/screenshots/products_filter.png" width="240" alt="Products Sort & Filter" /> |
