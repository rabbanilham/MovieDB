# MovieDB 🎬

A modern, production-ready iOS application built with **Swift**, **UIKit (100% Programmatic UI)**, and the **VIPER Architecture**. The application connects to **The Movie Database (TMDB) API** to discover movies, browse genres, search titles, read detailed reviews, and watch trailers in-app.

---

## 📱 Features

- **Genre Explorer**: Browse all official TMDB movie genres with standard table view styling and smooth navigation.
- **Movie Discovery & Endless Scrolling**: Discover movies per genre with pagination, year badges, and rating indicators.
- **Search Movies**: Real-time debounce search for movie titles with pagination support and empty/error states.
- **Rich Movie Detail Page**:
  - Hero backdrop image with dynamic gradient fade.
  - Centered movie poster, title, tagline, and metadata (Rating, Release Year, Runtime).
  - Horizontally scrollable genre tag pills.
  - **Trailers & Videos Carousel**: Horizontal preview cards for trailers, clips, and featurettes with thumbnail, duration badge, and video title.
  - **Movie Information Table**: Clean, borderless table view displaying status, release date, original language, budget, and box office revenue.
  - **Reviews Section**: Previews the first 3 community reviews with expandable/collapsible text (`Show More` / `Show Less`), plus a CTA button to navigate to the full review list.
- **Full Review List**: Dedicated paginated review list featuring expandable author reviews.
- **In-App Video & Trailer Player**:
  - Embedded YouTube video player using `WKWebView` with privacy-enhanced `youtube-nocookie.com`.
  - Configured with strict origin headers to prevent YouTube embed error `152-4`.
  - External launch button to open videos directly in the YouTube app or Safari.
- **In-App Network Debugger (`#if DEBUG`)**:
  - Floating, draggable chip overlay with a dynamic count badge that updates in real time.
  - Pass-through window architecture allowing touch interactions to seamlessly reach the underlying UI.
  - Detailed HTTP request/response inspector with status codes, headers, response duration, formatted JSON viewer, clipboard copy, and cURL command exporter.
  - WebSocket session and message logs.

---

## 🏗 Architecture & Design Patterns

The project follows the **VIPER** (View, Interactor, Presenter, Entity, Router) architectural pattern for clear separation of concerns, testability, and scalability.

```
                  ┌──────────────┐
                  │     View     │ ◄─── Protocol (GenreListViewProtocol)
                  └──────┬───────┘
                         │ User Actions
                         ▼
┌──────────────┐  didFetch  ┌──────────────┐   Navigate   ┌──────────────┐
│  Interactor  ├───────────►│  Presenter   ├─────────────►│    Router    │
└──────┬───────┘            └──────────────┘              └──────────────┘
       │ Network Fetch
       ▼
┌──────────────┐
│NetworkManager│
└──────────────┘
```

- **View**: Passive UIKit view controllers and custom components (`UIView`). 100% programmatic layouts using **SnapKit** (no Storyboards or XIBs).
- **Interactor**: Encapsulates business logic and API communication (`NetworkProtocol`).
- **Presenter**: Coordinates UI events from the View, triggers Interactor actions, and transforms data models for display.
- **Entity**: Plain Swift `Decodable` data models representing TMDB payloads.
- **Router**: Handles screen transitions, module instantiation, and dependency injection.

---

## 🛠 Tech Stack & Dependencies

- **Language**: Swift 6 (Concurrency / `async/await`)
- **UI Framework**: UIKit (Programmatic UI)
- **Auto Layout**: [SnapKit](https://github.com/SnapKit/SnapKit) (~6.0)
- **Image Caching**: [Kingfisher](https://github.com/onevcat/Kingfisher) (~8.13)
- **Networking**: Native `URLSession` with custom endpoint routing and async/await
- **Web & Media**: WebKit (`WKWebView`)
- **Unit Testing**: XCTest

---

## 📁 Project Structure

```
moviedb/
├── App/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   └── Assets.xcassets
├── Core/
│   ├── Config/
│   │   └── AppConfig.swift
│   └── Network/
│       ├── Endpoint.swift
│       ├── NetworkManager.swift
│       ├── NetworkProtocol.swift
│       ├── ServiceErrors.swift
│       └── Debugger/
│           ├── FloatingNetworkDebugChip.swift
│           ├── NetworkDebugger.swift
│           ├── NetworkDebuggerPresenter.swift
│           ├── NetworkDebuggerStore.swift
│           ├── NetworkDebuggerViewController.swift
│           ├── HTTPRequestDetailViewController.swift
│           ├── WebSocketDetailViewController.swift
│           └── NetworkDebugCells.swift
├── Data/
│   └── Entities/
│       ├── MovieEntity.swift
│       ├── MovieDetailEntity.swift
│       ├── GenreEntity.swift
│       ├── ReviewEntity.swift
│       └── VideoEntity.swift
├── Extension/
│   ├── UIView+Extension.swift
│   └── UIStackView+Extension.swift
├── Presentation/
│   ├── Components/
│   │   ├── MovieCardCell.swift
│   │   ├── RatingBadgeView.swift
│   │   ├── ReviewCardCell.swift
│   │   └── StateView.swift
│   └── Pages/
│       ├── Main/
│       │   └── MainTabBarController.swift
│       ├── GenreList/
│       ├── MovieDiscover/
│       ├── Search/
│       ├── MovieDetail/
│       ├── MovieReviews/
│       └── TrailerPlayer/
└── moviedbTests/
    ├── EndpointTests.swift
    ├── EntityTests.swift
    ├── GenreListTests.swift
    ├── MovieDetailTests.swift
    ├── MovieDiscoverTests.swift
    ├── MovieReviewsTests.swift
    ├── NetworkDebuggerTests.swift
    ├── RatingBadgeTests.swift
    ├── SearchTests.swift
    └── TrailerPlayerTests.swift
```

---

## 🚀 Getting Started

### Prerequisites

- macOS Sonoma or later
- Xcode 16.0 or later
- iOS 16.0+ Deployment Target
- CocoaPods / SPM: Dependencies are managed via Swift Package Manager (automatically resolved by Xcode).

### Installation & Run

1. Clone the repository:
   ```bash
   git clone https://github.com/rabbanilham/MovieDB.git
   cd MovieDB
   ```

2. Open the project in Xcode:
   ```bash
   open moviedb.xcodeproj
   ```

3. Select an iOS Simulator (e.g. iPhone 16 / iPhone 18 Pro) and press **Cmd + R** to build and run.

---

## 🧪 Running Unit Tests

Run the complete test suite from terminal:

```bash
xcodebuild test \
  -project moviedb.xcodeproj \
  -scheme moviedb \
  -destination "platform=iOS Simulator,name=iPhone 16 Pro" \
  -only-testing:moviedbTests \
  CODE_SIGNING_ALLOWED=NO
```

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
