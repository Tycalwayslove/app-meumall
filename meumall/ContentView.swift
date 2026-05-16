//
//  ContentView.swift
//  meumall
//
//  Created by tangyouchao on 15/5/2026.
//

import Foundation
import WebKit
import SwiftUI

struct ContentView: View {
    @State private var selectedTab: HybridTab = .home
    @StateObject private var manifestStore = HybridManifestStore()

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(HybridTab.visibleTabs) { tab in
                Group {
                    if selectedTab == tab {
                        HybridWebView(url: manifestStore.url(for: tab))
                    } else {
                        Color.clear
                    }
                }
                    .ignoresSafeArea(.container, edges: .top)
                    .tabItem {
                        Label(tab.title, systemImage: tab.systemImage)
                    }
                    .tag(tab)
                    .accessibilityIdentifier("hybrid-tab-\(tab.rawValue)")
            }
        }
        .overlay(alignment: .topTrailing) {
            ManifestDebugOverlay(store: manifestStore)
                .padding(.top, 8)
                .padding(.trailing, 8)
        }
        .task {
            await manifestStore.load()
        }
    }
}

private struct ManifestDebugOverlay: View {
    @ObservedObject var store: HybridManifestStore

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            Text(store.manifest.stableVersion)
                .font(.caption2.weight(.bold))
                .lineLimit(1)

            Button {
                Task {
                    await store.load()
                }
            } label: {
                Text("刷新配置")
                    .font(.caption2.weight(.semibold))
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.mini)
        }
        .padding(8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityIdentifier("manifest-debug-overlay")
    }
}

#if os(iOS) || os(visionOS)
struct HybridWebView: UIViewRepresentable {
    let url: URL

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
#if os(iOS)
        configuration.allowsInlineMediaPlayback = true
#endif

        let webView = WKWebView(frame: .zero, configuration: configuration)
#if os(iOS)
        webView.allowsBackForwardNavigationGestures = true
#endif
        webView.navigationDelegate = context.coordinator
        load(url, in: webView, coordinator: context.coordinator)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedURL != url else {
            return
        }

        load(url, in: webView, coordinator: context.coordinator)
    }

    private func load(_ url: URL, in webView: WKWebView, coordinator: Coordinator) {
        coordinator.loadedURL = url
        coordinator.didReloadAfterTermination = false
        webView.load(URLRequest(url: url))
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var loadedURL: URL?
        var didReloadAfterTermination = false

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("HybridWebView navigation failed: \(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("HybridWebView provisional navigation failed: \(error.localizedDescription)")
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            guard !didReloadAfterTermination else {
                return
            }

            didReloadAfterTermination = true
            webView.reload()
        }
    }
}
#elseif os(macOS)
struct HybridWebView: NSViewRepresentable {
    let url: URL

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        load(url, in: webView, coordinator: context.coordinator)
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedURL != url else {
            return
        }

        load(url, in: webView, coordinator: context.coordinator)
    }

    private func load(_ url: URL, in webView: WKWebView, coordinator: Coordinator) {
        coordinator.loadedURL = url
        coordinator.didReloadAfterTermination = false
        webView.load(URLRequest(url: url))
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var loadedURL: URL?
        var didReloadAfterTermination = false

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("HybridWebView navigation failed: \(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("HybridWebView provisional navigation failed: \(error.localizedDescription)")
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            guard !didReloadAfterTermination else {
                return
            }

            didReloadAfterTermination = true
            webView.reload()
        }
    }
}
#endif

#Preview {
    ContentView()
}
