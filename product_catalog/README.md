# Product Catalog — Tech Gadol Technical Assessment

A Flutter product catalog app built with a custom design system, DummyJSON API integration, responsive master-detail layout, and Bloc state management.

## Setup & Run Instructions

**Flutter version:** Stable 3.x (tested against SDK `>=3.2.0 <4.0.0`)

### Prerequisites

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (stable channel).
2. Verify: `flutter doctor`

### First-time setup

```bash
cd product_catalog

# Generate platform folders if missing (android, ios, web, etc.)
flutter create . --project-name product_catalog

flutter pub get
flutter analyze
flutter test
```

### Run the app

```bash
# Mobile / desktop
flutter run

# Web (deep linking friendly)
flutter run -d chrome

# Tablet master-detail layout (width >= 768px)
flutter run -d windows
# or resize Chrome devtools / use an iPad simulator
```

### Deep linking

Product detail route: `/products/:id` (e.g. `/products/1`)

On web, navigate directly to `http://localhost:<port>/#/products/5` (hash strategy depends on URL config).

---

## Architecture Overview

```
lib/
├── main.dart                 # Entry point
├── app.dart                  # DI, theme, global Bloc providers
├── core/
│   ├── constants/            # API URLs, breakpoints, debounce
│   ├── network/              # Dio ApiClient
│   ├── theme/                # Light/dark ThemeData
│   └── utils/                # Validators, logging
├── data/
│   ├── models/               # Product, ProductsPage
│   ├── datasources/          # Remote API calls
│   └── repositories/         # Business data orchestration
└── presentation/
    ├── design_system/        # Reusable themed components
    ├── bloc/                 # ProductsBloc, CategoriesCubit, ProductDetailCubit
    ├── router/               # GoRouter configuration
    └── screens/              # List, detail, adaptive shell
```

### Key decisions

| Area | Choice | Rationale |
|------|--------|-----------|
| State | **flutter_bloc** | Explicit states (initial/loading/loaded/error/empty), easy to test |
| Navigation | **go_router** | Declarative routes, deep links, adaptive layouts |
| Networking | **dio** | Timeouts, query params, clear error types |
| Images | **cached_network_image** | Lazy load + cache for smooth scrolling |
| Structure | **Repository pattern** | Separates UI from API; mockable in tests |

### State flow

- `ProductsBloc` — paginated list, search debounce (UI), category filter, infinite scroll
- `CategoriesCubit` — loads `/products/categories` once
- `ProductDetailCubit` — single product by ID
- `ThemeCubit` — light/dark toggle

### Responsive routing

`AdaptiveProductsPage` checks `MediaQuery` width against **768px**:

- **Phone:** list at `/products`, push detail at `/products/:id`
- **Tablet:** master-detail `Row` (~380px list + detail panel)

List state (scroll, filters) is preserved via:

- App-level `ProductsBloc` (not disposed on navigation)
- `AutomaticKeepAliveClientMixin` on the list
- `PageStorageKey` on the `ListView`

---

## Design System Rationale

Components in `lib/presentation/design_system/components/`:

| Component | Purpose |
|-----------|---------|
| `AppSearchBar` | Debounced search input with clear action |
| `CategoryChip` | Horizontal filter chips (All + API categories) |
| `ProductCard` | List item with image, price, rating, selection state |
| `ProductImage` | Cached image + placeholder on invalid URL |
| `ProductSkeleton` / `ProductListSkeleton` | Shimmer loading placeholders |
| `ErrorState` | API failure with retry |
| `EmptyState` | No results / tablet prompt |
| `AppButton` | Primary/secondary/text variants |

**Theming:** `AppTheme.light` and `AppTheme.dark` use shared `AppColors` tokens. All components read from `Theme.of(context)` so they adapt automatically. Toggle via app bar icon (ThemeCubit).

**API choices:** Stateless widgets with required callbacks (`onTap`, `onChanged`) keep components reusable and testable without Bloc coupling.

---

## Data Validation

`ProductValidators` + `Product.fromJson`:

- Invalid/missing image URL → empty string → `ProductImage` placeholder + **warning** log
- Missing/negative price → `"Price unavailable"` + **error** log
- Missing text fields → sensible defaults (`Unknown brand`, `Untitled`, etc.)

---

## Testing

```bash
flutter test
```

| Test file | Coverage |
|-----------|----------|
| `test/core/product_validators_test.dart` | Validation helpers |
| `test/data/product_model_test.dart` | JSON parsing & defaults |
| `test/bloc/products_bloc_test.dart` | Bloc transitions (bloc_test + mocktail) |
| `test/widgets/product_card_test.dart` | ProductCard light/dark |
| `test/widgets/category_chip_test.dart` | CategoryChip label & tap |

---

## Limitations & Future Improvements

- **Search + category:** DummyJSON has no combined endpoint; search results are filtered by category client-side, so pagination may skip sparse pages.
- **Category pagination:** `/products/category/{name}` returns all items; pagination is simulated via slice (less ideal for huge categories).
- **Offline / cache:** Not implemented (Enhancement B).
- **Component showcase:** Not implemented (Enhancement A).
- **Hero animations / pull-to-refresh:** Not implemented (Enhancement C).
- **Theme:** Starts on system mode; toggle switches light ↔ dark only.

With more time: integration tests, `golden_toolkit` screenshots, `hydrated_bloc` for filter persistence, and stricter combined-filter pagination.

---

## AI Tools Usage

This project was scaffolded with AI assistance (Cursor/Claude) for:

- Initial folder structure and dependency selection
- Boilerplate for design system components and Bloc tests

**Human refinements:**

- Combined search + category filtering strategy for DummyJSON limitations
- Adaptive master-detail routing with scroll/state preservation
- Data validation logging requirements from the spec
- README and test coverage aligned to assessment rubric

---

## API Reference

Base URL: `https://dummyjson.com`

- `GET /products?limit=20&skip=0`
- `GET /products/search?q={query}&limit=20&skip=0`
- `GET /products/categories`
- `GET /products/category/{name}`
- `GET /products/{id}`

---

## Suggested Git Commit History

For submission, use incremental commits such as:

1. `chore: initialize flutter project and dependencies`
2. `feat: add core theme, network layer, and data models`
3. `feat: implement design system components`
4. `feat: add products bloc and repository`
5. `feat: build list and detail screens with go_router`
6. `feat: responsive master-detail layout for tablet`
7. `test: add unit and widget tests`
8. `docs: add README with architecture and setup`
