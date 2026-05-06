# ImagesList

An iOS app for browsing photos from the [Picsum Photos API](https://picsum.photos).
Implemented in two variants on separate branches — UIKit and SwiftUI.

---

## Branches

| Branch | UI Framework | Minimum iOS |
|---|---|---|
| `UIKit` | UIKit + Combine | iOS 16.0 |
| `SwiftUI` | SwiftUI + `@Observable` | iOS 17.0 |

---

## Screens

### Main Screen

- **Carousel** — horizontal scroll of photo pages. 16pt horizontal margins, rounded corners, page control with grey inactive dots.
- **Search bar** — sticks to the top of the screen when scrolling. Filters the list by author name with a 300ms debounce.
- **Photo list** — displays photos from the currently selected carousel page. Updates with animation when the page changes.
- **FAB button** — opens the statistics screen as a bottom sheet.
- **Loading indicator** — shown while an API request is in progress.

### Statistics Screen

A bottom sheet showing information about the current page: page number, photo count, and top 3 most frequent letters across all author names.

---

## Architecture

Both branches follow the **MVVM + Router** pattern with a layered structure:

### UIKit branch

```
Scenes/
  ImagesList/
    ImagesViewModel         — business logic, Combine bindings, private Subjects + public intent methods, delegates navigation to router
    ImagesViewController    — UI layer, converts Data → UIImage
    ImagesRouter            — navigation: holds UINavigationController, delegates to StatisticsAssembly
    ImagesAssembly          — wires ViewModel, Router, ViewController → returns UINavigationController
    Views/                  — reusable cells (CarouselCell, ImageCell)
    Models/ImageItem        — data model
  Statistics/
    StatisticsViewModel     — topCharacters algorithm (O(N + K log K))
    StatisticsViewController — UI layer
    StatisticsAssembly      — creates StatisticsViewController with sheet configuration
Services/
  ImageService              — Picsum API client
  ImageLoader               — image loading and caching (returns Data, validates HTTP status)
  ServiceError              — typed network errors
```

### SwiftUI branch

```
Scenes/
  ImagesList/
    ImagesViewModel         — @Observable, ViewState struct, @ObservationIgnored for non-UI deps
    ImagesView              — SwiftUI view
    ImagesRouter            — navigation: holds UINavigationController, presents StatisticsView via UIHostingController
    ImagesAssembly          — wires ViewModel, Router, UIHostingController → returns UINavigationController
    Views/                  — reusable components (CarouselItemView, ImageRowView)
    Models/ImageItem        — data model
  Statistics/
    StatisticsViewModel     — topCharacters algorithm (O(N + K log K)), Identifiable
    StatisticsView          — SwiftUI view
Services/
  ImageService              — Picsum API client
  ImageLoader               — image loading and caching
  ServiceError              — typed network errors
```

### Navigation (both branches)

`ImagesViewModel` holds a reference to `ImagesRouterProtocol` and calls `router?.showStatistics(...)` when the FAB is tapped. `ImagesRouter`
owns a `weak var navigationController: UINavigationController?` and is responsible for all screen transitions. The ViewController/View has
no navigation logic.

---

## Service Layer (shared between both branches)

### `ImageService`
Fetches photo pages from `https://picsum.photos/v2/list`. Supports `URLSession` injection for testing.

```
GET /v2/list?page=1&limit=10
```

### `ServiceError`
Typed error enum:
- `.badURL` — failed to construct a valid URL
- `.httpError(statusCode:)` — server returned a non-2xx status
- `.decodingError(_:)` — JSON decoding failed

---

## Tests

**22 tests, all passing.**

### `ImageServiceTests` — networking layer

| Test | What it verifies |
|---|---|
| `fetchPageSuccess` | A 200 response with valid JSON is decoded into `[ImageItem]` |
| `fetchPageHTTPError` | A 404 response throws `ServiceError` |
| `fetchPageServerError` | A 500 response throws `ServiceError` |
| `fetchPageDecodingError` | Invalid JSON throws `ServiceError` |

Uses `MockURLProtocol` — a `URLProtocol` subclass that intercepts requests without making real network calls.

### `ImagesViewModelTests` — business logic

| Test | What it verifies |
|---|---|
| `initialStateEmpty` | State is empty before any load |
| `loadsTwoPages` | `loadInitialPageIfNeeded` loads 2 pages |
| `loadInitialIdempotent` | A second call does not add more pages |
| `searchFilters` | Search filters photos by author name |
| `searchCaseInsensitive` | Search is case-insensitive |
| `emptySearchShowsAll` | Clearing the query restores all photos |
| `selectCarouselPageSwitchesPhotos` | Selecting a carousel page updates `tablePhotos` |
| `maxPagesLimitsPagination` | Page count never exceeds `maxPagesCount` |
| `loadErrorOnFailure` | A service failure sets `loadError` |
| `retryClearsErrorAndReloads` | Retry clears the error and reloads data |

### `StatisticsViewModelTests` — topCharacters algorithm

| Test | What it verifies |
|---|---|
| `emptyPhotos` | Empty photo list returns empty result |
| `singleAuthor` | Correct top character and frequency |
| `caseInsensitive` | `A` and `a` are counted as the same letter |
| `ignoresNonLetters` | Digits, spaces, punctuation are skipped |
| `multipleAuthors` | Frequencies are aggregated across all authors |
| `countLimitsResults` | `count` parameter caps result size |
| `countLargerThanAlphabet` | Returns all letters when `count` exceeds distinct letters |
| `sortedDescending` | Results are ordered by descending frequency |
| `pageNumberStored` | `pageNumber` is stored correctly |
| `photosStored` | `photos` are stored correctly |

---

## Known technical debt

### Magic numbers
Due to limited time, layout constants and numeric values (font sizes, spacing, thumbnail dimensions, page limits, debounce intervals, etc.)
are used inline instead of being extracted into named constants or a dedicated configuration file.

### Localization
Due to limited time, all user-facing strings are written as string literals directly in the source code rather than using
`NSLocalizedString` / `String(localized:)` with a `.strings` / `.xcstrings` catalogue.

---

## Requirements

- Xcode 16+
- iOS 16.0+ (UIKit branch) / iOS 17.0+ (SwiftUI branch)
- Internet connection (Picsum Photos API)
