//
//  EstateProfileEmptyViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateProfileEmptyViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateProfileEmptyVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateProfilePageViewController?
    
    @IBOutlet weak var profileEmptyTitleLabel: UILabel!
    @IBOutlet weak var profileEmptyDescriptionLabel: UILabel!
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()

        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        self.callOperatorButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
        self.callOperatorButton.layer.borderWidth = 0.5
        self.selectLanguageButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
        self.selectLanguageButton.layer.borderWidth = 0.5
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_ESTATE_PROFILE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_ESTATE_PROFILE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_estate_main_from_booking = false
            return
        }

        let profile = ProfileEstate()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token != "" {
            self.parentVC?.refreshPage()
            GloVar.shared.FOREGROUND_VC = self.parentVC
            self.parentVC = nil
            return
        }

        self.view.frame = GloVar.shared.main_frame!
        GloVar.shared.FOREGROUND_VC = self
        IS_SHOWN = true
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
            selector: #selector(self.resetLanguage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_ESTATE_CHANGE_LANGUAGE),
            object: nil
        )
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
    @IBOutlet weak var callOperatorButton: MKButton!
    @IBAction func callOperatorButton_Click(_ sender: Any) {
        GloVar.shared.delay(callOperatorButton.rippleDuration) {
            let operator_number = GloVar.shared.SETTINGS_ESTATE["call_phone"] as! String
            guard let number = URL(string: "tel://" + operator_number) else {
                return
            }
            UIApplication.shared.open(number)
        }
    }

    @IBOutlet weak var signInProfileButton: MKButton!
    @IBAction func signInProfileButton_Click(_ sender: Any) {
        GloVar.shared.delay(signInProfileButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as! EstateGuestViewController
                self.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    @IBOutlet weak var selectLanguageButton: MKButton!
    @IBAction func selectLanguageButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectLanguageButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateSettingsLanguageVC") as! EstateSettingsLanguageViewController
                vc.FROM_ACTIVITY = self.ACTIVITY_NAME
                self.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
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
            self.profileEmptyTitleLabel.text = setEstateLocale(name: "SIGN_IN_TITLE")
            self.profileEmptyDescriptionLabel.text = setEstateLocale(name: "SIGN_IN_DESCRIPTION")
            
            self.callOperatorButton.setTitle(setEstateLocale(name: "SUPPORT_SERVICE"), for: .normal)
            self.selectLanguageButton.setTitle(setEstateLocale(name: "SELECT_LANG"), for: .normal)
            self.signInProfileButton.setTitle(setEstateLocale(name: "SIGN_IN"), for: .normal)
        })
    }
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************
}
