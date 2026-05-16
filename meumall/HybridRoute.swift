//
//  HybridRoute.swift
//  meumall
//
//  Created by Codex on 15/5/2026.
//

import Foundation

struct HybridRoute: Equatable {
    let path: String
}

extension HybridRoute {
    static let productDetail = HybridRoute(path: "/product/p-1001")
}

enum HybridTab: String, CaseIterable, Identifiable {
    case home
    case category
    case cart
    case profile

    var id: Self { self }

    static let visibleTabs: [HybridTab] = [.home, .category, .cart, .profile]

    var title: String {
        switch self {
        case .home:
            return "首页"
        case .category:
            return "分类"
        case .cart:
            return "购物车"
        case .profile:
            return "我的"
        }
    }

    var path: String {
        switch self {
        case .home:
            return "/"
        case .category:
            return "/category"
        case .cart:
            return "/cart"
        case .profile:
            return "/profile"
        }
    }

    var systemImage: String {
        switch self {
        case .home:
            return "house"
        case .category:
            return "square.grid.2x2"
        case .cart:
            return "cart"
        case .profile:
            return "person"
        }
    }

    var route: HybridRoute {
        HybridRoute(path: path)
    }
}
