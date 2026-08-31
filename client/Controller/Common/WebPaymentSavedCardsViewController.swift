//
//  WebPaymentSavedCardsViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 06.09.2024.
//

import UIKit
import WebKit

class WebPaymentSavedCardsViewController: UIViewController, WKNavigationDelegate {

    var webView: WKWebView!
    var paymentUrl: String = ""
    var paymentSuccessUrl: String = ""
    var paymentFailureUrl: String = ""
    var preloader: UIActivityIndicatorView!
    var waitLabel: UILabel!
    
    var endPairCard: ((Bool) -> ())?

    init(paymentUrl: String, paymentSuccessUrl: String, paymentFailureUrl: String) {
        self.paymentUrl = paymentUrl
        self.paymentSuccessUrl = paymentSuccessUrl
        self.paymentFailureUrl = paymentFailureUrl
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Настройка preloader
        preloader = UIActivityIndicatorView()
        preloader.color = .gray
        preloader.hidesWhenStopped = true
        preloader.startAnimating()
        view.addSubview(preloader)
        preloader.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            preloader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            preloader.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        // Настройка waitLabel
        waitLabel = UILabel()
        waitLabel.text = setLocale(name: "WAIT")
        waitLabel.textColor = .appColorPurple
        waitLabel.textAlignment = .center
        view.addSubview(waitLabel)
        waitLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            waitLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            waitLabel.topAnchor.constraint(equalTo: preloader.bottomAnchor, constant: 10)
        ])

        // Настройка webView
        let webViewConfiguration = WKWebViewConfiguration()
        webView = WKWebView(frame: .zero, configuration: webViewConfiguration)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        // Загрузка URL
        if let url = URL(string: paymentUrl) {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }

    // WKNavigationDelegate methods

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        preloader.stopAnimating()
        waitLabel.isHidden = true
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showErrorAlert(message: "Error loading page: \(error.localizedDescription)")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        showErrorAlert(message: "Failed to load: \(error.localizedDescription)")
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        let scheme = url.scheme?.lowercased() ?? ""
        if scheme != "http" && scheme != "https" && scheme != "about" {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                // Приложение не установлено
            }
            decisionHandler(.cancel)
            return
        }

        let urlString = url.absoluteString
        if urlString.contains(paymentSuccessUrl) || urlString.contains("/success") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: {
                // TODO: handle payment success
                self.dismiss(animated: true)
                self.endPairCard?(true)
            })
        } else if urlString.contains(paymentFailureUrl) || urlString.contains("/failure") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: {
                // TODO: handle payment failure
                self.dismiss(animated: true)
                self.endPairCard?(false)
            })
        }

        decisionHandler(.allow)
    }

    // Helper function to show alert
    func showErrorAlert(message: String) {
        let alert = UIAlertController(title: setLocale(name: "WARNING"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

