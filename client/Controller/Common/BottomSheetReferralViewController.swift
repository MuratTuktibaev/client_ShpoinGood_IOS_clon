//
//  BottomSheetReferralViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 23.02.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetReferralViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetReferralVC"
    
    var IS_SHOWN = false
    
    var parentVC: UIViewController?
    
    var default_frame: CGRect?
    
    @IBOutlet weak var backView: UIView!
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var referralTextField: UITextField!
    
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
        
        DispatchQueue.main.async(execute: {
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            
            self.referralTextField.layer.cornerRadius = 12
            self.referralTextField.layer.masksToBounds = true
            self.referralTextField.text = GloVar.shared.getPref(key: PREF_REFERRAL_CODE, def: "")
        })
        
        // Прослушиваем событие показа клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillShow(notification:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        // Прослушиваем событие скрывания клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillHide(notification:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // При показе клавиатуры
    @objc func keyboardWillShow(notification: NSNotification) {
        if let info = notification.userInfo {
            let rect: CGRect = info["UIKeyboardFrameEndUserInfoKey"] as! CGRect
            self.view.layoutIfNeeded()
            
            UIView.animate(withDuration: 0.25, animations: {
                self.view.layoutIfNeeded()
                
                var statusBarHeight = 0.0
                if #available(iOS 13.0, *) {
                    statusBarHeight = Double(self.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0.0)
                } else {
                    statusBarHeight = Double(UIApplication.shared.statusBarFrame.height)
                }
                let y = UIScreen.main.bounds.height - 320 - rect.height + statusBarHeight + 8
                self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
                
            }, completion: {(finished: Bool) in
                
            })
        }
    }
    
    // При скрывании клавиатуры
    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.25, animations: {
            self.view.layoutIfNeeded()
            
            var statusBarHeight = 0.0
            if #available(iOS 13.0, *) {
                statusBarHeight = Double(self.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0.0)
            } else {
                statusBarHeight = Double(UIApplication.shared.statusBarFrame.height)
            }
            let y = UIScreen.main.bounds.height - 320 + statusBarHeight + 8
            self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
            
        }, completion: {(finished: Bool) in
            
        })
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self

        DispatchQueue.main.async(execute: {
            self.default_frame = self.view.frame
        })
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        self.parentVC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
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
    @IBOutlet weak var clearReferralTextField: MKButton!
    @IBAction func clearReferralTextField_Click(_ sender: Any) {
        GloVar.shared.delay(clearReferralTextField.rippleDuration) {
            self.referralTextField.text = ""
        }
    }
    
    @IBOutlet weak var applyReferralButton: MKButton!
    @IBAction func applyReferralButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyReferralButton.rippleDuration) {
            self.dismissKeyboard()
            if self.referralTextField.text == "" {
                self.showErrorAlert(error: setLocale(name: "ENTER_VALUE"))
                return
            }
            
            // Сохраняем реферальный код на смартфоне
            GloVar.shared.setPref(key: PREF_REFERRAL_CODE, value: self.referralTextField.text!)
            
            /*
            if self.parentVC is WelcomeViewController {
                (self.parentVC as! WelcomeViewController).referralCodeButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
                (self.parentVC as! WelcomeViewController).referralCodeButton.tintColor = COLOR_APP_PURPLE
                (self.parentVC as! WelcomeViewController).referralCodeButton.setTitle(setLocale(name: "REFERRAL_CODE_APPLIED"), for: .normal)
            }
            */
            
            self.performSegueToReturnBack()
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "REFERRAL_CODE_INPUT")
            
            self.applyReferralButton.setTitle(setLocale(name: "APPLY"), for: .normal)
        })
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
}
