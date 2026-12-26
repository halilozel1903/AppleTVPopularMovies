# Apple TV Popular Movies

[![CI](https://github.com/halilozel1903/AppleTVPopularMovies/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/AppleTVPopularMovies/actions/workflows/ci.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![UIKit](https://img.shields.io/badge/UI-UIKit-0A84FF)
![tvOS 18+](https://img.shields.io/badge/tvOS-18%2B-000000?logo=apple&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Browse the movies of [TMDb](https://www.themoviedb.org/) on your Apple TV: popular, top rated, now playing and upcoming.

## Features

- Four rails of posters. The movie in focus fills the top of the screen with its backdrop, year, rating and story.
- A page for each movie with the director, the cast with photos, and similar movies to continue with.
- Cards grow and get a ring when they have the focus, and the rails remember where you were.
- Clear screens for loading, for an empty answer, for no connection and for a missing key, with a button to try again.
- VoiceOver labels for posters and people.
- UIKit in code: no storyboards and no packages.

## Run it

You need Xcode 16 or later and a free TMDb key.

1. Create a key at [themoviedb.org/settings/api](https://www.themoviedb.org/settings/api).
2. Create the file `Secrets.xcconfig` next to `Config.xcconfig`, with this line:

   ```
   TMDB_API_KEY = your key
   ```

3. Open `AppleTVMovieApp.xcodeproj`, choose an Apple TV simulator and press Run.

Git ignores `Secrets.xcconfig`, so your key stays on your Mac. Without a key, the app starts and tells you what is missing:

| The first start, before you add a key |
| :---: |
| <img src="docs/screenshots/add-key.png" width="220" alt="The first start, before you add a key"> |

## How it is built

| Part | What is in it |
|---|---|
| [`MovieService.swift`](AppleTVMovieApp/MovieService.swift) | The TMDb client, with `async`/`await` |
| [`Movie.swift`](AppleTVMovieApp/Movie.swift) | Movies, cast, crew and the addresses of the images |
| [`ViewController.swift`](AppleTVMovieApp/ViewController.swift) | The rails, with a compositional layout and a diffable data source |
| [`MovieDetailViewController.swift`](AppleTVMovieApp/MovieDetailViewController.swift) | The page of a movie. It loads the details, the credits and similar movies at the same time |
| [`ImageLoader.swift`](AppleTVMovieApp/ImageLoader.swift) | Images with a memory cache, decoded off the main thread |
| [`StatusPanel.swift`](AppleTVMovieApp/StatusPanel.swift) | Loading, empty and error screens |
| [`Tests`](Tests/TMDbTests.swift) | Tests of the client and the models |
| [`.github/ui-tests`](.github/ui-tests/Tests) | Tests that use the app with a remote in the simulator |

The client and the models don't import UIKit, so their tests also run on Linux:

```bash
swift test
```

CI builds the app without a key. With a repository secret named `TMDB_API_KEY`, it also browses the live catalog.

## Contributing

Issues and pull requests are welcome.

If this project helps you, you can [buy me a coffee](https://www.buymeacoffee.com/halilozel1903).

## License

The code is available under the [MIT License](LICENSE).

This product uses the TMDb API but is not endorsed or certified by TMDb. The movie data and the images come from TMDb.
