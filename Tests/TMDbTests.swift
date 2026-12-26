import Foundation
import Testing
@testable import TMDbClient
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Answers the requests of the tests without a network.
private final class StubServer: URLProtocol {
    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        guard let url = request.url else { return }
        let status = url.path.hasSuffix("/404") ? 404 : 200
        // The answer has the query as the title, so that the tests can read it.
        let body = url.path.hasSuffix("/popular")
            ? #"{"results": [{"id": 1, "title": "\#(url.query ?? "")"}]}"#
            : #"{"unexpected": true}"#
        if let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil) {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}

@Suite("Client")
struct MovieServiceTests {
    private func service(key: String) -> MovieService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubServer.self]
        return MovieService(session: URLSession(configuration: configuration), apiKey: key)
    }

    @Test func sendsTheKeyWithoutSpaces() async throws {
        let movie = try #require(try await service(key: " abc\n").movies(in: .popular).first)
        #expect(movie.title.contains("api_key=abc&"))
    }

    @Test func doesNotAskWithoutAKey() async {
        await #expect { try await service(key: " ").movies(in: .popular) } throws: { error in
            if case MovieServiceError.missingAPIKey = error { true } else { false }
        }
    }

    @Test func reportsTheStatusOfTheServer() async {
        await #expect { try await service(key: "abc").movieDetails(id: 404) } throws: { error in
            if case MovieServiceError.server(statusCode: 404) = error { true } else { false }
        }
    }

    @Test func reportsAnAnswerItCannotRead() async {
        await #expect { try await service(key: "abc").movieDetails(id: 5) } throws: { error in
            if case MovieServiceError.invalidResponse = error { true } else { false }
        }
    }
}

@Suite("Movies and credits")
struct MovieTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(type, from: Data(json.utf8))
    }

    @Test func readsAMovie() throws {
        let movie = try decode(Movie.self, """
        {"id": 603, "title": "The Matrix", "overview": " ", "poster_path": "/a.jpg", "backdrop_path": null,
         "release_date": "1999-03-31", "vote_average": 8.24}
        """)
        #expect(movie.releaseYear == "1999")
        #expect(movie.ratingText == "★ 8.2")
        #expect(movie.overviewText == "No overview available.")
        #expect(movie.posterURL?.absoluteString == "https://image.tmdb.org/t/p/w780/a.jpg")
        #expect(movie.backdropURL == nil)
    }

    @Test(arguments: ["", "soon", "20"])
    func aMovieCanHaveNoYear(date: String) throws {
        #expect(try decode(Movie.self, #"{"id": 1, "title": "A", "release_date": "\#(date)"}"#).releaseYear == nil)
    }

    @Test func aMovieWithoutVotesHasNoRating() throws {
        #expect(try decode(Movie.self, #"{"id": 1, "title": "A", "vote_average": 0}"#).ratingText == nil)
    }

    @Test func namesEveryDirectorOnce() throws {
        let credits = try decode(MovieCredits.self, """
        {"cast": [], "crew": [{"id": 1, "name": "Lana Wachowski", "job": "Director"}, {"id": 1, "name": "Lana Wachowski", "job": "Director"},
         {"id": 2, "name": "Lilly Wachowski", "job": "Director"}, {"id": 3, "name": "Joel Silver", "job": "Producer"}]}
        """)
        #expect(credits.directorLine == "Directed by Lana Wachowski, Lilly Wachowski")
    }

    @Test func castFollowsTheBilling() throws {
        let people = (1...30).reversed().map { #"{"id": \#($0), "name": "Actor \#($0)", "order": \#($0)}"# }.joined(separator: ",")
        let credits = try decode(MovieCredits.self, #"{"cast": [\#(people)], "crew": []}"#)
        #expect(credits.billedCast.map(\.id) == Array(1...18))
    }
}
