# Narxpresso

Narxpresso is a Flutter mobile app for a coffee shop at Narxoz University.
Users can browse a live menu loaded from a cloud REST API, look at each drink in detail, save favorites, fill a shopping cart and switch to dark mode. 
The cart, favorites and theme are saved on the device and survive a full app restart.

> Final project for **Mobile Application Development for Android (CSS4013-ENG-1)**
> By: **Elina Akhmetshina**

## Screenshots 
|               Registration               | Menu | Product details |
|:----------------------------------------:|:---:|:---:|
| <img src="screenshots/01_registration.png" width="230"> | <img src="screenshots/06_menu.png" width="230"> | <img src="screenshots/08_product.png" width="230"> |

| Cart | Favorites | Dark mode |
|:---:|:---:|:---:|
| <img src="screenshots/15_cart.png" width="230"> | <img src="screenshots/13_favorites.png" width="230"> | <img src="screenshots/21_dark.png" width="230"> |

| Offline error + Retry | Landscape |
|:---:|:---:|
| <img src="screenshots/30_error.png" width="230"> | <img src="screenshots/31_landscape.png" width="400"> |

| Registration Empty |                  Passwords don't match                  |                          Role                           |           Terms and Conditions aren't checked           |
|:---:|:-------------------------------------------------------:|:-------------------------------------------------------:|:-------------------------------------------------------:|
| <img src="screenshots/02_registration.png" width="230"> | <img src="screenshots/03_registration.png" width="230"> | <img src="screenshots/04_registration.png" width="230"> | <img src="screenshots/05_registration.png" width="230"> |

|           Adding to favorites            |          images on detail page           |               No favorites               |
|:----------------------------------------:|:----------------------------------------:|:----------------------------------------:|
| <img src="screenshots/09_favorites.png" width="230"> | <img src="screenshots/11_product.png" width="230"> | <img src="screenshots/14_favorites.png" width="230"> |

|          Adding to cart from Details page          |          Adding to cart from Menu page          |           More than one items            |               Order placed               |
|:--------------------------------------------------:|:-----------------------------------------------:|:----------------------------------------:|:----------------------------------------:|
| <img src="screenshots/10_product.png" width="230"> | <img src="screenshots/12_menu.png" width="230"> | <img src="screenshots/16_cart.png" width="230"> | <img src="screenshots/17_cart.png" width="230"> |

|            Dark mode Profile             |              Dark mode menu              |            Dark mode details             |              Dark mode cart              |
|:----------------------------------------:|:----------------------------------------:|:----------------------------------------:|:----------------------------------------:|
| <img src="screenshots/21_dark.png" width="230"> | <img src="screenshots/22_dark.png" width="230"> | <img src="screenshots/23_dark.png" width="230"> | <img src="screenshots/27_dark.png" width="230"> |

## Features

### Screens & navigation
- **4 connected screens:** Registration → Home (Menu / Favorites / Profile tabs) → Product details → Cart
- Navigation with `Navigator` (`push`, `pushReplacement`, `pushAndRemoveUntil` on log out)
- **Hero animation:** the product photo flies from the menu list into the details screen (`Hero(tag: 'product_image_${product.id}')`)
- **Photo carousel:** swipeable `PageView.builder` with a `1 / 3` page counter and animated dot indicators
- **Pull-to-refresh** on the menu (`RefreshIndicator`)
- **Share sheet:** a bottom sheet that shows the product link `narxoz://store/product/{id}` with a copy button
- **Responsive layout:** no `RenderFlex` overflow on small phones, large screens or in landscape

### Networking (live REST API)
- The menu is loaded with `http.get()` from Narxpresso's own cloud REST API (MockAPI.io)
- 10-second timeout and `try-catch` for timeouts, no internet and broken data
- HTTP status handling: `200 OK`, `404 Not Found`, `5xx` server errors
- **3 UI states:** loading spinner → menu feed → offline/error screen with a **Retry Connection** button (works without restarting the app)
- **Type-safe parsing:** `Product.fromJson` with null-safe fallbacks and `(json['price'] as num).toDouble()`, so prices sent as `1200` (int) and `1350.5` (double) both work

### Global state management (flutter_bloc)
- `CartBloc`: event-driven cart (`AddProductEvent`, `RemoveProductEvent`, `ClearCartEvent`) with quantities and a live total in ₸
- `FavoritesCubit`: bookmarked items, shared by the details screen and the Favorites tab
- `ThemeCubit`: light / dark mode
- **Real-time multi-screen sync:** the same live cart badge sits on the Menu and the Details screen, so adding an item anywhere updates it everywhere
- Correct consumption syntax: `context.watch<T>()` inside `build()` (subscribes and rebuilds), `context.read<T>()` inside click handlers (sends an event once)
- Immutable states with `Equatable`

### Local storage & offline persistence
- **Dark mode is loaded before `runApp()`**, so the app opens in the saved theme with no white flash
- Cart is saved to disk as JSON (`toJson()` → `jsonEncode()` → `SharedPreferences`) and restored with `jsonDecode()` → `fromJson()`
- Favorites are saved as a list of ids
- Saving happens **immediately after every change** (in the blocs' `onChange`), so everything survives the **"Kill App & Restart"** test

## Tech stack


- Framework - Flutter (Material 3)
- Language - Dart, sound null safety
- State management - [`flutter_bloc`](https://pub.dev/packages/flutter_bloc), [`equatable`](https://pub.dev/packages/equatable) |
- Networking - [`http`](https://pub.dev/packages/http)
- Local storage - [`shared_preferences`](https://pub.dev/packages/shared_preferences)
- Backend - REST API on [MockAPI.io](https://mockapi.io)

---

## Architecture

The project is split into layers, and each folder has one job:

```
lib/
├── main.dart                     # loads saved data, then runApp() with the providers
├── models/                       # what the data IS
│   ├── product.dart              #   Product + type-safe fromJson / toJson
│   └── cart_item.dart            #   product + quantity
├── services/                     # talking to the outside world
│   ├── api_service.dart          #   REST API: http.get, timeout, status codes
│   └── storage_service.dart      #   SharedPreferences: theme, cart, favorites
├── blocs/                        # global state (the BLoC version of providers/)
│   ├── cart/                     #   CartBloc + events + state
│   ├── favorites/                #   FavoritesCubit
│   └── theme/                    #   ThemeCubit
├── screens/                      # full pages
│   ├── registration_screen.dart
│   ├── home_screen.dart          #   tabs: Menu / Favorites / Profile
│   ├── product_feed_view.dart    #   loading / success / error states
│   ├── product_detail_screen.dart
│   └── cart_screen.dart
└── widgets/                      # small reusable pieces
    ├── cart_badge_button.dart    #   live cart counter (context.watch)
    ├── category_badge.dart
    └── product_image.dart        #   network image with loading + error fallback
```

**How the data flows:**

```
 REST API ──http.get──► ApiService ──fromJson──► List<Product> ──► Menu screen
                                                                     │ tap "Add"
                                                                     ▼
 Cart badge / Cart screen ◄── new CartState ◄── CartBloc ◄── AddProductEvent
                                                    │
                                                    └── onChange ──► jsonEncode ──► disk
```

The `MultiBlocProvider` sits **above** `MaterialApp`. Because `MaterialApp` contains the `Navigator`, every screen is below the providers and shares the **same** bloc instances. That is what keeps the cart badge in sync across screens.

---

## REST API

**Endpoint:** `GET https://6b24c1ac2182f670b7834034.mockapi.io/api/v1/coffees`

Example item:
```json
{
  "id": "1",
  "name": "Latte",
  "category": "Milk Coffee",
  "description": "Smooth espresso with plenty of steamed milk and a thin layer of foam.",
  "price": 1200,
  "rating": 4.5,
  "reviewCount": 128,
  "image": "https://raw.githubusercontent.com/ElinaAkhmetshina/Narxpresso-Coffee-Shop-Final-project/main/assets/latte_img.jpg"
}
```

The menu has 13 items across Milk Coffee, Black Coffee, Matcha, Cold Drinks, Dessert, Bakery and Food. The product photos are stored in this repository's `assets/` folder and served through their raw GitHub links.

---