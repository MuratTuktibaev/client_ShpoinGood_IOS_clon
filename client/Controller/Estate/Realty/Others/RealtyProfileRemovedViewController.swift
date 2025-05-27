//
//  RealtyProfileRemovedViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 09.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtyProfileRemovedViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyProfileRemovedVC"
    
    var IS_SHOWN = false
    
    var parentVC: RealtyProfilePageViewController?
    var restore_date: String = ""

    @IBOutlet weak var profileRemovedTitleLabel: UILabel!
    @IBOutlet weak var profileRemovedDescriptionLabel: UILabel!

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
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_PROFILE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_PROFILE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_estate_main_from_booking = false
            return
        }

        let profile = ProfileEstate()// MARK: NEED FIX
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token != "" {
            self.parentVC?.refreshPage()
            GloVar.shared.FOREGROUND_VC = self.parentVC
            self.parentVC = nil
            return
        }
        
        self.view.frame = GloVar.shared.main_frame!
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
        
        self.view.frame = GloVar.shared.main_frame!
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
            name: Notification.Name(rawValue: BROADCAST_ESTATE_CHANGE_LANGUAGE),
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
    @IBOutlet weak var restoreProfileButton: MKButton!
    @IBAction func restoreProfileButton_Click(_ sender: Any) {
        GloVar.shared.delay(restoreProfileButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let alert_text = setEstateLocale(name: "ALERT_RESTORE_ACCOUNT")
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let okAction = UIAlertAction(
                    title: "OK",
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        self.restoreAccount()
                    }
                )
                let cancelAction = UIAlertAction(
                    title: setEstateLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(okAction)
                alert.addAction(cancelAction)
                self.present(alert, animated: true, completion: nil)
            })
        }
    }

    @IBOutlet weak var exitProfileButton: MKButton!
    @IBAction func exitProfileButton_Click(_ sender: Any) {
        GloVar.shared.delay(exitProfileButton.rippleDuration) {
            let profile = ProfileEstate()// MARK: NEED FIX
            profile.saveCabinetToken(token: "")
            self.parentVC?.sendDevice()
            self.parentVC?.refreshPage()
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
            self.profileRemovedTitleLabel.text = setEstateLocale(name: "ACCOUNT_REMOVED")
            
            var restire_text = setEstateLocale(name: "TEXT_RESTORE_ACCOUNT")
            restire_text = restire_text.replacingOccurrences(of: "{date}", with: self.restore_date)
            self.profileRemovedDescriptionLabel.text = restire_text
            
            self.restoreProfileButton.setTitle(setEstateLocale(name: "RESTORE_ACCESS"), for: .normal)
            self.exitProfileButton.setTitle(setEstateLocale(name: "EXIT"), for: .normal)
        })
    }
    
    func restoreAccount() {
        let profile = ProfileEstate()// MARK: NEED FIX 
        profile.restoreProfileOnServer(
            activity: self,
            params: "",
            success: {removed_account_data in
                DispatchQueue.main.async(execute: {
                    self.parentVC?.refreshPage()
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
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
                title: setEstateLocale(name: "WARNING"),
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
