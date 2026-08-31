//
//  StoriesViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 05.09.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import WebKit

class StoriesViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "StoriesVC"
    
    var IS_SHOWN = false
    
    var parentVC: UIViewController?
    
    var link = ""
        
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        ProgressHUD.show()
        
        let config = WKWebViewConfiguration()
        config.userContentController = WKUserContentController()
        config.userContentController.add(self, name: "nativeApp")
        let webView = WKWebView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: UIScreen.main.bounds.width,
                height: UIScreen.main.bounds.height
            ),
            configuration: config
        )

        webView.navigationDelegate = self
        self.view.addSubview(webView)
        
        let url = URL(string: self.link)!
        webView.load(URLRequest(url: url))
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            self.backFunction()
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        // self.parentVC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        let body = message.body as! String
        switch body {
        case "authorization":
            DispatchQueue.main.async(execute: {
                self.dismiss(animated: true, completion: {
                    let vc = self.parentVC!.storyboard?.instantiateViewController(withIdentifier: "GuestVC") as? GuestViewController
                    self.parentVC!.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                            self.parentVC = nil
                        }
                    )
                })
            })
            break
        case "estate_authorization":
            DispatchQueue.main.async(execute: {
                self.dismiss(animated: true, completion: {
                    let vc = self.parentVC!.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as? EstateGuestViewController
                    self.parentVC!.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                            self.parentVC = nil
                        }
                    )
                })
            })
            break
        default:
            break
        }
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // BROADCAST (НАЧАЛО)
    // ******************************************
    func registerBroadcast() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.notificationResult(notification:)),
            name: Notification.Name(rawValue: NOTIFICATION_RESULT),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.showNotification(notification:)),
            name: Notification.Name(rawValue: SHOW_NOTIFICATION),
            object: nil
        )
        
        // *******************************
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.resetLanguage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CHANGE_LANGUAGE),
            object: nil
        )
    }

    // Закрытие формы
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.dismiss(animated: true, completion: nil)
        }
    }

    // Для обработки уведомлений
    @objc func notificationResult(notification: NSNotification) {
        /*
        let state: UIApplication.State = UIApplication.shared.applicationState
        if state != .active {
            self.dismiss(animated: true, completion: nil)
        }
        */
    }

    // Для показа уведомлений
    @objc func showNotification(notification: NSNotification) {
        /*
        let answer: String = notification.userInfo?["answer"] as! String
        let text: String = notification.userInfo?["text"] as! String
        
        let notif = try! JSONSerialization.jsonObject(
            with: answer.data(using: .utf8)!,
            options: []
            ) as! [String : Any]
        
        if self.IS_SHOWN {
            GloVar.shared.showNotificatonOnActiveApp(activity: self, text: text, notif: notif)
        }
         */
    }
    
    @objc func resetLanguage(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            // Устанавливает тексты заново с текущим языком
            self.setCurrentText()
            
            ProgressHUD.dismiss()
        }
    }
    // ******************************************
    // BROADCAST (КОНЕЦ)
    // ******************************************

    // ******************************************
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    func backFunction() {
        //self.parentVC?.performSegueToReturnBack()
        self.performSegueToReturnBack()
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {

    }
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (НАЧАЛО)
    // ******************************************
    func showErrorAlert(error: String) {
        DispatchQueue.main.async(execute: {
            let alert = UIAlertController(
                title: setLocale(name: "WARNING"),
                message: error,
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: "OK",
                style: .default,
                handler: nil
            )
            alert.addAction(okAction)
            self.present(alert, animated: true, completion: nil)
        })
    }
    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (КОНЕЦ)
    // ******************************************
    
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
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        ProgressHUD.dismiss()
    }
}

