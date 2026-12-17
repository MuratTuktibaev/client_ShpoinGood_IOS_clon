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
    /// Вызывается, когда пользователь сам закрыл экран кнопкой «назад»
    var onClose: (() -> ())?

    private var headerView: UIView!

    init(paymentUrl: String, paymentSuccessUrl: String, paymentFailureUrl: String) {
        self.paymentUrl = paymentUrl
        self.paymentSuccessUrl = paymentSuccessUrl
        self.paymentFailureUrl = paymentFailureUrl
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appColorWhite

        // Шапка (navigation bar) со стрелкой назад
        setupHeader()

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
            webView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            webView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        // Загрузка URL
        if let url = URL(string: paymentUrl) {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }

    private func setupHeader() {
        headerView = UIView()
        headerView.backgroundColor = .appColorWhite
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)

        let backButton = UIButton(type: .custom)
        backButton.setImage(UIImage(named: "icon_arrow_left_black.png"), for: .normal)
        backButton.imageView?.contentMode = .scaleAspectFit
        backButton.imageEdgeInsets = UIEdgeInsets(top: 20, left: 0, bottom: 20, right: 0)
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(backButton)

        let titleLabel = UILabel()
        titleLabel.text = setLocale(name: "PAYMENT")
        titleLabel.font = UIFont(name: "Rubik-Medium", size: 20) ?? .systemFont(ofSize: 20, weight: .medium)
        titleLabel.textColor = COLOR_APP_TEXT_DARK
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 56),

            backButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            backButton.topAnchor.constraint(equalTo: headerView.topAnchor),
            backButton.bottomAnchor.constraint(equalTo: headerView.bottomAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 56),

            titleLabel.leadingAnchor.constraint(equalTo: backButton.trailingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])
    }

    @objc private func backButtonTapped() {
        dismiss(animated: true) { [weak self] in
            self?.onClose?()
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

