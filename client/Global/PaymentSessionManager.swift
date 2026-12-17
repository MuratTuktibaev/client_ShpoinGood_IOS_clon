//
//  PaymentSessionManager.swift
//  client
//
//  Created by Ualikhan Sabden on 19.05.2026.
//

// MARK: - PaymentSessionManager.swift

import UIKit
import AuthenticationServices

final class PaymentSessionManager: NSObject {
    
    // MARK: - Shared / Global Payment URLs
    public static var sharedSuccessUrl: String?
    public static var sharedFailureUrl: String?
    
    public static func isSuccessURL(_ url: URL) -> Bool {
        let urlStringLower = url.absoluteString.lowercased()
        
        let urlPath = url.path.lowercased()
        
        if let successUrlString = sharedSuccessUrl, let successUrl = URL(string: successUrlString) {
            let successPath = successUrl.path.lowercased()
            
            if !urlPath.isEmpty && !successPath.isEmpty && urlPath == successPath {
                return true
            }
            
            let successTarget = successUrlString.lowercased()
            let cleanUrlString = urlStringLower.components(separatedBy: "?").first ?? urlStringLower
            let cleanSuccess = successTarget.components(separatedBy: "?").first ?? successTarget
            if cleanUrlString.contains(cleanSuccess) {
                return true
            }
        }
        
        if urlStringLower.contains("/success") || urlPath.contains("success") {
            return true
        }
         
        return false
    }
    
    public static func isFailureURL(_ url: URL) -> Bool {
        let urlStringLower = url.absoluteString.lowercased()
        
        let urlPath = url.path.lowercased()
        
        if let failureUrlString = sharedFailureUrl, let failureUrl = URL(string: failureUrlString) {
            let failurePath = failureUrl.path.lowercased()
            
            if !urlPath.isEmpty && !failurePath.isEmpty && urlPath == failurePath {
                return true
            }
            
            let failureTarget = failureUrlString.lowercased()
            let cleanUrlString = urlStringLower.components(separatedBy: "?").first ?? urlStringLower
            let cleanFailure = failureTarget.components(separatedBy: "?").first ?? failureTarget
            
            if cleanUrlString.contains(cleanFailure) {
                return true
            }
        }
        
        if urlStringLower.contains("/failure") || urlPath.contains("failure") {
            return true
        }
         
        return false
    }
    
    // MARK: - Types
    
    struct Config {
        let url: String
        let successUrl: String
        let failureUrl: String
        let onSuccess: () -> Void
        var onSuccessWithUrl: ((URL) -> Void)? = nil
        let onFailure: (() -> Void)?
        let onComplete: (() -> Void)?
        
        init(url: String, successUrl: String, failureUrl: String, onSuccess: @escaping () -> Void, onSuccessWithUrl: ((URL) -> Void)? = nil, onFailure: (() -> Void)?, onComplete: (() -> Void)?) {
            self.url = url
            self.successUrl = successUrl
            self.failureUrl = failureUrl
            self.onSuccess = onSuccess
            self.onSuccessWithUrl = onSuccessWithUrl
            self.onFailure = onFailure
            self.onComplete = onComplete
        }
    }
    
    // MARK: - Private
    
    private var webPaymentVC: WebPaymentSavedCardsViewController?
    private var config: Config?
    private var isSuccessHandled = false
    private weak var presentationContext: ASWebAuthenticationPresentationContextProviding?
    
    // MARK: - Init
    
    init(presentationContext: ASWebAuthenticationPresentationContextProviding) {
        super.init()
        self.presentationContext = presentationContext
    }
    
    // MARK: - Public
    
    func start(config: Config) {
        guard let finalURL = URL(string: config.url) else {
            config.onComplete?()
            return
        }
        
        self.config = config
        self.isSuccessHandled = false
        
        // Save the dynamic success/failure URLs to shared variables
        PaymentSessionManager.sharedSuccessUrl = config.successUrl
        PaymentSessionManager.sharedFailureUrl = config.failureUrl
         
        // Create WebPaymentSavedCardsViewController
        let webPaymentVC = WebPaymentSavedCardsViewController(
            paymentUrl: config.url,
            paymentSuccessUrl: config.successUrl,
            paymentFailureUrl: config.failureUrl
        )
        
        // Configure endPairCard callback
        webPaymentVC.endPairCard = { [weak self] isSuccess in
            guard let self = self, let config = self.config else { return }
            
            self.isSuccessHandled = true
            
            DispatchQueue.main.async {
                if isSuccess {
                    if let successUrl = URL(string: config.successUrl) {
                        if let onSuccessWithUrl = config.onSuccessWithUrl {
                            onSuccessWithUrl(successUrl)
                        } else {
                            config.onSuccess()
                        }
                    } else {
                        config.onSuccess()
                    }
                } else {
                    config.onFailure?()
                }
                config.onComplete?()
                self.webPaymentVC?.dismiss(animated: true)
            }
        }
        
        // Пользователь закрыл оплату кнопкой «назад» — завершаем сессию
        webPaymentVC.onClose = { [weak self] in
            guard let self = self, !self.isSuccessHandled else { return }
            self.config?.onComplete?()
        }
        
        self.webPaymentVC = webPaymentVC
        
        // Register for deep link notification to auto-dismiss on redirect
        NotificationCenter.default.removeObserver(self)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDeepLinkNotification(_:)),
            name: NSNotification.Name("PaymentSessionDeepLinkNotification"),
            object: nil
        )
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let webPaymentVC = self.webPaymentVC else { return }
            
            // Present from the topmost view controller of the key window
            if let topVC = UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.topViewController {
                topVC.present(webPaymentVC, animated: true)
            } else {
                config.onComplete?()
            }
        }
    }
    
    @objc private func handleDeepLinkNotification(_ notification: Notification) {
        guard let url = notification.userInfo?["url"] as? URL else {
            return
        }
        let urlString = url.absoluteString
        
        let urlStringLower = urlString.lowercased()
        guard let config = self.config else {
            return
        }
        let successTarget = config.successUrl.lowercased()
        let failureTarget = config.failureUrl.lowercased()
        
        let cleanUrlString = urlStringLower.components(separatedBy: "?").first ?? urlStringLower
        let cleanSuccess = successTarget.components(separatedBy: "?").first ?? successTarget
        let cleanFailure = failureTarget.components(separatedBy: "?").first ?? failureTarget
        
        if cleanUrlString.contains(cleanSuccess) || urlStringLower.contains("/success") {
            self.isSuccessHandled = true
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.webPaymentVC?.dismiss(animated: true) {
                    if let onSuccessWithUrl = config.onSuccessWithUrl {
                        onSuccessWithUrl(url)
                    } else {
                        config.onSuccess()
                    }
                    config.onComplete?()
                }
            }
        } else if cleanUrlString.contains(cleanFailure) || urlStringLower.contains("/failure") {
            self.isSuccessHandled = true
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.webPaymentVC?.dismiss(animated: true) {
                    config.onFailure?()
                    config.onComplete?()
                }
            }
        } else {
        }
    }
    
}

// MARK: - UIWindow TopViewController Extension

extension UIWindow {
    var topViewController: UIViewController? {
        var top = rootViewController
        while true {
            if let presented = top?.presentedViewController {
                top = presented
            } else if let nav = top as? UINavigationController {
                top = nav.visibleViewController
            } else if let tab = top as? UITabBarController {
                top = tab.selectedViewController
            } else {
                break
            }
        }
        return top
    }
}
