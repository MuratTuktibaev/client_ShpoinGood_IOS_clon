//
//  ProfilePageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileListImageCell: UITableViewCell {

    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var profileLabel: UILabel!
    
    @IBOutlet weak var profileButton: MKButton!
    @IBAction func profileButton_Click(_ sender: Any) {
        GloVar.shared.delay(profileButton.rippleDuration) {
            switch self.field!["name"] as! String {
            case "personal_data":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfilePersonalDataVC") as! ProfilePersonalDataViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "my_orders":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileMyOrderMainVC") as! ProfileMyOrderMainViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "bonus_program":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileBonusVC") as! ProfileBonusViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "my_notifications":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileNotificationListVC") as! ProfileNotificationListViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "my_addresses":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileMyAddressVC") as! ProfileMyAddressViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "about_us":
                if (GloVar.shared.link_about_city.isEmpty){
                    guard let url = URL(string: GloVar.shared.SETTINGS["link_about"] as! String) else {
                        return
                    }
                    UIApplication.shared.open(url)
                }else{
                    guard let url = URL(string: GloVar.shared.link_about_city) else {
                        return
                    }
                    UIApplication.shared.open(url)
                }
                
                
                break
            case "settings":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SettingsVC") as! SettingsViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "partner":
                DispatchQueue.main.async(execute: {
                    if self.vc!.autoPartner {
                        let vc = BecomePartnerVC()
                        vc.modalPresentationStyle = .overFullScreen
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    } else {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PartnerCountryVC") as! PartnerCountryViewController
                        
                        if let address = self.vc!.my_address_list.last {
                            vc.address = address
                        }
                        
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: nil
                        )
                    }
                })
                break
            case "referral":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileReferralCodeVC") as! ProfileReferralCodeViewController
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "saving_card":
                DispatchQueue.main.async(execute: {
                    let vc = ProfileSavingCardsVC()
                    let navVC = UINavigationController(rootViewController: vc)
                    navVC.modalPresentationStyle = .overFullScreen
                    self.vc!.present(
                        navVC,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "velosharing":
                DispatchQueue.main.async(execute: {
                    let vc = VelosharingHistoryVC()
                    let navVC = UINavigationController(rootViewController: vc)
                    navVC.modalPresentationStyle = .overFullScreen
                    self.vc!.present(
                        navVC,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
                //добавляем кнопки Мурат Недвижимость
                //Мои бронирования
            case "personal_data1":
                DispatchQueue.main.async(execute: {
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        DispatchQueue.main.async(execute: {
                            GloVar.shared.estate_current_main_menu = "rent_out"
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    } else {
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentMyBookingVC") as? EstateToRentMyBookingViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    }
                })
                break
                //Сдать
            case "rent_data1":
                DispatchQueue.main.async(execute: {
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        DispatchQueue.main.async(execute: {
                            GloVar.shared.estate_current_main_menu = "rent_out"
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                            //let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as? EstateGuestViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    } else {
                        DispatchQueue.main.async(execute: {
                            GloVar.shared.estate_current_main_menu = "rent_out"
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                            //let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutEmptyVC") as? EstateRentOutEmptyViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    }
                })
                break
                //Мои заявки
            case "applications_data1":
                DispatchQueue.main.async(execute: {
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        DispatchQueue.main.async(execute: {
                            GloVar.shared.estate_current_main_menu = "favorite"
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    } else {
                        DispatchQueue.main.async(execute: {
                            GloVar.shared.estate_current_main_menu = "favorite"
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                            //let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutEmptyVC") as? EstateRentOutEmptyViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    }
                })
                break
                //Продать
            case "sell_data1":
                DispatchQueue.main.async(execute: {
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as? EstateGuestViewController
//                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyMainVC") as? RealtyMainViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    } else {
                        DispatchQueue.main.async(execute: {
                            //GloVar.shared.realty_current_main_menu = "sell_out"
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyMainVC") as? RealtyMainViewController
                            //let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutEmptyVC") as? EstateRentOutEmptyViewController
                            self.vc!.present(
                                vc!,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    }
                })
                break
            default:
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfilePageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Картинка
            self.profileImage.image = self.field!["image"] as? UIImage
            
            // Наименование
            self.profileLabel.text = self.field!["label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfilePageViewController?
}

class ProfileListCell: UITableViewCell {
    @IBOutlet weak var profileLabel: UILabel!
    
    @IBOutlet weak var profileButton: MKButton!
    @IBAction func profileButton_Click(_ sender: Any) {
        GloVar.shared.delay(profileButton.rippleDuration) {
            switch self.field!["name"] as! String {
            case "remove_account":
                let alert_text = setLocale(name: "ALERT_REMOVE_ACCOUNT")
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let okAction = UIAlertAction(
                    title: "OK",
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        self.vc!.removeAccount()
                    }
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(okAction)
                alert.addAction(cancelAction)
                self.vc!.present(alert, animated: true, completion: nil)
                
                break
            case "exit_account":
                let profile = Profile()
                profile.saveCabinetToken(token: "")
                self.vc!.sendDevice()
                self.vc?.refreshPage()
                break
            default:
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfilePageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Наименование
            self.profileLabel.text = self.field!["label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfilePageViewController?
}

class ProfilePageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfilePageVC"
    
    var IS_SHOWN = false
    
    var profileEmptyVC: ProfileEmptyViewController?
    var profileBannedVC: ProfileBannedViewController?
    var profileRemovedVC: ProfileRemovedViewController?

    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var flagImage: UIImageView!
    
    var current_country: [String: Any]?
    
    @IBOutlet weak var tableBackView: UIView!
    
    var bonus_enabled = false
    var referral_available = false
    var autoPartner = false
    var velosharing = false
    var saving_card = false
    var my_address_list = Array<[String: Any]>()
    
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
            
            self.callOperatorButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.callOperatorButton.layer.borderWidth = 0.5
            
            // Устанавливаем флаг
            let country = Country()
            self.current_country = country.getCurrentCountry()
            let flag_url = self.current_country!["flag"] as! String
            self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
            
            self.velosharing = self.current_country!["has_velosharing"] as? Bool ?? false
            self.saving_card = GloVar.shared.SETTINGS["saving_card"] as? Bool ?? false
            
        })
        
        GetInfoCity()
    }
    
    //Получить Данные города Мурат
    // Устанавливаем флаг
    func GetInfoCity() {
        DispatchQueue.main.async {
            let city = City()
            let city_id = GloVar.shared.city_id
            
            if city_id > 0 {
                city.getActiveCitiesByIdFromServer(
                    activity: self,
                    city_id: city_id,
                    params: "",
                    success: { data in
                        // Здесь data — JSON объект [String: Any]
                        GloVar.shared.link_about_city = data["link_about"] as? String ?? ""
                        GloVar.shared.call_phone = data["call_phone"] as? String ?? ""
                    },
                    error: { errMsg in
                        print("Ошибка загрузки города:", errMsg)
                    }
                )
            }
        }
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        // Отправляем FCM токен
        self.sendDevice()
        
        DispatchQueue.main.async(execute: {
            self.view.frame = GloVar.shared.main_frame!
            // Обновление списка
            self.refreshPage()
        })
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        DispatchQueue.main.async(execute: {
            if self.profileEmptyVC != nil {
                self.profileEmptyVC?.removeFromParent()
            }
            self.profileEmptyVC = nil
            
            if self.profileBannedVC != nil {
                self.profileBannedVC?.removeFromParent()
            }
            self.profileBannedVC = nil
            
            if self.profileRemovedVC != nil {
                self.profileRemovedVC?.removeFromParent()
            }
            self.profileRemovedVC = nil
        })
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
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.refreshPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_REFRESH_PROFILE_PAGE),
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
    
    @objc func refreshPageBroadcast(notification: NSNotification) {
        DispatchQueue.main.async() {
            self.refreshPage()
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
            if (GloVar.shared.call_phone.isEmpty){
                let operator_number = GloVar.shared.SETTINGS["call_phone"] as! String
                guard let number = URL(string: "tel://" + operator_number) else {
                    return
                }
                UIApplication.shared.open(number)
            }else{
                let operator_number = GloVar.shared.call_phone
                guard let number = URL(string: "tel://" + operator_number) else {
                    return
                }
                UIApplication.shared.open(number)
            }
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.headerLabel.text = setLocale(name: "PROFILE")
        self.callOperatorButton.setTitle(setLocale(name: "SUPPORT_SERVICE"), for: .normal)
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

    func removeAccount() {
        let profile = Profile()
        profile.removeProfileOnServer(
            activity: self,
            params: "",
            success: {remove_account in
                self.refreshPage()
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }

    func refreshPage() {
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.openEmptyForm()
        } else {
            let settings = Settings()
            settings.getSettingsListFromServer(
                activity: self,
                params: "",
                success: { settings_data in
                    GloVar.shared.SETTINGS = settings_data
                    
                    self.autoPartner = settings_data["enabled_partner_register"] as! Bool
                    self.saving_card = settings_data["saving_card"] as? Bool ?? false
                },
                error: {error in
                    self.showErrorAlert(error: error)
                }
            )
            
            // Устанавливаем флаг
            let country = Country()
            self.current_country = country.getCurrentCountry()
            let flag_url = self.current_country!["flag"] as! String
            self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
            self.velosharing = self.current_country!["has_velosharing"] as? Bool ?? false
            
            
            let profile = Profile()
            profile.getProfileAddressListFromServer(
                activity: self,
                params: "",
                success: { address_data in
                    self.my_address_list = address_data
                },
                error: {error in
                    
                }
            )
            profile.getProfilePersonalDataFromServer(
                activity: self,
                params: "",
                success: {personal_data in
                    switch personal_data["status"] as! String {
                    case "active":
                        profile.getProfilePersonalDataFromServer(
                            activity: self,
                            params: "",
                            success: { personal_data in
                                self.bonus_enabled = personal_data["bonus_enabled"] as! Bool
                                self.referral_available = personal_data["referral_available"] as! Bool
                                self.openProfileList()
                            },
                            error: { error in
                                self.showErrorAlert(error: error)
                            }
                        )
                        break
                    case "banned":
                        self.openBannedForm()
                        break
                    case "removed":
                        self.openRemovedForm(restore_date: personal_data["restore_date"] as! String)
                        break
                    case "removed_forever":
                        profile.saveCabinetToken(token: "")
                        self.sendDevice()
                        self.openEmptyForm()
                        break
                    default:
                        break
                    }
                },
                error: {error in
                    self.showErrorAlert(error: error)
                    let profile = Profile()
                    profile.saveCabinetToken(token: "")
                    self.sendDevice()
                    self.refreshPage()
                }
            )
        }
    }
    
    func openEmptyForm() {
        DispatchQueue.main.async(execute: {
            /*
            if GloVar.shared.mainVC!.profilePageVC == nil {
                return
            }
            */
            
            self.clearProfileList()
            self.clearBannedForm()
            self.clearRemovedForm()
            self.flagImage.isHidden = true
            
            if self.profileEmptyVC == nil {
                self.profileEmptyVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileEmptyVC") as? ProfileEmptyViewController
                self.profileEmptyVC?.parentVC = self
                self.profileEmptyVC!.view.alpha = 0
                self.profileEmptyVC!.view.frame = self.tableBackView.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.profileEmptyVC!.view)
                        self.profileEmptyVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }
    
    func openBannedForm() {
        DispatchQueue.main.async(execute: {
            /*
            if GloVar.shared.mainVC!.profilePageVC == nil {
                return
            }
            */
            
            self.clearProfileList()
            self.clearEmptyForm()
            self.clearRemovedForm()
            self.flagImage.isHidden = false
            
            if self.profileBannedVC == nil {
                self.profileBannedVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileBannedVC") as? ProfileBannedViewController
                self.profileBannedVC?.parentVC = self
                self.profileBannedVC!.view.alpha = 0
                self.profileBannedVC!.view.frame = self.tableBackView.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.profileBannedVC!.view)
                        self.profileBannedVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }
    
    func openRemovedForm(restore_date: String) {
        DispatchQueue.main.async(execute: {
            /*
            if GloVar.shared.mainVC!.profilePageVC == nil {
                return
            }
            */
            
            self.clearProfileList()
            self.clearEmptyForm()
            self.clearBannedForm()
            self.flagImage.isHidden = false
            
            if self.profileRemovedVC == nil {
                self.profileRemovedVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfileRemovedVC") as? ProfileRemovedViewController
                self.profileRemovedVC?.parentVC = self
                self.profileRemovedVC?.restore_date = restore_date
                self.profileRemovedVC!.view.alpha = 0
                self.profileRemovedVC!.view.frame = self.tableBackView.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.profileRemovedVC!.view)
                        self.profileRemovedVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }

    func clearProfileList() {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
        })
    }

    func clearEmptyForm() {
        DispatchQueue.main.async(execute: {
            if self.profileEmptyVC != nil {
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.profileEmptyVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.profileEmptyVC = nil
                    }
                )
            }
        })
    }
    
    func clearBannedForm() {
        DispatchQueue.main.async(execute: {
            if self.profileBannedVC != nil {
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.profileBannedVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.profileBannedVC = nil
                    }
                )
            }
        })
    }
    
    func clearRemovedForm() {
        DispatchQueue.main.async(execute: {
            if self.profileRemovedVC != nil {
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.profileRemovedVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.profileRemovedVC = nil
                    }
                )
            }
        })
    }

    func openProfileList() {
        DispatchQueue.main.async(execute: {
            
            self.saving_card = GloVar.shared.SETTINGS["saving_card"] as? Bool ?? false
            
            self.clearEmptyForm()
            self.clearBannedForm()
            self.clearRemovedForm()
            self.flagImage.isHidden = false
            
            // Show profile list
            self.LIST = Array<[String: Any]>()
            
            let personal_data = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "personal_data" as Any,
                "image": UIImage(named: "icon_personal_data_black.png") as Any,
                "label": setLocale(name: "PERSONAL_DATA") as Any
            ] as! [String: Any]
            self.LIST.append(personal_data)
            
            let my_orders = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "my_orders" as Any,
                "image": UIImage(named: "icon_my_orders_black.png") as Any,
                "label": setLocale(name: "MY_ORDERS") as Any
            ] as! [String: Any]
            self.LIST.append(my_orders)
            
            if self.velosharing {
                let velosharing = [
                    "cell": "profile_list_image_cell" as Any,
                    "height": CGFloat(60) as Any,
                    "name": "velosharing" as Any,
                    "image": UIImage(resource: .profileIconVelosharing) as Any,
                    "label": setLocale(name: "VELOSHARING") as Any
                ] as! [String: Any]
                
                self.LIST.append(velosharing)
            }
            
            if self.bonus_enabled {
                let bonus_program = [
                    "cell": "profile_list_image_cell" as Any,
                    "height": CGFloat(60) as Any,
                    "name": "bonus_program" as Any,
                    "image": UIImage(named: "icon_bonus_black.png") as Any,
                    "label": setLocale(name: "BONUS_PROGRAM") as Any
                ] as! [String: Any]
                self.LIST.append(bonus_program)
            }

            let my_notifications = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "my_notifications" as Any,
                "image": UIImage(named: "icon_bell_unactive_black.png") as Any,
                "label": setLocale(name: "NOTIFICATIONS") as Any
            ] as! [String: Any]
            self.LIST.append(my_notifications)
            
            if self.saving_card {
                let saving_card = [
                    "cell": "profile_list_image_cell" as Any,
                    "height": CGFloat(60) as Any,
                    "name": "saving_card" as Any,
                    "image": UIImage(resource: .profileIconSavingCard) as Any,
                    "label": setLocale(name: "SAVED_CARDS") as Any
                ] as! [String: Any]
                
                self.LIST.append(saving_card)
            }
            
            let my_addresses = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "my_addresses" as Any,
                "image": UIImage(named: "icon_my_addresses_black.png") as Any,
                "label": setLocale(name: "MY_ADDRESSES") as Any
            ] as! [String: Any]
            self.LIST.append(my_addresses)
            
            let about_us = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "about_us" as Any,
                "image": UIImage(named: "icon_about_us_black.png") as Any,
                "label": setLocale(name: "ABOUT_US") as Any
            ] as! [String: Any]
            self.LIST.append(about_us)
            
            let settings = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "settings" as Any,
                "image": UIImage(named: "icon_settings.png") as Any,
                "label": setLocale(name: "SETTINGS") as Any
            ] as! [String: Any]
            self.LIST.append(settings)
            
            let partner = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "partner" as Any,
                "image": UIImage(named: "icon_become_partner.png") as Any,
                "label": setLocale(name: "BECOME_PARTNER") as Any
            ] as! [String: Any]
            self.LIST.append(partner)
            
            if self.referral_available {
                let referral = [
                    "cell": "profile_list_image_cell" as Any,
                    "height": CGFloat(60) as Any,
                    "name": "referral" as Any,
                    "image": UIImage(named: "icon_burn_black.png") as Any,
                    "label": setLocale(name: "ENTER_REFERRAL_CODE") as Any
                ] as! [String: Any]
                self.LIST.append(referral)
            }

            let remove_account = [
                "cell": "profile_list_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "remove_account" as Any,
                "label": setLocale(name: "REMOVE_ACCOUNT") as Any
            ] as! [String: Any]
            self.LIST.append(remove_account)
            
            let exit_account = [
                "cell": "profile_list_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "exit_account" as Any,
                "label": setLocale(name: "EXIT") as Any
            ] as! [String: Any]
            self.LIST.append(exit_account)
            
            //Мурат добавил на недвижимость
            //Мои бронирования
            let personal_data1 = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "personal_data1",
                "image": UIImage(named: "icon_personal_data_black.png") as Any,
                "label": "Мои бронирования"
            ] as! [String: Any]
            self.LIST.append(personal_data1)
            
            //Сдать
            let rent_data1 = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "rent_data1",
                "image": UIImage(named: "icon_my_orders_black.png") as Any,
                "label": setLocale(name: "RENT_OUT") as Any
            ] as! [String: Any]
            self.LIST.append(rent_data1)
//            
//            //Мои заявки
//            let applications_data1 = [
//                "cell": "profile_list_image_cell" as Any,
//                "height": CGFloat(60) as Any,
//                "name": "applications_data1",
//                "image": UIImage(named: "icon_bonus_black.png") as Any,
//                "label": setLocale(name: "MY_APPLICATIONS") as Any
//            ] as! [String: Any]
//            self.LIST.append(applications_data1)
            
//            //Продать
//            let sell_data1 = [
//                "cell": "profile_list_image_cell" as Any,
//                "height": CGFloat(60) as Any,
//                "name": "sell_data1",
//                "image": UIImage(named: "icon_bell_unactive_black.png") as Any,
//                "label": setLocale(name: "SELL") as Any
//            ] as! [String: Any]
//            self.LIST.append(sell_data1)

            self.table_view.reloadData()
        })
    }
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.LIST.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if self.LIST[indexPath.row]["height"] as! CGFloat > 0 {
            return self.LIST[indexPath.row]["height"] as! CGFloat
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        switch row["cell"] as! String {
        case "profile_list_image_cell":
            (cell as! ProfileListImageCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "profile_list_cell":
            (cell as! ProfileListCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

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
