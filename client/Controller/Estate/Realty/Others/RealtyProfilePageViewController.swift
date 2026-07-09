//
//  RealtyProfilePageViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 09.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtyProfileListImageCell: UITableViewCell {
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var profileLabel: UILabel!
    
    @IBOutlet weak var profileButton: MKButton!
    @IBAction func profileButton_Click(_ sender: Any) {
        GloVar.shared.delay(profileButton.rippleDuration) {
            switch self.field!["name"] as! String {
            case "personal_data":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyProfilePersonalDataVC") as! RealtyProfilePersonalDataViewController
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
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyProfileNotificationListVC") as! RealtyProfileNotificationListViewController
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
                guard let url = URL(string: GloVar.shared.SETTINGS_ESTATE["link_about"] as! String) else {
                    return
                }
                UIApplication.shared.open(url)
                break
            case "settings":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateSettingsVC") as! EstateSettingsViewController // MARK: NEED FIX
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
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstatePartnerVC") as! EstatePartnerViewController // MARK: NEED FIX
                    vc.isRealty = true
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            default:
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: RealtyProfilePageViewController) {
        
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
    weak var vc: RealtyProfilePageViewController?
}

class RealtyProfileListCell: UITableViewCell {
    @IBOutlet weak var profileLabel: UILabel!
    
    @IBOutlet weak var profileButton: MKButton!
    @IBAction func profileButton_Click(_ sender: Any) {
        GloVar.shared.delay(profileButton.rippleDuration) {
            switch self.field!["name"] as! String {
            case "remove_account":
                DispatchQueue.main.async(execute: {
                    let alert_text = setEstateLocale(name: "ALERT_REMOVE_ACCOUNT")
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
                            
                            self.vc!.removeAccount()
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
                    self.vc!.present(alert, animated: true, completion: nil)
                })
                break
            case "exit_account":
                let profile = ProfileEstate()
                profile.saveCabinetToken(token: "")
                self.vc?.sendDevice()
                self.vc?.refreshPage()
                break
            default:
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: RealtyProfilePageViewController) {
        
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
    weak var vc: RealtyProfilePageViewController?
}

class RealtyProfilePageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyProfilePageVC"
    
    var IS_SHOWN = false
    
    var profileEmptyVC: RealtyProfileEmptyViewController?
    var profileBannedVC: RealtyProfileBannedViewController?
    var profileRemovedVC: RealtyProfileRemovedViewController?

    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var flagImage: UIImageView!
    
    var current_country: [String: Any]?
    
    @IBOutlet weak var tableBackView: UIView!
    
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
        
        self.callOperatorButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
        self.callOperatorButton.layer.borderWidth = 0.5
        
        // Устанавливаем флаг
        let country = CountryEstate()// MARK: NEED FIX
        current_country = country.getCurrentCountry()
        let flag_url = self.current_country!["flag"] as! String
        self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        // Отправляем FCM токен
        if GloVar.shared.estate_back_active == false {
            self.sendDevice()
        }

        self.view.frame = GloVar.shared.main_frame!
        // Обновление списка
        self.refreshPage()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        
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
            name: Notification.Name(rawValue: BROADCAST_ESTATE_CHANGE_LANGUAGE),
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
            let operator_number = GloVar.shared.SETTINGS_ESTATE["call_phone"] as! String
            guard let number = URL(string: "tel://" + operator_number) else {
                return
            }
            UIApplication.shared.open(number)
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
            self.headerLabel.text = setEstateLocale(name: "PROFILE")
            
            self.callOperatorButton.setTitle(setEstateLocale(name: "SUPPORT_SERVICE"), for: .normal)
        })
    }

    func sendDevice() {
        var send = false
        if GloVar.shared.getPref(key: PREF_REALTY_DEVICE_ID_IS_NEW, def: "") == "1" {
            send = true
        } else {
            if GloVar.shared.getPref(key: PREF_REALTY_DEVICE_CABINET_ID, def: "") != GloVar.shared.getPref(key: PREF_REALTY_CABINET_TOKEN, def: "") {
                send = true
            }
        }
        if send {
            
            let device = DeviceEstate() // MARK: NEED FIX 
            let device_id = device.getDeviceId()
            
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                device.sendDeviceToServer(
                    activity: self,
                    params: params,
                    success: { result in
                        GloVar.shared.setPref(key: PREF_REALTY_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_REALTY_CABINET_TOKEN, def: ""))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_REALTY_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_REALTY_CABINET_TOKEN, def: ""))
        }
    }

    func removeAccount() {
        let profile = ProfileEstate() // MARK: NEED FIX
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
        let profile = ProfileEstate()// MARK: NEED FIX
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.openEmptyForm()
        } else {
            let profile = ProfileEstate()// MARK: NEED FIX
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
                    let profile = ProfileEstate()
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
                self.profileEmptyVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtyProfileEmptyVC") as? RealtyProfileEmptyViewController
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
                self.profileBannedVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtyProfileBannedVC") as? RealtyProfileBannedViewController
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
                self.profileRemovedVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtyProfileRemovedVC") as? RealtyProfileRemovedViewController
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
                "label": setEstateLocale(name: "PERSONAL_DATA") as Any
            ] as! [String: Any]
            self.LIST.append(personal_data)

            let my_notifications = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "my_notifications" as Any,
                "image": UIImage(named: "icon_bell_unactive_black.png") as Any,
                "label": setEstateLocale(name: "NOTIFICATIONS") as Any
            ] as! [String: Any]
            self.LIST.append(my_notifications)
            
            let about_us = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "about_us" as Any,
                "image": UIImage(named: "icon_about_us_black.png") as Any,
                "label": setEstateLocale(name: "ABOUT_US") as Any
            ] as! [String: Any]
            self.LIST.append(about_us)
            
            let settings = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "settings" as Any,
                "image": UIImage(named: "icon_settings.png") as Any,
                "label": setEstateLocale(name: "SETTINGS") as Any
            ] as! [String: Any]
            self.LIST.append(settings)
            
            let partner = [
                "cell": "profile_list_image_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "partner" as Any,
                "image": UIImage(named: "icon_become_partner.png") as Any,
                "label": setEstateLocale(name: "BECOME_PARTNER") as Any
            ] as! [String: Any]
            self.LIST.append(partner)

            let remove_account = [
                "cell": "profile_list_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "remove_account" as Any,
                "label": setEstateLocale(name: "REMOVE_ACCOUNT") as Any
            ] as! [String: Any]
            self.LIST.append(remove_account)
            
            let exit_account = [
                "cell": "profile_list_cell" as Any,
                "height": CGFloat(60) as Any,
                "name": "exit_account" as Any,
                "label": setEstateLocale(name: "EXIT") as Any
            ] as! [String: Any]
            self.LIST.append(exit_account)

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
            (cell as! RealtyProfileListImageCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "profile_list_cell":
            (cell as! RealtyProfileListCell).refreshField(field: row, index: indexPath.row, vc: self)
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
