# Ewire Shop App

A premium, high-performance Flutter e-commerce client implementing category lists, product catalog grids, product details views, a persistent local shopping cart, favorites tracking, and local theme preference persistence.

---

## 🚀 Tech Stack & Design Tools

*   **SDK Platform**: **Flutter 3.41.9** & Dart.
*   **UI/UX Design Generation**: **Stitch AI** (crafted for visual excellence, micro-animations, glassmorphism elements, and premium dark/light themes).
*   **Refactoring & Architecture**: **Antigravity AI Coding Assistant** (used for code modularization, clean stateless widget extraction, directory structuring, and dependency injection patterns).
*   **State Management**: `Provider` architecture utilizing ChangeNotifiers for reactive data streams.
*   **Networking Layer**: `Dio` client integrated with API endpoints to fetch live records.
*   **Local Storage persistence**: `Hive` database for local key-value and object caching (Cart items, Favorites lists, and Theme settings).

---

## 🏛️ Project Architecture Diagram

The application is structured into modular layer partitions matching clean development guidelines:

```mermaid
graph TD
    subgraph UI_Layer ["UI Layer - Widgets & Screens"]
        HomeScreen["home_screen.dart (Root View)"]
        HomeSection["home_section.dart"]
        ShopSection["shop_section.dart"]
        FavoritesSection["favorites_section.dart"]
        CartSection["cart_section.dart"]
        ProductDetailsScreen["product_details_screen.dart"]
        
        CategoryBadge["CategoryBadge (Stateless)"]
        FeaturedProductCard["FeaturedProductCard (Stateless)"]
        ProductGridCard["ProductGridCard (Stateless)"]
        FavoriteListItem["FavoriteListItem (Stateless)"]
        CartListItem["CartListItem (Stateless)"]
    end

    subgraph State_Management ["State Management - Providers"]
        ProductProvider["ProductProvider"]
        CartProvider["CartProvider"]
        FavoritesProvider["FavoritesProvider"]
        ProductDetailsProvider["ProductDetailsProvider"]
        ThemeProvider["ThemeProvider"]
    end

    subgraph Core_Services ["Core Services & Network"]
        DioService["DioService (REST Client)"]
        HiveService["HiveService (Local DB / Settings)"]
    end

    subgraph Models ["Data Layer / Models"]
        ProductListModel["ProductListModel"]
        ProductDetailsModel["ProductDetailsModel"]
    end

    %% UI to Providers connection
    HomeSection --> ProductProvider
    HomeSection --> CartProvider
    HomeSection --> FavoritesProvider
    
    ShopSection --> ProductProvider
    
    FavoritesSection --> FavoritesProvider
    CartSection --> CartProvider
    ProductDetailsScreen --> ProductDetailsProvider
    
    %% Extracted widgets watching providers directly
    FeaturedProductCard --> FavoritesProvider
    FeaturedProductCard --> CartProvider
    ProductGridCard --> FavoritesProvider
    ProductGridCard --> CartProvider
    FavoriteListItem --> FavoritesProvider
    FavoriteListItem --> CartProvider
    CartListItem --> CartProvider

    %% Providers to Core / Models connection
    ProductProvider --> DioService
    ProductProvider --> ProductListModel
    
    ProductDetailsProvider --> DioService
    ProductDetailsProvider --> ProductDetailsModel
    
    CartProvider --> HiveService
    FavoritesProvider --> HiveService
    ThemeProvider --> HiveService
```

---

## 📁 Directory Structure & Folder Breakdown

The project structure is organized by feature modules under a shared core domain to ensure scalability and easy maintenance:

```text
lib/
├── ewire_app.dart              # Main application configuration & theme bindings
├── main.dart                   # Service initialization, setup, and entrypoint
└── src/
    ├── core/                   # Shared configurations and system utilities
    │   ├── constants/          # Application strings, theme colors, URL endpoints
    │   ├── services/           # Service providers (Hive Database, Dio HTTP handler)
    │   └── theme/              # Theme configuration (Dark/Light setup) & provider
    └── features/               # Isolated feature-based module folders
        ├── home_screen/        # Main landing view & sections list
        │   ├── models/
        │   ├── presentation/   # Navigation and UI tab layout helpers
        │   └── ui/             # Screen modules & clean extracted Stateless widget components
        ├── product_details/    # Product details view features
        │   ├── models/
        │   ├── presentation/   # Details state controller providers
        │   └── ui/             # Detail presentation layers
        └── product_list/       # Global Catalog features (Providers, shared models)
            ├── models/         # Product item models
            └── presentation/   # Cart, favorites, and catalog state management
```

---

## ⚙️ Getting Started & Running

Follow these steps to run the application locally on your simulator/device:

1.  **Clone/Open project**:
    Navigate to the project root directory.

2.  **Install dependencies**:
    Fetch all package dependencies:
    ```bash
    flutter pub get
    ```

3.  **Run Static Analysis**:
    Ensure codebase conforms to clean code rules:
    ```bash
    flutter analyze
    ```

4.  **Run Unit/Widget Tests**:
    Verify widget assertions and state mappings:
    ```bash
    flutter test
    ```

5.  **Execute the Application**:
    Run a local build server or debug target:
    ```bash
    flutter run
    ```
