//
//  ProfileReferralCodeViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 26.02.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileReferralCodeViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileReferralCodeVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var referralCodeHeaderLabel: UILabel!
    @IBOutlet weak var referralCodeTextField: UITextField!
    @IBOutlet weak var referralCodeDescLabel: UILabel!
    
    var parentVC: UIViewController?
    var referral_code = ""
    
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
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.referralCodeTextField.frame.height))
            self.referralCodeTextField.rightView = paddingView
            self.referralCodeTextField.rightViewMode = .always
            self.referralCodeTextField.leftView = paddingView
            self.referralCodeTextField.leftViewMode = .always
            self.referralCodeTextField.layer.cornerRadius = 12
            self.referralCodeTextField.layer.masksToBounds = true
            self.referralCodeTextField.clipsToBounds = true
            self.referralCodeTextField.text = self.referral_code
        })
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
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
    @IBOutlet weak var backButton: MKButton!
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        if self.parentVC == nil {
            self.performSegueToReturnBack()
        } else {
            self.parentVC!.performSegueToReturnBack()
        }
    }
    
    @IBOutlet weak var skipButton: MKButton!
    @IBAction func skipButton_Click(_ sender: Any) {
        GloVar.shared.delay(skipButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    @IBOutlet weak var confirmButton: MKButton!
    @IBAction func confirmButton_Click(_ sender: Any) {
        GloVar.shared.delay(confirmButton.rippleDuration) {
            if self.referralCodeTextField.text == "" {
                self.showErrorAlert(error: setLocale(name: "ENTER_VALUE"))
                return
            }
            
            let profile = Profile()
            var params = [String: Any]()
            params["code"] = self.referralCodeTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.setProfileBonusReferralToServer(
                activity: self,
                params: params,
                success: { referral_data in
                    self.backFunction()
                },
                error: { error in
                    self.showErrorAlert(error: error)
                }
            )
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.referralCodeHeaderLabel.text = setLocale(name: "REFERRAL_CODE_INPUT")
        var referral_desc = setLocale(name: "REFERRAL_CODE_DESC")
        referral_desc = referral_desc.replacingOccurrences(of: "{bonus}", with: String(GloVar.shared.SETTINGS["bonus_new_customer"] as! Int))
        self.referralCodeDescLabel.text = referral_desc

        self.skipButton.setTitle(setLocale(name: "SKIP"), for: .normal)
        self.confirmButton.setTitle(setLocale(name: "CONFIRM"), for: .normal)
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
