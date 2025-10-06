import UIKit
import WebKit

class ViewController: UIViewController, WKUIDelegate, WKScriptMessageHandler {

    var webView: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()

        // Configure WebView content controller
        let contentController = WKUserContentController()
        contentController.add(self, name: "loginHandler") // JS → Swift bridge

        let config = WKWebViewConfiguration()
        config.userContentController = contentController

        // Initialize WKWebView
        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.uiDelegate = self         // ✅ set the UIDelegate
        webView.navigationDelegate = nil  // optional if you want to handle nav events
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(webView)

        // Load local HTML
        if let htmlPath = Bundle.main.path(forResource: "login", ofType: "html") {
            let url = URL(fileURLWithPath: htmlPath)
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            print("❌ HTML file not found in bundle.")
        }
    }

    // MARK: - WKScriptMessageHandler
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "loginHandler", let credentials = message.body as? [String: String] {
            let username = credentials["username"] ?? ""
            let password = credentials["password"] ?? ""
            showAlert(username: username, password: password)
        }
    }

    // MARK: - WKUIDelegate
    // Handle JavaScript alert() calls
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: "Alert from WebView", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completionHandler()
        })
        present(alert, animated: true)
    }

    // Handle JavaScript confirm() calls
    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: "Confirm", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }

    // Example: show login data in an alert
    func showAlert(username: String, password: String) {
        let alert = UIAlertController(title: "Login Data",
                                      message: "Username: \(username)\nPassword: \(password)",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
