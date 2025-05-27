//
//  WelcomeViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 24.06.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import CoreLocation
import BonsaiController

class WelcomeViewControllerOLD: UIViewController {
    
    let ACTIVITY_NAME = "WelcomeVC"
    
    var IS_SHOWN = false
    
    let locationManager = CLLocationManager()

    @IBOutlet weak var topFlagImageView: UIImageView!
    @IBOutlet weak var topFlagNameLabel: UILabel!
    
    @IBOutlet weak var langImageView: UIImageView!
    @IBOutlet weak var langNameLabel: UILabel!
    
    @IBOutlet weak var welcomeTitleLabel: UILabel!
    @IBOutlet weak var welcomeDescriptionLabel: UILabel!
    
    var current_language_list: Array<[String: Any]>?
    
    var parentVC: LaunchViewController?
    
    var country_list: Array<[String: Any]>?
    var current_country: [String: Any]?
    var country_changed = false
    
    var has_estate = false
    var go_to_estate = false
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        ProgressHUD.colorSpinner(COLOR_APP_PURPLE)
        ProgressHUD.colorHUD(COLOR_APP_PURPLE_LIGHT)
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()
        
        // BROADCAST
        self.registerBroadcast()
        
        DispatchQueue.main.async(execute: {
            self.selectLanguageButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.selectLanguageButton.layer.borderWidth = 0.5
            self.selectLanguageButton.isHidden = true
            
            self.selectCountryButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.selectCountryButton.layer.borderWidth = 0.5
            self.selectCountryButton.setTitle(setLocale(name: "SELECT_COUNTRY"), for: .normal)
            
            self.changeLanguageButton.setTitle("", for: .normal)
        })
        
        self.reloadWelcome()
        
        // Проверяем разрешение на уведомления
        let is_authorized_notification = permissionNotificationIsAuthorized()
        if (!is_authorized_notification) {
            requestPermissionNotification(activity: self)
        }
        
        /*
         // Проверяем реферальный код
         self.referralCodeButton.layer.borderWidth = 0.5
         if GloVar.shared.getPref(key: PREF_REFERRAL_CODE, def: "") == "" {
         self.referralCodeButton.layer.borderColor = COLOR_APP_WHITE.cgColor
         self.referralCodeButton.tintColor = COLOR_APP_TEXT_MIDDLE
         } else {
         self.referralCodeButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
         self.referralCodeButton.tintColor = COLOR_APP_PURPLE
         }
         */
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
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
            self.getCountryList()
            if self.has_estate {
                let language = Language()
                let cur_lang = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE)
                let languageEstate = Language()
                do {
                    try languageEstate.setCurrentLanguage(language_json: json_str_to_object(string: cur_lang))
                } catch {
                    return
                }
            }
            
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
            let operator_number = GloVar.shared.SETTINGS["call_phone"] as! String
            guard let number = URL(string: "tel://" + operator_number) else {
                return
            }
            UIApplication.shared.open(number)
        }
    }
    
    @IBOutlet weak var changeLanguageButton: MKButton!
    @IBAction func changeLanguageButton_Click(_ sender: MKButton) {
        print("change lang")
        GloVar.shared.delay(selectLanguageButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SettingsLanguageVC") as! SettingsLanguageViewController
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
    
    @IBOutlet weak var selectLanguageButton: MKButton!
    @IBAction func selectLanguageButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectLanguageButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SettingsLanguageVC") as! SettingsLanguageViewController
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
    
    @IBOutlet weak var selectCountryBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {
            
            GloVar.shared.current_bottom_sheet_height = 246
            
            DispatchQueue.main.async(execute: {
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "WelcomeBottomSheetCountryListVC") as! WelcomeBottomSheetCountryListViewController
//                smallVC.parentVC = self
                smallVC.transitioningDelegate = self
                smallVC.modalPresentationStyle = .custom
                self.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    @IBOutlet weak var selectAddressHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var selectAddressButton: MKButton!
    @IBAction func selectAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectAddressButton.rippleDuration) {
            if self.go_to_estate {
                DispatchQueue.main.async(execute: {
                    GloVar.shared.estate_back_active = false
                    self.parentVC!.estateMainPageVC?.parentVC = self.parentVC
                    self.parentVC!.openRealtyMainPage()
                })
            } else {
                
                if self.has_estate {
                    
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "SELECT_ACTION"),
                            message: setLocale(name: "SELECT_SECTION_FOR_COUNTRY"),
                            preferredStyle: .alert
                        )
                        let cancelAction = UIAlertAction(
                            title: setLocale(name: "CANCEL"),
                            style: .cancel,
                            handler: { _ in
                                alert.dismiss(animated: true)
                            }
                        )
                        let pointsAction = UIAlertAction(
                            title: setLocale(name: "POINTS_BUTTON"),
                            style: .default,
                            handler: { _ in
                                ProgressHUD.show()
                                
                                DispatchQueue.main.async(execute: {
                                    //if CLLocationManager.locationServicesEnabled() {
                                    switch CLLocationManager.authorizationStatus() {
                                    case .notDetermined:
                                        self.locationManager.requestAlwaysAuthorization()
                                        ProgressHUD.dismiss()
                                        break
                                    case .restricted, .denied:
                                        
                                        let alert = UIAlertController(
                                            title: setLocale(name: "WARNING"),
                                            message: setLocale(name: "SPECIFY_DELIVERY_ADDRESS"),
                                            preferredStyle: .alert
                                        )
                                        let cancelAction = UIAlertAction(
                                            title: setLocale(name: "CANCEL"),
                                            style: .cancel,
                                            handler: { _ in
                                                alert.dismiss(animated: true)
                                            }
                                        )
                                        let mapAction = UIAlertAction(
                                            title: setLocale(name: "ON_THE_MAP"),
                                            style: .default,
                                            handler: { _ in
                                                ProgressHUD.show()
                                                
                                                
                                                let alert = UIAlertController(
                                                    title: setLocale(name: "WARNING"),
                                                    message: setLocale(name: "NO_LOCATION_ACCESS"),
                                                    preferredStyle: .alert
                                                )
                                                let cancelAction = UIAlertAction(
                                                    title: setLocale(name: "CANCEL"),
                                                    style: .cancel,
                                                    handler: { _ in
                                                        alert.dismiss(animated: true)
                                                    }
                                                )
                                                let settingsAction = UIAlertAction(
                                                    title: setLocale(name: "SETTINGS"),
                                                    style: .default,
                                                    handler: { _ in
                                                        if let url = URL(string: UIApplication.openSettingsURLString) {
                                                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                                                        }
                                                    }
                                                )
                                                let continueAction = UIAlertAction(
                                                    title: setLocale(name: "TO_CONTINUE"),
                                                    style: .default,
                                                    handler: { _ in
                                                        DispatchQueue.main.async(execute: {
                                                            let vc = WelcomeMapVC()
                                                            vc.modalPresentationStyle = .overFullScreen
                                                            vc.FROM_ACTIVITY = "WelcomeVC"
                                                            vc.OLD_COUNTRY = self.current_country
                                                            self.present(
                                                                vc,
                                                                animated: true,
                                                                completion: {
                                                                    ProgressHUD.dismiss()
                                                                }
                                                            )
                                                        })
                                                    }
                                                )
                                                alert.addAction(cancelAction)
                                                alert.addAction(settingsAction)
                                                alert.addAction(continueAction)
                                                self.present(
                                                    alert,
                                                    animated: true,
                                                    completion: {
                                                        ProgressHUD.dismiss()
                                                    }
                                                )
                                            }
                                        )
                                        let manuallyAction = UIAlertAction(
                                            title: setLocale(name: "MANUALLY"),
                                            style: .default,
                                            handler: { _ in
                                                DispatchQueue.main.async(execute: {
                                                    let vc = WelcomeMapVC()
                                                    vc.modalPresentationStyle = .overFullScreen
                                                    vc.FROM_ACTIVITY = "WelcomeVC"
                                                    vc.OLD_COUNTRY = self.current_country
                                                    self.present(
                                                        vc,
                                                        animated: true,
                                                        completion: {
                                                            ProgressHUD.dismiss()
                                                        }
                                                    )
                                                })
                                            }
                                        )
                                        alert.addAction(cancelAction)
                                        alert.addAction(mapAction)
                                        alert.addAction(manuallyAction)
                                        self.present(
                                            alert,
                                            animated: true,
                                            completion: {
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                        
                                        break
                                    case .authorizedAlways, .authorizedWhenInUse:
                                        
                                        let alert = UIAlertController(
                                            title: setLocale(name: "WARNING"),
                                            message: setLocale(name: "SPECIFY_DELIVERY_ADDRESS"),
                                            preferredStyle: .alert
                                        )
                                        let cancelAction = UIAlertAction(
                                            title: setLocale(name: "CANCEL"),
                                            style: .cancel,
                                            handler: { _ in
                                                alert.dismiss(animated: true)
                                            }
                                        )
                                        let mapAction = UIAlertAction(
                                            title: setLocale(name: "ON_THE_MAP"),
                                            style: .default,
                                            handler: { _ in
                                                ProgressHUD.show()
                                                
                                                DispatchQueue.main.async(execute: {
                                                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "MapAddressVC") as! MapAddressViewControllerOLD
                                                    vc.FROM_ACTIVITY = "WelcomeVC"
                                                    vc.OLD_COUNTRY = self.current_country
                                                    self.present(
                                                        vc,
                                                        animated: true,
                                                        completion: {
                                                            ProgressHUD.dismiss()
                                                        }
                                                    )
                                                })
                                            }
                                        )
                                        let manuallyAction = UIAlertAction(
                                            title: setLocale(name: "MANUALLY"),
                                            style: .default,
                                            handler: { _ in
                                                DispatchQueue.main.async(execute: {
                                                    let vc = WelcomeMapVC()
                                                    vc.modalPresentationStyle = .overFullScreen
                                                    vc.FROM_ACTIVITY = "WelcomeVC"
                                                    vc.OLD_COUNTRY = self.current_country
                                                    self.present(
                                                        vc,
                                                        animated: true,
                                                        completion: {
                                                            ProgressHUD.dismiss()
                                                        }
                                                    )
                                                })
                                            }
                                        )
                                        alert.addAction(cancelAction)
                                        alert.addAction(mapAction)
                                        alert.addAction(manuallyAction)
                                        self.present(
                                            alert,
                                            animated: true,
                                            completion: {
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                        
                                        break
                                    @unknown default:
                                        print("Location services are not enabled")
                                        ProgressHUD.dismiss()
                                    }
                                    //} else {
                                    //    print("Location services are not enabled")
                                    //    ProgressHUD.dismiss()
                                    //}
                                })
                            }
                        )
                        let estateAction = UIAlertAction(
                            title: setLocale(name: "GO_TO_ESTATE_TITLE"),
                            style: .default,
                            handler: { _ in
                                DispatchQueue.main.async(execute: {
                                    GloVar.shared.estate_back_active = false
                                    self.parentVC?.estateMainPageVC?.parentVC = self.parentVC
                                    self.parentVC?.openRealtyMainPage()
                                    
                                })
                            }
                        )
                        alert.addAction(cancelAction)
                        alert.addAction(pointsAction)
                        alert.addAction(estateAction)
                        self.present(
                            alert,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                    
                } else {
                    
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "SELECT_ACTION"),
                            message: setLocale(name: "SELECT_SECTION_FOR_COUNTRY"),
                            preferredStyle: .alert
                        )
                        let cancelAction = UIAlertAction(
                            title: setLocale(name: "CANCEL"),
                            style: .cancel,
                            handler: { _ in
                                alert.dismiss(animated: true)
                            }
                        )
                        let pointsAction = UIAlertAction(
                            title: setLocale(name: "POINTS_BUTTON"),
                            style: .default,
                            handler: { _ in
                                ProgressHUD.show()
                                
                                DispatchQueue.main.async(execute: {
                                    //if CLLocationManager.locationServicesEnabled() {
                                    switch CLLocationManager.authorizationStatus() {
                                    case .notDetermined:
                                        self.locationManager.requestAlwaysAuthorization()
                                        ProgressHUD.dismiss()
                                        break
                                    case .restricted, .denied:
                                        
                                        let alert = UIAlertController(
                                            title: setLocale(name: "WARNING"),
                                            message: setLocale(name: "SPECIFY_DELIVERY_ADDRESS"),
                                            preferredStyle: .alert
                                        )
                                        let cancelAction = UIAlertAction(
                                            title: setLocale(name: "CANCEL"),
                                            style: .cancel,
                                            handler: { _ in
                                                alert.dismiss(animated: true)
                                            }
                                        )
                                        let mapAction = UIAlertAction(
                                            title: setLocale(name: "ON_THE_MAP"),
                                            style: .default,
                                            handler: { _ in
                                                ProgressHUD.show()
                                                
                                                
                                                let alert = UIAlertController(
                                                    title: setLocale(name: "WARNING"),
                                                    message: setLocale(name: "NO_LOCATION_ACCESS"),
                                                    preferredStyle: .alert
                                                )
                                                let cancelAction = UIAlertAction(
                                                    title: setLocale(name: "CANCEL"),
                                                    style: .cancel,
                                                    handler: { _ in
                                                        alert.dismiss(animated: true)
                                                    }
                                                )
                                                let settingsAction = UIAlertAction(
                                                    title: setLocale(name: "SETTINGS"),
                                                    style: .default,
                                                    handler: { _ in
                                                        if let url = URL(string: UIApplication.openSettingsURLString) {
                                                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                                                        }
                                                    }
                                                )
                                                let continueAction = UIAlertAction(
                                                    title: setLocale(name: "TO_CONTINUE"),
                                                    style: .default,
                                                    handler: { _ in
                                                        DispatchQueue.main.async(execute: {
                                                            let vc = WelcomeMapVC()
                                                            vc.modalPresentationStyle = .overFullScreen
                                                            vc.FROM_ACTIVITY = "WelcomeVC"
                                                            vc.OLD_COUNTRY = self.current_country
                                                            self.present(
                                                                vc,
                                                                animated: true,
                                                                completion: {
                                                                    ProgressHUD.dismiss()
                                                                }
                                                            )
                                                        })
                                                    }
                                                )
                                                alert.addAction(cancelAction)
                                                alert.addAction(settingsAction)
                                                alert.addAction(continueAction)
                                                self.present(
                                                    alert,
                                                    animated: true,
                                                    completion: {
                                                        ProgressHUD.dismiss()
                                                    }
                                                )
                                            }
                                        )
                                        let manuallyAction = UIAlertAction(
                                            title: setLocale(name: "MANUALLY"),
                                            style: .default,
                                            handler: { _ in
                                                DispatchQueue.main.async(execute: {
                                                    let vc = WelcomeMapVC()
                                                    vc.modalPresentationStyle = .overFullScreen
                                                    vc.FROM_ACTIVITY = "WelcomeVC"
                                                    vc.OLD_COUNTRY = self.current_country
                                                    self.present(
                                                        vc,
                                                        animated: true,
                                                        completion: {
                                                            ProgressHUD.dismiss()
                                                        }
                                                    )
                                                })
                                            }
                                        )
                                        alert.addAction(cancelAction)
                                        alert.addAction(mapAction)
                                        alert.addAction(manuallyAction)
                                        self.present(
                                            alert,
                                            animated: true,
                                            completion: {
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                        
                                        break
                                    case .authorizedAlways, .authorizedWhenInUse:
                                        
                                        let alert = UIAlertController(
                                            title: setLocale(name: "WARNING"),
                                            message: setLocale(name: "SPECIFY_DELIVERY_ADDRESS"),
                                            preferredStyle: .alert
                                        )
                                        let cancelAction = UIAlertAction(
                                            title: setLocale(name: "CANCEL"),
                                            style: .cancel,
                                            handler: { _ in
                                                alert.dismiss(animated: true)
                                            }
                                        )
                                        let mapAction = UIAlertAction(
                                            title: setLocale(name: "ON_THE_MAP"),
                                            style: .default,
                                            handler: { _ in
                                                ProgressHUD.show()
                                                
                                                DispatchQueue.main.async(execute: {
                                                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "MapAddressVC") as! MapAddressViewControllerOLD
                                                    vc.OLD_COUNTRY = self.current_country
                                                    vc.FROM_ACTIVITY = "WelcomeVC"
                                                    self.present(
                                                        vc,
                                                        animated: true,
                                                        completion: {
                                                            ProgressHUD.dismiss()
                                                        }
                                                    )
                                                })
                                            }
                                        )
                                        let manuallyAction = UIAlertAction(
                                            title: setLocale(name: "MANUALLY"),
                                            style: .default,
                                            handler: { _ in
                                                DispatchQueue.main.async(execute: {
                                                    let vc = WelcomeMapVC()
                                                    vc.modalPresentationStyle = .overFullScreen
                                                    vc.FROM_ACTIVITY = "WelcomeVC"
                                                    vc.OLD_COUNTRY = self.current_country
                                                    self.present(
                                                        vc,
                                                        animated: true,
                                                        completion: {
                                                            ProgressHUD.dismiss()
                                                        }
                                                    )
                                                })
                                            }
                                        )
                                        alert.addAction(cancelAction)
                                        alert.addAction(mapAction)
                                        alert.addAction(manuallyAction)
                                        self.present(
                                            alert,
                                            animated: true,
                                            completion: {
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                        
                                        break
                                    @unknown default:
                                        print("Location services are not enabled")
                                        ProgressHUD.dismiss()
                                    }
                                    //} else {
                                    //    print("Location services are not enabled")
                                    //    ProgressHUD.dismiss()
                                    //}
                                })
                            }
                        )
                        let estateAction = UIAlertAction(
                            title: setLocale(name: "OVERSEAS_ESTATE"),
                            style: .default,
                            handler: { _ in
                                DispatchQueue.main.async(execute: {
                                    GloVar.shared.estate_back_active = false
                                    self.parentVC!.estateMainPageVC?.parentVC = self.parentVC
                                    self.parentVC!.openRealtyMainPage()
                                })
                                //                                DispatchQueue.main.async(execute: {
                                //                                    let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "WelcomeBottomSheetEstateCountryListVC") as! WelcomeBottomSheetEstateCountryListViewController
                                //                                    smallVC.parentVC = self
                                //                                    smallVC.transitioningDelegate = self
                                //                                    smallVC.modalPresentationStyle = .custom
                                //                                    self.present(smallVC, animated: true, completion: nil)
                                //                                })
                            }
                        )
                        alert.addAction(cancelAction)
                        alert.addAction(pointsAction)
                        alert.addAction(estateAction)
                        self.present(
                            alert,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                    
                }
                
            }
        }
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
    func reloadWelcome() {
        ProgressHUD.show()
        
        let country = Country()
        self.current_country = country.getCurrentCountry()
        
        if self.current_country?["iso"] == nil {
            let estateCountry = CountryEstate()
            self.current_country = estateCountry.getCurrentCountry()
        }
        
        DispatchQueue.main.async(execute: {
            if let flag_url = self.current_country?["flag"] as? String {
                self.topFlagImageView.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
            }
            self.topFlagNameLabel.text = self.current_country?["name"] as? String
            
            let language = Language()
            
            if let jsonData = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE).data(using: .utf8),
                let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                self.langNameLabel.text = json["name"] as? String
            }
            self.langImageView.image = UIImage(resource: .iconSelectLanguage)
        })
        
        //self.selectAddressButton.isHidden = true
        //self.selectAddressHeightConstraint.constant = 0
        //self.selectCountryBottomConstraint.constant = 16
        DispatchQueue.main.async(execute: {
            self.selectAddressButton.setTitle(setLocale(name: "WAIT"), for: .normal)
        })
        
        self.getSettingsFromServer()
    }
    
    func getSettingsFromServer() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS = settings_data
                
                // Сохранение языка
                self.getLanguageListFromServer()
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getLanguageListFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                let language = Language()
                self.current_language_list = language.getSavedCurrentLanguageList()
                
                if self.current_language_list?.count == 0 {
                    self.showErrorAlert(error: "No languages in saved country")
                }
                DispatchQueue.main.async(execute: {
//                    if self.current_language_list?.count == 1 {
//                        self.selectLanguageButton.isHidden = true
//                    } else {
//                        self.selectLanguageButton.isHidden = false
//                    }
                    
                    if let jsonData = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE).data(using: .utf8),
                        let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                        self.langNameLabel.text = json["name"] as? String
                    }
                })
                

                
                let cur_lang = language.getCurrentLanguage(default_language: "")
                
                if cur_lang == "" {
                    // Установка языка страны по умолчанию
                    if lang_data.count > 0 {
                        for i in 0...lang_data.count - 1 {
                            if lang_data[i]["default"] as! Bool {
                                // Устанавливаем новый язык
                                let new_lang = lang_data[i]["url"] as! String
                                LanguageManager.setAppleLanguageTo(lang: new_lang)
                                GloVar.shared.setCurrentLocale(locale: new_lang)
                                // Возвращаем событие смены языка
                                let nc = NotificationCenter.default
                                let dataToSend = [
                                    "answer": new_lang
                                ]
                                nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                                
                                
                                language.setCurrentLanguage(language_json: lang_data[i])
                                
                                // Обновляем список стран на нужном языке
                                self.getCountryList()
                                
                                break
                            }
                        }
                    }
                } else {
                    var lang_found = false
                    if lang_data.count > 0 {
                        for i in 0...lang_data.count - 1 {
                            if lang_data[i]["url"] as! String == cur_lang {
                                // Устанавливаем новый язык
                                let new_lang = lang_data[i]["url"] as! String
                                LanguageManager.setAppleLanguageTo(lang: new_lang)
                                GloVar.shared.setCurrentLocale(locale: new_lang)
                                // Возвращаем событие смены языка
                                let nc = NotificationCenter.default
                                let dataToSend = [
                                    "answer": new_lang
                                ]
                                nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                                
                                language.setCurrentLanguage(language_json: lang_data[i])
                                
                                // Обновляем список стран на нужном языке
                                self.getCountryList()
                                
                                lang_found = true
                                break
                            }
                        }
                        
                        if lang_found == false {
                            for i in 0...lang_data.count - 1 {
                                if lang_data[i]["default"] as! Bool {
                                    // Устанавливаем новый язык
                                    let new_lang = lang_data[i]["url"] as! String
                                    LanguageManager.setAppleLanguageTo(lang: new_lang)
                                    GloVar.shared.setCurrentLocale(locale: new_lang)
                                    // Возвращаем событие смены языка
                                    let nc = NotificationCenter.default
                                    let dataToSend = [
                                        "answer": new_lang
                                    ]
                                    nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                                    
                                    language.setCurrentLanguage(language_json: lang_data[i])
                                    
                                    // Обновляем список стран на нужном языке
                                    self.getCountryList()
                                    
                                    break
                                }
                            }
                        }
                    }
                }
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getCountryList() {
        let country = Country()
        country.getCountryListFromServer(
            activity: self,
            params: "",
            success: { country_data in
                
                // Сохраняем список стран
                self.country_list = country_data
                country.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                
                // Не активирована ни одна страна
                if country_data.count == 0 {
                    // Показ уведомления об ошибке
                    self.showErrorAlert(error: setLocale(name: "NO_ACTIVE_COUNTRY"))
                    return
                }
                
                if self.current_country?["iso"] == nil {
                    let country = Country()
                    self.current_country = country.getCountryByUrl(url: DEFAULT_COUNTRY_URL)
                } else {
                    self.current_country = country.getCountryByCode(country_code: self.current_country?["iso"] as? String ?? "kz")
                }
                // Наименование страны на кнопке
                DispatchQueue.main.async(execute: {
                    if self.current_country!.keys.contains("error") {
                        self.topFlagNameLabel.text = setLocale(name: "SELECT_COUNTRY")
                        self.selectCountryButton.setTitle(setLocale(name: "SELECT_COUNTRY"), for: .normal)
                    } else {
                        self.topFlagNameLabel.text = self.current_country!["name"] as? String
//                        self.selectCountryButton.setTitle(self.current_country!["name"] as? String, for: .normal)
                        self.selectCountryButton.setTitle(setLocale(name: "CHANGE_COUNTRY"), for: .normal)
                    }
                    if let flag_url = self.current_country?["flag"] as? String {
                        self.topFlagImageView.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
                    }
                })
                
                // Проверка количества разделов
                let section = Section()
                section.getSectionListFromServer(
                    activity: self,
                    params: "",
                    success: { section_data in
                        DispatchQueue.main.async(execute: {
                            // Проверка есть ли аренда в выбранной стране
                            self.has_estate = false
                            if section_data.count > 0 {
                                for j in 0...section_data.count - 1 {
                                    if section_data[j]["key"] as! String == "estate" {
                                        if let hasEstate = section_data[j]["has_estate"] as? Bool {
                                            self.has_estate = hasEstate
                                            break
                                        }
                                    }
                                }
                            }
                            //MARK: - UALI Fix start
                            //                            if self.has_estate {
                            GloVar.shared.estate_back_active = false
                            
                            let countryEstate = CountryEstate()
                            countryEstate.saveCountryList(country_list: array_to_json_str(from: self.country_list)!)
                            countryEstate.saveCurrentCountry(country: self.current_country!)
                            
                            // Сохранение настроек
                            self.getSettingsEstateFromServer()
                            
                            // Аренда недвижимости - Автоматический переход
                            if self.has_estate {
                                self.go_to_estate = section_data.count == 1
                            } else {
                                self.go_to_estate = false
                            }
                            //MARK: - UALI Fix
//                            } else {
//                                self.go_to_estate = false
//
//                                GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: "")
//                                GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, value: "")
                                
                                //self.selectAddressHeightConstraint.constant = 51
                                //self.selectCountryBottomConstraint.constant = 83
                                //self.selectAddressButton.isHidden = false
//                            }
                            //MARK: - UALI Fix end
                            
                            // Устанавливаем надписи элементов
                            self.setCurrentText()
                            
                            ProgressHUD.dismiss()
                        })
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                )
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
    }
    
    func getSettingsEstateFromServer() {
        let settings = SettingsEstate()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS_ESTATE = settings_data
                
                self.getLanguageListEstateFromServer()
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getLanguageListEstateFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                let cur_lang = language.getCurrentLanguage(default_language: "")
                
                if cur_lang == "" {
                    // Установка языка страны по умолчанию
                    if lang_data.count > 0 {
                        for i in 0...lang_data.count - 1 {
                            if lang_data[i]["default"] as! Bool {
                                
                                language.setCurrentLanguage(language_json: lang_data[i])
                                
                                break
                            }
                        }
                    }
                } else {
                    
                    var lang_found = false
                    
                    if lang_data.count > 0 {
                        for i in 0...lang_data.count - 1 {
                            if lang_data[i]["url"] as! String == cur_lang {
                                
                                lang_found = true
                                
                                language.setCurrentLanguage(language_json: lang_data[i])
                                DispatchQueue.main.async {
                                    if let jsonData = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE).data(using: .utf8),
                                        let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                                        self.langNameLabel.text = json["name"] as? String
                                    }
                                }
                                
                                break
                            }
                        }
                        
                        if lang_found == false {
                            for i in 0...lang_data.count - 1 {
                                if lang_data[i]["default"] as! Bool {
                                    
                                    language.setCurrentLanguage(language_json: lang_data[i])
                                    DispatchQueue.main.async {
                                        if let jsonData = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE).data(using: .utf8),
                                            let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                                            self.langNameLabel.text = json["name"] as? String
                                        }
                                    }
                                    
                                    break
                                }
                            }
                        }
                    }
                }
                
                self.setCurrentText()
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.welcomeTitleLabel.text = setLocale(name: "WELCOME_TEXT")
            self.welcomeDescriptionLabel.text = setLocale(name: "WELCOME_DESCRIPTION")
            
            self.selectLanguageButton.setTitle(setLocale(name: "SELECT_LANG"), for: .normal)
            
            if self.go_to_estate {
                self.selectAddressButton.setTitle(setLocale(name: "TO_CONTINUE"), for: .normal)
            } else {
                //self.selectAddressButton.setTitle(setLocale(name: "SELECT_ADDRESS"), for: .normal)
                self.selectAddressButton.setTitle(setLocale(name: "TO_CONTINUE"), for: .normal)
            }
            
            self.selectCountryButton.setTitle(setLocale(name: "CHANGE_COUNTRY"), for: .normal)
            
            if self.current_country!.keys.contains("error") {
                self.topFlagNameLabel.text = setLocale(name: "SELECT_COUNTRY")
                self.selectCountryButton.setTitle(setLocale(name: "SELECT_COUNTRY"), for: .normal)
            } else {
                self.topFlagNameLabel.text = self.current_country!["name"] as? String
//                self.selectCountryButton.setTitle(self.current_country!["name"] as? String, for: .normal)
                if let flag_url = self.current_country?["flag"] as? String {
                    self.topFlagImageView.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
                }
                
                self.selectCountryButton.setTitle(setLocale(name: "CHANGE_COUNTRY"), for: .normal)
            }
            
            let language = Language()
            if let jsonData = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE).data(using: .utf8),
                let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                self.langNameLabel.text = json["name"] as? String
            }
            
            /*
             if GloVar.shared.getPref(key: PREF_REFERRAL_CODE, def: "") == "" {
             self.referralCodeButton.setTitle(setLocale(name: "ENTER_REFERRAL_CODE"), for: .normal)
             } else {
             self.referralCodeButton.setTitle(setLocale(name: "REFERRAL_CODE_APPLIED"), for: .normal)
             }
             */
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

extension WelcomeViewControllerOLD: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - GloVar.shared.current_bottom_sheet_height
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: GloVar.shared.current_bottom_sheet_height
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
