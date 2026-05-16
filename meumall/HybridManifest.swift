//
//  HybridManifest.swift
//  meumall
//
//  Created by Codex on 16/5/2026.
//

import Combine
import Foundation

struct HybridManifest: Decodable, Equatable {
    let schemaVersion: String
    let appId: String
    let configVersion: String
    let environment: String
    let stableVersion: String
    let grayVersion: String?
    let rollbackVersion: String
    let assets: HybridManifestAssets
    let routes: [String: HybridRouteConfig]
    let remoteConfig: HybridRemoteConfig

    func url(for route: HybridRoute) -> URL {
        url(forPath: route.path) ?? Self.localDevelopment.url(forPath: route.path)!
    }

    func url(forPath routeKey: String) -> URL? {
        let routePath = routes[routeKey]?.path ?? routeKey
        return Self.joinURL(
            serviceBaseUrl: assets.serviceBaseUrl,
            basePath: assets.basePath,
            routePath: routePath
        )
    }

    static func joinURL(serviceBaseUrl: String, basePath: String, routePath: String) -> URL? {
        guard var components = URLComponents(string: serviceBaseUrl) else {
            return nil
        }

        let base = basePath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let route = routePath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let joinedPath: String
        if base.isEmpty && route.isEmpty {
            joinedPath = "/"
        } else if route.isEmpty {
            joinedPath = "/\(base)/"
        } else if base.isEmpty {
            joinedPath = "/\(route)"
        } else {
            joinedPath = "/\(base)/\(route)"
        }

        components.path = joinedPath
        return components.url
    }
}

struct HybridManifestAssets: Decodable, Equatable {
    let serviceBaseUrl: String
    let basePath: String
    let staticAssetPath: String
    let healthCheckPath: String
}

struct HybridRouteConfig: Decodable, Equatable {
    let delivery: String
    let path: String
    let minAppVersion: String?
    let requiredBridgeMethods: [String]?
}

struct HybridRemoteConfig: Decodable, Equatable {
    let appConfigUrl: String
    let themeConfigUrl: String?
}

extension HybridManifest {
    static let localDevelopment = HybridManifest(
        schemaVersion: "1.0.0",
        appId: "hybrid-h5",
        configVersion: "local-development",
        environment: "local",
        stableVersion: "local-development",
        grayVersion: nil,
        rollbackVersion: "local-development",
        assets: HybridManifestAssets(
            serviceBaseUrl: "http://127.0.0.1:3109",
            basePath: "/hybird",
            staticAssetPath: "/_next/static",
            healthCheckPath: "/api/health"
        ),
        routes: [
            "/": HybridRouteConfig(
                delivery: "remote",
                path: "/",
                minAppVersion: "0.0.0",
                requiredBridgeMethods: []
            ),
            "/category": HybridRouteConfig(
                delivery: "remote",
                path: "/category",
                minAppVersion: "0.0.0",
                requiredBridgeMethods: []
            ),
            "/cart": HybridRouteConfig(
                delivery: "remote",
                path: "/cart",
                minAppVersion: "0.0.0",
                requiredBridgeMethods: []
            ),
            "/profile": HybridRouteConfig(
                delivery: "remote",
                path: "/profile",
                minAppVersion: "0.0.0",
                requiredBridgeMethods: []
            ),
            "/product/p-1001": HybridRouteConfig(
                delivery: "remote",
                path: "/product/p-1001",
                minAppVersion: "0.0.0",
                requiredBridgeMethods: []
            )
        ],
        remoteConfig: HybridRemoteConfig(
            appConfigUrl: "/config/app-config.json",
            themeConfigUrl: nil
        )
    )
}

struct HybridManifestClient {
    enum ManifestError: Error, LocalizedError {
        case invalidStatusCode(Int)

        var errorDescription: String? {
            switch self {
            case .invalidStatusCode(let statusCode):
                return "Manifest request failed with status code \(statusCode)."
            }
        }
    }

    let manifestURL: URL
    var session: URLSession = .shared

    init(manifestURL: URL = HybridManifestClient.defaultManifestURL()) {
        self.manifestURL = manifestURL
    }

    func fetch() async throws -> HybridManifest {
        let (data, response) = try await session.data(from: manifestURL)
        if let httpResponse = response as? HTTPURLResponse,
           !(200..<300).contains(httpResponse.statusCode) {
            throw ManifestError.invalidStatusCode(httpResponse.statusCode)
        }

        return try JSONDecoder().decode(HybridManifest.self, from: data)
    }

    static func defaultManifestURL(bundle: Bundle = .main) -> URL {
        if let value = bundle.object(forInfoDictionaryKey: "HybridManifestURL") as? String,
           let url = URL(string: value) {
            return url
        }

        return URL(string: "http://127.0.0.1:4100/api/h5/manifest/active?environment=prod")!
    }
}

@MainActor
final class HybridManifestStore: ObservableObject {
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    @Published private(set) var manifest: HybridManifest
    @Published private(set) var state: LoadState = .idle

    private let client: HybridManifestClient

    init(
        client: HybridManifestClient = HybridManifestClient(),
        fallback: HybridManifest = .localDevelopment
    ) {
        self.client = client
        manifest = fallback
    }

    func load() async {
        state = .loading

        do {
            manifest = try await client.fetch()
            state = .loaded
            print("Hybrid manifest loaded: \(manifest.configVersion)")
        } catch {
            state = .failed(error.localizedDescription)
            print("Hybrid manifest load failed, using local fallback: \(error.localizedDescription)")
        }
    }

    func url(for tab: HybridTab) -> URL {
        manifest.url(for: tab.route)
    }
}
