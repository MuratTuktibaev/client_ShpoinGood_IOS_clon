//
//  GuestConfirmViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 15.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import SVPinView

class GuestConfirmViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "GuestConfirmVC"
    
    var IS_SHOWN = false
    
    var phoneNumber: String?
    var parentVC: GuestViewController?
    var referralCodeVC: ProfileReferralCodeViewController?
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var confirmCodeTitleLabel: UILabel!
    @IBOutlet weak var confirmCodeDescLabel: UILabel!
    
    @IBOutlet weak var pinView: SVPinView!
    
    @IBOutlet weak var codeTimerDescriptionLabel: UILabel!
    var timer_seconds = TIMER_AUTH_SECOND_MAX
    var countTimer: Timer?
    
    var auth_mode = ""
    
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
            
            self.pinView.style = .none
            self.pinView.keyboardType = .numberPad
            self.pinView.textColor = COLOR_APP_TEXT_MIDDLE
            self.pinView.font = UIFont(name: "Rubik", size: 24.0)!
            
            self.codeTimerDescriptionLabel.text = ""
            self.codeTimerDescriptionLabel.isHidden = true
            self.authorizationButton.isHidden = true
            
            if self.countTimer == nil {
                self.countTimer = Timer.scheduledTimer(
                    timeInterval: 1,
                    target: self,
                    selector: #selector(self.timerShedule(theTimer:)),
                    userInfo: 0,
                    repeats: true
                )
            }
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
        //self.parentVC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        self.countTimer?.invalidate()
        self.countTimer = nil
        super.viewDidDisappear(animated)
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ТАЙМЕР (НАЧАЛО)
    // ******************************************
    @objc func timerShedule(theTimer: Timer) {
        DispatchQueue.main.async(execute: {
            if self.timer_seconds > 0 && self.timer_seconds < TIMER_AUTH_SECOND_MAX + 1 {
                var timer_text = ""
                if self.auth_mode == "sms" {
                    timer_text = setLocale(name: "GET_CODE_AGAIN_IN_TIME")
                } else {
                    timer_text = setLocale(name: "TRY_AGAIN_IN_TIME")
                }
                timer_text = timer_text.replacingOccurrences(of: "{time}", with: secondsToHoursMinutesSeconds(seconds_in: self.timer_seconds))
                
                self.codeTimerDescriptionLabel.text = timer_text
                
                self.codeTimerDescriptionLabel.isHidden = false
                self.authorizationButton.isHidden = true
                self.timer_seconds = self.timer_seconds - 1
            } else {
                self.timer_seconds = TIMER_AUTH_SECOND_MAX + 1
                self.codeTimerDescriptionLabel.isHidden = true
                self.authorizationButton.isHidden = false
            }
        })
    }
    // ******************************************
    // ТАЙМЕР (КОНЕЦ)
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
        self.parentVC?.performSegueToReturnBack()
    }

    @IBOutlet weak var authorizationButton: MKButton!
    @IBAction func authorizationButton_Click(_ sender: Any) {
        GloVar.shared.delay(authorizationButton.rippleDuration) {
            
            self.timer_seconds = TIMER_AUTH_SECOND_MAX
            
            let guest = Guest()
            let profile = Profile()
            var params = [String: Any]()
            params["phone"] = self.phoneNumber as Any
            if self.auth_mode == "call" {
                params["method"] = self.auth_mode
            }
            guest.authorizationOnServer(
                activity: self,
                params: params,
                success: {auth_data in
                    if auth_data.keys.contains("token") {
                        profile.saveCabinetToken(token: auth_data["token"] as! String)
                        self.sendDevice()
                        self.backFunction()
                        return
                    }
                    
                    if self.auth_mode == "" {
                        profile.saveCabinetToken(token: auth_data["token"] as! String)
                        self.sendDevice()
                        self.backFunction()
                    } else {
                        
                    }
                },
                error: {error in
                    self.showErrorAlert(error: error)
                }
            )
        }
    }

    @IBOutlet weak var confirmButton: MKButton!
    @IBAction func confirmButton_Click(_ sender: Any) {
        GloVar.shared.delay(confirmButton.rippleDuration) {
            if self.pinView.getPin() == "" {
                let alert_text = setLocale(name: "CONFIRM_CODE_DESCRIPTION").replacingOccurrences(of: "{number}", with: self.phoneNumber!)
                self.showErrorAlert(error: alert_text)
                return
            }
            
            let guest = Guest()
            var params = [String: Any]()
            params["phone"] = self.phoneNumber! as Any
            params["code"] = self.pinView.getPin() as Any
            guest.confirmCodeOnServer(
                activity: self,
                params: params,
                success: {code_data in
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "INFORMATION"),
                            message: setLocale(name: "WELCOME_TEXT"),
                            preferredStyle: .alert
                        )
                        let okAction = UIAlertAction(
                            title: "OK",
                            style: .default,
                            handler: {_ in
                                DispatchQueue.main.async(execute: {
                                    let profile = Profile()
                                    profile.saveCabinetToken(token: code_data["token"] as! String)
                                    self.sendDevice()
                                    
                                    if code_data["referral_available"] as! Bool {
                                        if self.referralCodeVC == nil {
                                            self.referralCodeVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileReferralCodeVC") as? ProfileReferralCodeViewController
                                            self.referralCodeVC?.parentVC = self.parentVC
                                            self.referralCodeVC!.view.alpha = 0
                                            self.referralCodeVC!.view.frame = self.view.frame

                                            // Показываем окно
                                            UIView.transition(
                                                with: self.view,
                                                duration: DURATION_TRANSFER,
                                                options: [.curveEaseIn],
                                                animations: {
                                                    self.view.addSubview(self.referralCodeVC!.view)
                                                    self.referralCodeVC!.view.alpha = 1
                                                },
                                                completion: { _ in
                                                    
                                                }
                                            )
                                        }
                                    } else {
                                        self.backFunction()
                                    }
                                })
                            }
                        )
                        alert.addAction(okAction)
                        self.present(alert, animated: true, completion: nil)
                    })
                },
                error: {error in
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
        self.headerLabel.text = setLocale(name: "SIGN_IN")
        self.confirmCodeTitleLabel.text = setLocale(name: "CONFIRM_CODE_TITLE")
        
        switch self.auth_mode {
        case "sms":
            
            var confirm_desc = setLocale(name: "CONFIRM_CODE_DESCRIPTION")
            confirm_desc = confirm_desc.replacingOccurrences(of: "{number}", with: self.phoneNumber!)
            self.confirmCodeDescLabel.text = confirm_desc
            
            self.authorizationButton.setTitle(setLocale(name: "GET_CODE_AGAIN"), for: .normal)

            break
        case "call":
            
            var confirm_desc = setLocale(name: "CONFIRM_CODE_CALL_DESCRIPTION")
            confirm_desc = confirm_desc.replacingOccurrences(of: "{number}", with: self.phoneNumber!)
            self.confirmCodeDescLabel.text = confirm_desc
            
            self.authorizationButton.setTitle(setLocale(name: "TRY_AGAIN"), for: .normal)

            break
        default:
            break
        }

        self.confirmButton.setTitle(setLocale(name: "CONFIRM"), for: .normal)
    }

    func sendDevice() {
        var send = false
        if GloVar.shared.getPref(key: PREF_DEVICE_ID_IS_NEW, def: "") == "1" {
            send = true
        } else {
            if GloVar.shared.getPref(key: PREF_DEVICE_CABINET_ID, def: "") != GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: "") {
                send = true
            }
        }
        if send {
            
            let device = Device()
            let device_id = device.getDeviceId()
            
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                device.sendDeviceToServer(
                    activity: self,
                    params: params,
                    success: { result in
                        GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
        }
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
