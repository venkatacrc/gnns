import AppKit
import UniformTypeIdentifiers
import WebKit

/// Owns the one WKWebView, keeps navigation inside the bundled course and hands external links
/// (paper citations, other apps) to the default browser or the app that owns the URL scheme.
@MainActor
final class CourseController: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
    let webView: WKWebView
    private let selfTest = SelfTest(arguments: CommandLine.arguments)
    /// Where a `simplepomo://` hand-off goes when the Simple Pomo Mac app isn't installed.
    private static let simplePomoWeb = "https://venkatacrc.github.io/simple_pomo/docs/"

    override init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // persistent: localStorage progress survives relaunches
        config.setURLSchemeHandler(BundleSchemeHandler(root: Self.webRoot()), forURLScheme: BundleSchemeHandler.scheme)
        selfTest.install(into: config.userContentController)
        webView = WKWebView(frame: .zero, configuration: config)
        super.init()
        config.userContentController.add(self, name: "gnnlab")
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.isInspectable = true // Safari ▸ Develop menu, handy when editing the course
        webView.load(URLRequest(url: BundleSchemeHandler.startURL))
    }

    func reload() { webView.reload() }
    func goBack() { if webView.canGoBack { webView.goBack() } }
    func goHome() { webView.load(URLRequest(url: BundleSchemeHandler.startURL)) }

    private func openExternal(_ url: URL) {
        if url.scheme == "simplepomo", NSWorkspace.shared.urlForApplication(toOpen: url) == nil {
            var web = URLComponents(string: Self.simplePomoWeb)
            web?.percentEncodedQuery = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedQuery
            if let fallback = web?.url { NSWorkspace.shared.open(fallback) }
            return
        }
        NSWorkspace.shared.open(url)
    }

    // MARK: WKNavigationDelegate

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url, url.scheme != BundleSchemeHandler.scheme else {
            decisionHandler(.allow)
            return
        }
        openExternal(url)
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        selfTest.run(in: webView)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        selfTest.fail("navigation failed: \(error.localizedDescription)")
    }

    // MARK: WKUIDelegate

    /// `target="_blank"` links (the Sources lists) would otherwise silently do nothing.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url { openExternal(url) }
        return nil
    }

    /// Without these, WKWebView makes `alert()` a no-op and `confirm()` always return false.
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor () -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.runModal()
        completionHandler()
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor (Bool) -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Cancel")
        completionHandler(alert.runModal() == .alertFirstButtonReturn)
    }

    /// `<input type="file">` (Import progress).
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor ([URL]?) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.json]
        completionHandler(panel.runModal() == .OK ? panel.urls : nil)
    }

    // MARK: WKScriptMessageHandler

    /// `{action: "export", name, text}` from Export progress: blob downloads don't work in WKWebView.
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], body["action"] as? String == "export",
              let text = body["text"] as? String else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = body["name"] as? String ?? "gnnlab-progress.json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try Data(text.utf8).write(to: url)
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    // MARK: Web root

    /// Inside GNNLab.app: Contents/Resources/web. During `swift run`: $GNNLAB_WEB_DIR or the repo's web/.
    private static func webRoot() -> URL {
        let candidates = [
            Bundle.main.resourceURL?.appendingPathComponent("web"),
            ProcessInfo.processInfo.environment["GNNLAB_WEB_DIR"].map { URL(fileURLWithPath: $0) },
            URL(fileURLWithPath: #filePath).deletingLastPathComponent()
                .appendingPathComponent("../../../web").standardizedFileURL,
        ]
        let fm = FileManager.default
        return candidates.compactMap { $0 }
            .first { fm.fileExists(atPath: $0.appendingPathComponent("index.html").path) }
            ?? candidates[0]!
    }
}
