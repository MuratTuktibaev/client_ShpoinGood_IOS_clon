//
//  GuestViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD 
import BonsaiController

class GuestViewController: UIViewController, UITextFieldDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "GuestVC"
    
    var IS_SHOWN = false
    
    var current_country: [String: Any]?
    
    var guestConfirmVC: GuestConfirmViewController?
    var referralCodeVC: ProfileReferralCodeViewController?

    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var phoneNumberTitleLabel: UILabel!
    @IBOutlet weak var phoneNumberDescLabel: UILabel!
    @IBOutlet weak var confidenceTextOneLabel: UILabel!
    @IBOutlet weak var confidenceTextTwoLabel: UILabel!
    
    var delegatePhone: MaskedTextFieldDelegate!
    @IBOutlet weak var phoneField: UITextField!
    
    var auth_mode = ""
    var main_auth_mode = ""
    
    @IBOutlet weak var flagImage: UIImageView!
    var phone_country_list = Array<[String: Any]>()
    var phone_country: [String: Any]?
    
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
            
            let country = Country()
            self.current_country = country.getCurrentCountry()
            country.getAllCountryListFromServer(
                activity: self,
                params: "",
                success: { country_data in
                    DispatchQueue.main.async(execute: {
                        self.phone_country_list = country_data
                        if self.phone_country_list.count > 0 {
                            for i in 0...self.phone_country_list.count - 1 {
                                if self.phone_country_list[i]["iso"] as! String == self.current_country!["iso"] as! String {
                                    self.phone_country = self.phone_country_list[i]
                                    break
                                }
                            }
                        }
                        
                        self.delegatePhone = MaskedTextFieldDelegate(self.phoneField, self.phone_country!["phone_mask_ios"] as! String, "")
                        self.phoneField.delegate = self.delegatePhone
                        self.phoneField.addTarget(self, action: #selector(self.maskOnFocus), for: .touchDown)
                        self.phoneField.keyboardType = .numberPad
                        self.phoneField.returnKeyType = .done
                        self.changeFlag(country: self.phone_country!, resign: false)
                    })
                },
                error: { error in
                    self.showErrorAlert(error: error)
                }
            )
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.phoneField.frame.height))
            self.phoneField.rightView = paddingView
            self.phoneField.rightViewMode = .always
            self.phoneField.leftView = paddingView
            self.phoneField.leftViewMode = .always
            self.phoneField.layer.cornerRadius = 12
            self.phoneField.layer.masksToBounds = true
            self.phoneField.clipsToBounds = true
        })
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.authorizationPhone()
        return true
    }
        
    @objc func maskOnFocus(textField: UITextField) {
        /*
        let txt = textField.text!
        if let i = txt.firstIndex(of: "_") {
            let index: Int = txt.distance(from: txt.startIndex, to: i)
            if let newPosition = textField.position(from: textField.beginningOfDocument, offset: index) {
                textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
            }
        }
        */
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

        DispatchQueue.main.async(execute: {
            self.IS_SHOWN = true
            GloVar.shared.FOREGROUND_VC = self
            
            self.authorizationButton.isHidden = true
            self.authorizationSmsButton.isHidden = true
            if self.authorizationCallButton != nil {
                self.authorizationCallButton.isHidden = true
                self.authorizationCallButton.addTarget(self, action: #selector(self.authorizationCallButton_Click(_:)), for: .touchUpInside)
            }
            self.getSettingsFromServer()
        })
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
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var policyButton: MKButton!
    @IBAction func policyButton_Click(_ sender: Any) {
        GloVar.shared.delay(policyButton.rippleDuration) {
            guard let url = URL(string: GloVar.shared.SETTINGS["link_privacy_policy"] as! String) else {
                return
            }
            UIApplication.shared.open(url)
        }
    }

    @IBOutlet weak var authorizationButtonBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var authorizationButton: MKButton!
    @IBAction func authorizationButton_Click(_ sender: Any) {
        GloVar.shared.delay(authorizationButton.rippleDuration) {
            self.auth_mode = self.main_auth_mode
            self.authorizationPhone()
        }
    }
    
    @IBOutlet weak var authorizationSmsButton: MKButton!
    @IBAction func authorizationSmsButton_Click(_ sender: Any) {
        GloVar.shared.delay(authorizationSmsButton.rippleDuration) {
            self.auth_mode = "sms"
            self.authorizationPhone()
        }
    }
    
    @IBOutlet weak var authorizationCallButton: MKButton!
    @IBAction func authorizationCallButton_Click(_ sender: Any) {
        GloVar.shared.delay(authorizationCallButton.rippleDuration) {
            self.auth_mode = "call"
            self.authorizationPhone()
        }
    }
    
    @IBOutlet weak var flagButton: MKButton!
    @IBAction func flagButton_Click(_ sender: Any) {
        GloVar.shared.delay(flagButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.view.endEditing(true)
                
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetPhoneCountryListVC") as! BottomSheetPhoneCountryListViewController
                smallVC.parentVC = self
                smallVC.phone_country_list = self.phone_country_list
                smallVC.phone_country = self.phone_country
                smallVC.transitioningDelegate = self
                smallVC.modalPresentationStyle = .custom
                self.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    func changeFlag(country: [String: Any], resign: Bool) {
        DispatchQueue.main.async(execute: {
            let flag_url = country["flag"] as! String
            self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
            
            if resign {
                self.phoneField.text = ""
                self.delegatePhone.resetMask(sourceMask: country["phone_mask_ios"] as! String, sourceValue: self.phoneField.text!)
            }
        })
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        //if segue.destination is BottomSheetCountryListViewController {
            segue.destination.transitioningDelegate = self
            segue.destination.modalPresentationStyle = .custom
        //}
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "SIGN_IN")
            self.phoneNumberTitleLabel.text = setLocale(name: "ENTER_PHONE_NUMBER_TITLE")
            self.phoneNumberDescLabel.text = setLocale(name: "ENTER_PHONE_NUMBER_DESCRIPTION")
            
            self.confidenceTextOneLabel.text = setLocale(name: "CONFIDENCE_POLICY_TEXT1")
            self.confidenceTextTwoLabel.text = setLocale(name: "CONFIDENCE_POLICY_TEXT2")
        })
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

    func getSettingsFromServer() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS = settings_data
                
                DispatchQueue.main.async(execute: {
                    let disableSms = GloVar.shared.SETTINGS["disable_sms"] as? Bool ?? true
                    let disableCall = GloVar.shared.SETTINGS["disable_call"] as? Bool ?? true
                    let disableCallConfirm = GloVar.shared.SETTINGS["disable_call_confirm"] as? Bool ?? true

                    var availableMethods = [String]()
                    if !disableCallConfirm { availableMethods.append("call_confirm") }
                    if !disableCall { availableMethods.append("call") }
                    if !disableSms { availableMethods.append("sms") }

                    if availableMethods.isEmpty {
                        self.main_auth_mode = "call_confirm"
                        self.auth_mode = "call_confirm"
                        self.authorizationButton.setTitle(setLocale(name: "SIGN_IN"), for: .normal)
                        self.authorizationButton.isHidden = false
                        self.authorizationSmsButton.isHidden = true
                        if self.authorizationCallButton != nil {
                            self.authorizationCallButton.isHidden = true
                        }
                    } else {
                        self.main_auth_mode = availableMethods[0]
                        self.auth_mode = availableMethods[0]
                        
                        if self.auth_mode == "call_confirm" {
                            self.authorizationButton.setTitle(setLocale(name: "AUTH_BY_CALL_CONFIRM"), for: .normal)
                        } else if self.auth_mode == "call" {
                            self.authorizationButton.setTitle(setLocale(name: "CALL"), for: .normal)
                        } else if self.auth_mode == "sms" {
                            self.authorizationButton.setTitle(setLocale(name: "GET_CODE_VIA_SMS"), for: .normal)
                        }
                        
                        let showCallBtn = !disableCall && self.auth_mode != "call"
                        let showSmsBtn = !disableSms && self.auth_mode != "sms"
                        
                        if self.authorizationCallButton != nil {
                            self.authorizationCallButton.isHidden = !showCallBtn
                            if showCallBtn {
                                self.authorizationCallButton.setTitle(setLocale(name: "CALL"), for: .normal)
                            }
                        }
                        
                        self.authorizationSmsButton.isHidden = !showSmsBtn
                        if showSmsBtn {
                            self.authorizationSmsButton.setTitle(setLocale(name: "GET_CODE_VIA_SMS"), for: .normal)
                        }
                        
                        self.authorizationButton.isHidden = false
                    }
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }

    func openConfirm(phoneNumber: String) {
        DispatchQueue.main.async(execute: {
            if self.guestConfirmVC == nil {
                self.guestConfirmVC = self.storyboard?.instantiateViewController(withIdentifier: "GuestConfirmVC") as? GuestConfirmViewController
                self.guestConfirmVC?.parentVC = self
                self.guestConfirmVC?.phoneNumber = phoneNumber
                self.guestConfirmVC?.auth_mode = self.auth_mode
                self.guestConfirmVC?.call_id = ""
                self.guestConfirmVC?.call_phone = ""
                self.guestConfirmVC?.auth_mode = self.auth_mode
                self.guestConfirmVC!.view.alpha = 0
                self.guestConfirmVC!.view.frame = self.view.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.guestConfirmVC!.view)
                        self.guestConfirmVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }
    
    func authorizationPhone() {
        if (self.phoneField.text?.contains("_"))! {
            self.showErrorAlert(error: setLocale(name: "ALERT_INCORRECT_PHONE_NUMBER"))
            return
        }
        
        let guest = Guest()
        let profile = Profile()
        var params = [String: Any]()
        var phoneText = self.phoneField.text
        params["phone"] = phoneText
        if self.auth_mode == "call" || self.auth_mode == "call_confirm" {
            params["method"] = self.auth_mode
        }
        
        if self.auth_mode == "call_confirm" {
            phoneText = self.phoneField.text?.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        }
        
        guest.authorizationOnServer(
            activity: self,
            params: params,
            success: {auth_data in
                DispatchQueue.main.async(execute: {
                    
                    if self.auth_mode == "call_confirm" {
                        if let complete = auth_data["complete"] as? Bool, complete == true {
                            if let call_id = auth_data["call_id"], let call_phone = auth_data["call_phone"] as? String {
                                DispatchQueue.main.async(execute: {
                                    if self.guestConfirmVC == nil {
                                        self.guestConfirmVC = self.storyboard?.instantiateViewController(withIdentifier: "GuestConfirmVC") as? GuestConfirmViewController
                                        self.guestConfirmVC?.parentVC = self
                                        self.guestConfirmVC?.phoneNumber = self.phoneField.text!
                                        self.guestConfirmVC?.auth_mode = self.auth_mode
                                        self.guestConfirmVC?.call_id = "\(call_id)"
                                        self.guestConfirmVC?.call_phone = call_phone
                                        self.guestConfirmVC!.view.alpha = 0
                                        self.guestConfirmVC!.view.frame = self.view.frame

                                        UIView.transition(
                                            with: self.view,
                                            duration: 0.3,
                                            options: [.curveEaseIn],
                                            animations: {
                                                self.view.addSubview(self.guestConfirmVC!.view)
                                                self.guestConfirmVC!.view.alpha = 1
                                            },
                                            completion: { _ in }
                                        )
                                    }
                                })
                                return
                            }
                        }
                    }
                    
                    if auth_data.keys.contains("token") {
                        profile.saveCabinetToken(token: auth_data["token"] as! String)
                        self.sendDevice()
                        
                        if auth_data["referral_available"] as! Bool {
                            if self.referralCodeVC == nil {
                                self.referralCodeVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileReferralCodeVC") as? ProfileReferralCodeViewController
                                self.referralCodeVC?.parentVC = self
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
                            self.performSegueToReturnBack()
                        }
                        
                        return
                    }
                    
                    switch self.auth_mode {
                    case "":
                        profile.saveCabinetToken(token: auth_data["token"] as! String)
                        self.sendDevice()

                        if auth_data["referral_available"] as! Bool {
                            if self.referralCodeVC == nil {
                                self.referralCodeVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileReferralCodeVC") as? ProfileReferralCodeViewController
                                self.referralCodeVC?.parentVC = self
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
                            self.performSegueToReturnBack()
                        }
                        break
                    case "sms", "call", "call_confirm":
                        self.openConfirm(phoneNumber: self.phoneField.text!)
                        break
                    default:
                        break
                    }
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

extension GuestViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 246 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 246 /* containerViewFrame.height / (4/3) */
            )
        )
    }
    
    // return a Bonsai Controller with SlideIn or Bubble transition animator
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
    
        /// With Background Color ///
    
        // Slide animation from .left, .right, .top, .bottom
        return BonsaiController(fromDirection: .bottom, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
    
    
        /// With Blur Style ///
        
        // Slide animation from .left, .right, .top, .bottom
        //return BonsaiController(fromDirection: .bottom, blurEffectStyle: .light, presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, blurEffectStyle: .dark,  presentedViewController: presented, delegate: self)
    }
}
