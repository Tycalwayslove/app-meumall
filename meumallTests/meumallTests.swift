//
//  meumallTests.swift
//  meumallTests
//
//  Created by tangyouchao on 15/5/2026.
//

import Testing
@testable import meumall

struct meumallTests {

    @Test func visibleTabsResolveThroughManifest() async throws {
        let manifest = HybridManifest.localDevelopment

        #expect(HybridTab.visibleTabs.map(\.title) == ["首页", "分类", "购物车", "我的"])
        #expect(HybridTab.visibleTabs.map(\.path) == ["/", "/category", "/cart", "/profile"])
        #expect(HybridTab.visibleTabs.map { manifest.url(for: $0.route).absoluteString } == [
            "http://127.0.0.1:3109/hybird/",
            "http://127.0.0.1:3109/hybird/category",
            "http://127.0.0.1:3109/hybird/cart",
            "http://127.0.0.1:3109/hybird/profile"
        ])
        #expect(!HybridTab.visibleTabs.map(\.path).contains("/product/p-1001"))
        #expect(HybridRoute.productDetail.path == "/product/p-1001")
        #expect(manifest.url(for: HybridRoute.productDetail).absoluteString == "http://127.0.0.1:3109/hybird/product/p-1001")
    }

    @Test func decodesServerManifestShape() async throws {
        let data = """
        {
          "schemaVersion": "1.0.0",
          "appId": "hybrid-h5",
          "configVersion": "config-2026.05.16-001",
          "environment": "prod",
          "stableVersion": "2026.05.16-001",
          "rollbackVersion": "2026.05.15-001",
          "grayRules": {
            "percentage": 0,
            "salt": "prod",
            "includeUserIds": [],
            "excludeUserIds": []
          },
          "assets": {
            "serviceBaseUrl": "http://127.0.0.1:3109",
            "basePath": "/hybird",
            "staticAssetPath": "/_next/static",
            "healthCheckPath": "/api/health"
          },
          "routes": {
            "/": {
              "delivery": "remote",
              "path": "/",
              "minAppVersion": "0.0.0",
              "requiredBridgeMethods": []
            },
            "/category": {
              "delivery": "remote",
              "path": "/category",
              "minAppVersion": "0.0.0",
              "requiredBridgeMethods": []
            }
          },
          "remoteConfig": {
            "appConfigUrl": "/config/app-config.json"
          }
        }
        """.data(using: .utf8)!

        let manifest = try JSONDecoder().decode(HybridManifest.self, from: data)

        #expect(manifest.configVersion == "config-2026.05.16-001")
        #expect(manifest.url(forPath: "/category")?.absoluteString == "http://127.0.0.1:3109/hybird/category")
    }

}
