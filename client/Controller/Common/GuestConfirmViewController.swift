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
    
    var call_id: String = ""
    var call_phone: String = ""
    var pollingTimer: Timer?
    var hasCalled: Bool = false
    var errorContainerView: UIView?
    var privacyLabel: UILabel?
    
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
            
            if self.auth_mode == "call_confirm" {
                self.pinView.isHidden = true
                self.hasCalled = false
                self.updateCallConfirmUI()
                self.startPolling()
            }
            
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
        self.pollingTimer?.invalidate()
        self.pollingTimer = nil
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
                    timer_text = timer_text.replacingOccurrences(of: "{time}", with: secondsToHoursMinutesSeconds(seconds_in: self.timer_seconds))
                    self.codeTimerDescriptionLabel.text = timer_text
                    self.codeTimerDescriptionLabel.isHidden = false
                    self.authorizationButton.isHidden = true
                } else if self.auth_mode == "call_confirm" {
                    if self.hasCalled {
                        self.updateCallConfirmUI()
                    }
                    self.authorizationButton.isHidden = true
                } else {
                    timer_text = setLocale(name: "TRY_AGAIN_IN_TIME")
                    timer_text = timer_text.replacingOccurrences(of: "{time}", with: secondsToHoursMinutesSeconds(seconds_in: self.timer_seconds))
                    self.codeTimerDescriptionLabel.text = timer_text
                    self.codeTimerDescriptionLabel.isHidden = false
                    self.authorizationButton.isHidden = true
                }
                
                self.timer_seconds = self.timer_seconds - 1
            } else {
                self.timer_seconds = TIMER_AUTH_SECOND_MAX + 1
                if self.auth_mode == "call_confirm" {
                    if self.hasCalled {
                        self.updateCallConfirmUI()
                    }
                    self.authorizationButton.isHidden = true
                } else {
                    self.codeTimerDescriptionLabel.isHidden = true
                    self.authorizationButton.isHidden = false
                }
            }
        })
    }
    
    func startPolling() {
        if self.pollingTimer == nil {
            self.pollingTimer = Timer.scheduledTimer(
                timeInterval: 10,
                target: self,
                selector: #selector(self.pollServer),
                userInfo: nil,
                repeats: true
            )
        }
    }
    
    @objc func pollServer() {
        let guest = Guest()
        var params = [String: Any]()
        let phoneText = self.phoneNumber?.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        params["phone"] = phoneText as Any
        if let callIdInt = Int(self.call_id) {
            params["call_id"] = callIdInt as Any
        } else {
            params["call_id"] = self.call_id as Any
        }
        
        guest.confirmCallOnServer(
            activity: self,
            params: params,
            success: { data in
                if let confirmed = data["confirmed"] as? Bool, confirmed == true {
                    self.pollingTimer?.invalidate()
                    self.pollingTimer = nil
                    self.countTimer?.invalidate()
                    self.countTimer = nil
                    
                    DispatchQueue.main.async(execute: {
                        if let token = data["token"] as? String {
                            let profile = Profile()
                            profile.saveCabinetToken(token: token)
                            self.sendDevice()
                            
                            if let referral_available = data["referral_available"] as? Bool, referral_available {
                                if self.referralCodeVC == nil {
                                    self.referralCodeVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileReferralCodeVC") as? ProfileReferralCodeViewController
                                    self.referralCodeVC?.parentVC = self.parentVC
                                    self.referralCodeVC!.view.alpha = 0
                                    self.referralCodeVC!.view.frame = self.view.frame

                                    UIView.transition(
                                        with: self.view,
                                        duration: 0.3,
                                        options: [.curveEaseIn],
                                        animations: {
                                            self.view.addSubview(self.referralCodeVC!.view)
                                            self.referralCodeVC!.view.alpha = 1
                                        },
                                        completion: nil
                                    )
                                }
                            } else {
                                self.backFunction()
                            }
                        }
                    })
                }
            },
            error: { err in
                DispatchQueue.main.async(execute: {
                    self.pollingTimer?.invalidate()
                    self.pollingTimer = nil
                    self.countTimer?.invalidate()
                    self.countTimer = nil
                    
                    if self.auth_mode == "call_confirm" {
                        self.showErrorScreen()
                    } else {
                        self.showErrorAlert(error: err)
                        self.codeTimerDescriptionLabel.isHidden = true
                        self.authorizationButton.isHidden = false
                        self.authorizationButton.setTitle(setLocale(name: "CALL_AGAIN") == "CALL_AGAIN" ? "Позвонить еще раз" : setLocale(name: "CALL_AGAIN"), for: .normal)
                    }
                })
            }
        )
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
            let phoneText = self.phoneNumber?.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            params["phone"] = phoneText as Any
            if self.auth_mode == "call" || self.auth_mode == "call_confirm" {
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
            if self.auth_mode == "call_confirm" {
                let digits = self.call_phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                if let url = URL(string: "tel://+\(digits)") {
                    UIApplication.shared.open(url)
                }
                self.hasCalled = true
                self.timer_seconds = TIMER_AUTH_SECOND_MAX
                self.updateCallConfirmUI()
                self.startPolling()
                return
            }
            
            if self.pinView.getPin() == "" {
                var alert_text = ""
                if self.auth_mode == "call" {
                    alert_text = setLocale(name: "CONFIRM_CODE_CALL_DESCRIPTION")
                } else {
                    alert_text = setLocale(name: "CONFIRM_CODE_DESCRIPTION")
                }
                alert_text = alert_text.replacingOccurrences(of: "{number}", with: self.phoneNumber!)
                self.showErrorAlert(error: alert_text)
                return
            }
            
            let guest = Guest()
            var params = [String: Any]()
            let phoneText = self.phoneNumber?.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            params["phone"] = phoneText as Any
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
        self.confirmCodeDescLabel.numberOfLines = 0
        
        switch self.auth_mode {
        case "sms":
            
            var confirm_desc = setLocale(name: "CONFIRM_CODE_DESCRIPTION")
            confirm_desc = confirm_desc.replacingOccurrences(of: "{number}", with: self.phoneNumber!)
            self.confirmCodeDescLabel.text = confirm_desc
            
            self.authorizationButton.setTitle(setLocale(name: "GET_CODE_AGAIN"), for: .normal)

            break
        case "call_confirm":
            self.updateCallConfirmUI()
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
    
    func updateCallConfirmUI() {
        if self.auth_mode != "call_confirm" { return }
        
        self.codeTimerDescriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        if let superview = self.codeTimerDescriptionLabel.superview {
            superview.constraints.forEach { constraint in
                if (constraint.firstItem as? UIView) == self.codeTimerDescriptionLabel || (constraint.secondItem as? UIView) == self.codeTimerDescriptionLabel {
                    superview.removeConstraint(constraint)
                }
            }
            NSLayoutConstraint.activate([
                self.codeTimerDescriptionLabel.topAnchor.constraint(equalTo: self.confirmCodeDescLabel.bottomAnchor, constant: 10),
                self.codeTimerDescriptionLabel.leadingAnchor.constraint(equalTo: superview.leadingAnchor, constant: 20),
                self.codeTimerDescriptionLabel.trailingAnchor.constraint(equalTo: superview.trailingAnchor, constant: -20)
            ])
            self.codeTimerDescriptionLabel.textAlignment = .center
        }
        
        if !self.hasCalled {
            // State 1: Before first call
            self.confirmCodeTitleLabel.text = setLocale(name: "CALL_THIS_NUMBER")
            
            let callPhone = self.call_phone
            var fullText = setLocale(name: "CALL_CONFIRM_DESC_1")
            fullText = fullText.replacingOccurrences(of: "{phone1}", with: callPhone)
            fullText = fullText.replacingOccurrences(of: "{phone2}", with: self.phoneNumber ?? "")
            
            let attributedString = NSMutableAttributedString(string: fullText)
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            paragraphStyle.lineSpacing = 4
            
            attributedString.addAttribute(.font, value: UIFont.systemFont(ofSize: 14), range: NSRange(location: 0, length: attributedString.length))
            attributedString.addAttribute(.foregroundColor, value: UIColor.appColorTextMiddle, range: NSRange(location: 0, length: attributedString.length))
            attributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: attributedString.length))
            
            let callPhoneRange = (fullText as NSString).range(of: callPhone)
            if callPhoneRange.location != NSNotFound {
                attributedString.addAttribute(.font, value: UIFont.systemFont(ofSize: 24, weight: .bold), range: callPhoneRange)
                attributedString.addAttribute(.foregroundColor, value: UIColor.appColorPurple, range: callPhoneRange)
            }
            
            self.confirmCodeDescLabel.numberOfLines = 0
            self.confirmCodeDescLabel.attributedText = attributedString
            
            // Privacy Label
            self.setupPrivacyLabel()
            self.codeTimerDescriptionLabel.isHidden = true
            self.privacyLabel?.isHidden = false
            
            // Button
            self.confirmButton.setTitle(setLocale(name: "CALL_BUTTON"), for: .normal)
            self.confirmButton.setTitleColor(UIColor.appColorWhite, for: .normal)
            self.confirmButton.isEnabled = true
            self.confirmButton.backgroundColor = UIColor.appColorPurple
            self.authorizationButton.isHidden = true
            
        } else {
            // State 2: After first call
            self.confirmCodeTitleLabel.text = setLocale(name: "DID_YOU_CALL")
            self.codeTimerDescriptionLabel.isHidden = false
            self.privacyLabel?.isHidden = true
            
            var timerText = ""
            var isButtonEnabled = false
            
            if self.timer_seconds > 0 && self.timer_seconds < TIMER_AUTH_SECOND_MAX + 1 {
                let timeString = secondsToHoursMinutesSeconds(seconds_in: self.timer_seconds)
                var timerTextRaw = setLocale(name: "CALL_AGAIN_IN_TIME")
                timerText = timerTextRaw.replacingOccurrences(of: "{time}", with: timeString)
                isButtonEnabled = false
            } else {
                timerText = setLocale(name: "YOU_CAN_CALL_AGAIN")
                isButtonEnabled = true
            }
            
            self.codeTimerDescriptionLabel.text = timerText
            self.codeTimerDescriptionLabel.textColor = UIColor.appColorTextMiddle
            
            let callPhone = self.call_phone
            var fullText = setLocale(name: "CALL_CONFIRM_DESC_2")
            fullText = fullText.replacingOccurrences(of: "{phone1}", with: callPhone)
            fullText = fullText.replacingOccurrences(of: "{phone2}", with: self.phoneNumber ?? "")
            
            let attributedString = NSMutableAttributedString(string: fullText)
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            paragraphStyle.lineSpacing = 4
            
            attributedString.addAttribute(.font, value: UIFont.systemFont(ofSize: 14), range: NSRange(location: 0, length: attributedString.length))
            attributedString.addAttribute(.foregroundColor, value: UIColor.appColorTextMiddle, range: NSRange(location: 0, length: attributedString.length))
            attributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: attributedString.length))
            
            let callPhoneRange = (fullText as NSString).range(of: callPhone)
            if callPhoneRange.location != NSNotFound {
                attributedString.addAttribute(.font, value: UIFont.systemFont(ofSize: 24, weight: .bold), range: callPhoneRange)
                attributedString.addAttribute(.foregroundColor, value: UIColor.appColorPurple, range: callPhoneRange)
            }
            
            self.confirmCodeDescLabel.numberOfLines = 0
            self.confirmCodeDescLabel.attributedText = attributedString
            
            // Button
            self.confirmButton.setTitle(setLocale(name: "CALL_AGAIN_BUTTON"), for: .normal)
            self.confirmButton.setTitleColor(UIColor.appColorWhite, for: .normal)
            self.confirmButton.setTitleColor(UIColor.appColorTextMiddle, for: .disabled)
            self.confirmButton.isEnabled = isButtonEnabled
            if isButtonEnabled {
                self.confirmButton.backgroundColor = UIColor.appColorPurple
            } else {
                self.confirmButton.backgroundColor = UIColor.appColorGrey
            }
        }
    }
    
    func setupPrivacyLabel() {
        if self.auth_mode == "call_confirm" {
            let privacyText = setLocale(name: "PRIVACY_POLICY_AGREEMENT")
            let attributed = NSMutableAttributedString(string: privacyText)
            let termsRange1 = (privacyText as NSString).range(of: "условиями")
            let termsRange2 = (privacyText as NSString).range(of: "политикой конфиденциальности")
            
            attributed.addAttribute(.foregroundColor, value: UIColor.appColorTextMiddle, range: NSRange(location: 0, length: attributed.length))
            
            let color = UIColor.appColorPurple
            if termsRange1.location != NSNotFound {
                attributed.addAttribute(.foregroundColor, value: color, range: termsRange1)
            }
            if termsRange2.location != NSNotFound {
                attributed.addAttribute(.foregroundColor, value: color, range: termsRange2)
            }
            let pStyle = NSMutableParagraphStyle()
            pStyle.alignment = .center
            attributed.addAttribute(.paragraphStyle, value: pStyle, range: NSRange(location: 0, length: attributed.length))
            
            if self.privacyLabel == nil {
                let label = UILabel()
                label.translatesAutoresizingMaskIntoConstraints = false
                label.numberOfLines = 0
                label.font = UIFont.systemFont(ofSize: 12)
                self.view.addSubview(label)
                
                NSLayoutConstraint.activate([
                    label.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 20),
                    label.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20),
                    label.bottomAnchor.constraint(equalTo: self.confirmButton.topAnchor, constant: -10)
                ])
                self.privacyLabel = label
            }
            self.privacyLabel?.attributedText = attributed
            self.codeTimerDescriptionLabel.isHidden = true
        }
    }
    
    func showErrorScreen() {
        self.pinView.isHidden = true
        self.confirmCodeTitleLabel.isHidden = true
        self.confirmCodeDescLabel.isHidden = true
        self.codeTimerDescriptionLabel.isHidden = true
        self.privacyLabel?.isHidden = true
        self.confirmButton.isHidden = true
        self.authorizationButton.isHidden = true
        
        if errorContainerView == nil {
            let container = UIView()
            container.backgroundColor = UIColor.appColorWhite
            container.translatesAutoresizingMaskIntoConstraints = false
            self.view.addSubview(container)
            
            NSLayoutConstraint.activate([
                container.topAnchor.constraint(equalTo: self.headerLabel.bottomAnchor, constant: 10),
                container.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                container.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
                container.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
            ])
            
            let closeBtn = MKButton()
            closeBtn.setTitle(setLocale(name: "CLOSE_IT"), for: .normal)
            closeBtn.setTitleColor(UIColor.appColorTextMiddle, for: .normal)
            closeBtn.backgroundColor = UIColor.appColorWhite
            closeBtn.layer.cornerRadius = 10
            closeBtn.layer.borderWidth = 1
            closeBtn.layer.borderColor = UIColor.appColorPurple.cgColor
            closeBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16)
            closeBtn.translatesAutoresizingMaskIntoConstraints = false
            closeBtn.addTarget(self, action: #selector(errorCloseAction), for: .touchUpInside)
            container.addSubview(closeBtn)
            
            let retryBtn = MKButton()
            retryBtn.setTitle(setLocale(name: "RETRY_AUTHORIZATION_BUTTON"), for: .normal)
            retryBtn.setTitleColor(UIColor.appColorWhite, for: .normal)
            retryBtn.backgroundColor = UIColor.appColorPurple
            retryBtn.layer.cornerRadius = 10
            retryBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16)
            retryBtn.translatesAutoresizingMaskIntoConstraints = false
            retryBtn.addTarget(self, action: #selector(errorRetryAction), for: .touchUpInside)
            container.addSubview(retryBtn)
            
            let descLabel = UILabel()
            descLabel.text = setLocale(name: "RETRY_AUTHORIZATION_DESC")
            descLabel.font = UIFont.systemFont(ofSize: 14)
            descLabel.textColor = UIColor.appColorTextMiddle
            descLabel.textAlignment = .center
            descLabel.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(descLabel)
            
            let titleLabel = UILabel()
            titleLabel.text = setLocale(name: "SOMETHING_WENT_WRONG_TITLE")
            titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            titleLabel.textColor = UIColor.appColorBlack
            titleLabel.textAlignment = .center
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(titleLabel)
            
            let imageView = UIImageView()
            imageView.contentMode = .scaleAspectFit
            imageView.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(imageView)
            
            if let url = URL(string: "https://cdn.shopingud.ru/images/payment_failure.png") {
                URLSession.shared.dataTask(with: url) { data, _, _ in
                    if let data = data, let img = UIImage(data: data) {
                        DispatchQueue.main.async {
                            imageView.image = img
                        }
                    }
                }.resume()
            }
            
            NSLayoutConstraint.activate([
                closeBtn.bottomAnchor.constraint(equalTo: container.safeAreaLayoutGuide.bottomAnchor, constant: -20),
                closeBtn.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
                closeBtn.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
                closeBtn.heightAnchor.constraint(equalToConstant: 50),
                
                retryBtn.bottomAnchor.constraint(equalTo: closeBtn.topAnchor, constant: -15),
                retryBtn.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
                retryBtn.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
                retryBtn.heightAnchor.constraint(equalToConstant: 50),
                
                descLabel.bottomAnchor.constraint(equalTo: retryBtn.topAnchor, constant: -40),
                descLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
                descLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
                
                titleLabel.bottomAnchor.constraint(equalTo: descLabel.topAnchor, constant: -8),
                titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
                titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
                
                imageView.topAnchor.constraint(equalTo: container.topAnchor, constant: 40),
                imageView.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -20),
                imageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                imageView.widthAnchor.constraint(equalTo: container.widthAnchor, multiplier: 0.8)
            ])
            
            self.errorContainerView = container
        }
        
        self.errorContainerView?.isHidden = false
    }
    
    @objc func errorRetryAction() {
        self.backFunction()
    }
    
    @objc func errorCloseAction() {
        self.dismiss(animated: true, completion: nil)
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
