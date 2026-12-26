// swift-tools-version: 6.0
// The app is built by AppleTVMovieApp.xcodeproj. This package runs the tests of the TMDb client on any machine: swift test
import PackageDescription

let package = Package(
    name: "TMDbClient",
    platforms: [.macOS(.v15), .tvOS(.v18)],
    targets: [
        .target(
            name: "TMDbClient",
            path: "AppleTVMovieApp",
            exclude: [
                "AppDelegate.swift",
                "Assets.xcassets",
                "CastMemberCell.swift",
                "ImageLoader.swift",
                "Info.plist",
                "MetadataChip.swift",
                "MovieCell.swift",
                "MovieDetailViewController.swift",
                "MovieInfoCell.swift",
                "RailHeaderView.swift",
                "SceneDelegate.swift",
                "StatusPanel.swift",
                "Theme.swift",
                "ViewController.swift",
            ],
            sources: ["Movie.swift", "MovieService.swift"]
        ),
        .testTarget(name: "TMDbClientTests", dependencies: ["TMDbClient"], path: "Tests"),
    ]
)
