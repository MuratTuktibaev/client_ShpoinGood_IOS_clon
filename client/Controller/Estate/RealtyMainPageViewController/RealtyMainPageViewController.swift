//
//  RealtyMainPageViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import InfiniteScrolling
import BonsaiController
//import YandexMobileMetrica

class RealtyMainPageViewController: UIViewController {
    
    
    let ACTIVITY_NAME = "RealtyMainPageVC"
    
    var IS_SHOWN = false
    
    var country_list = Array<[String: Any]>()
    var current_country = [String: Any]()
    
    var can_refresh = true
    weak var parentVC: LaunchViewController?
    var fromMainYaberry = false
    
    let myStoryboard = UIStoryboard(name: "Main", bundle: nil)
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    
    let refresh_control = UIRefreshControl()
    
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
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
        
        self.table_view.register(UINib(nibName: "RealtySelectKindCell", bundle: nil), forCellReuseIdentifier: "realty_select_kind_cell")
        self.table_view.register(UINib(nibName: "RealtyMainNothingEstateCell", bundle: nil), forCellReuseIdentifier: "realty_nothing_estate_cell")
        self.table_view.register(UINib(nibName: "RealtyMainChangeAddressCell", bundle: nil), forCellReuseIdentifier: "realty_change_address_cell")
        self.table_view.register(UINib(nibName: "RealtyMainSectionWithPointCell", bundle: nil), forCellReuseIdentifier: "realty_section_with_point_list_cell")
        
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
        
        
        // Отправляем FCM токен
        self.sendDevice()
        
        // Проверяем на обновление
        self.checkAppVersion()
        
        self.loadMain()
        
        if GloVar.shared.getPref(key: PREF_SHOW_ESTATE_WELCOME, def: "") == "" {
            DispatchQueue.main.async(execute: {
                let vc = self.myStoryboard.instantiateViewController(withIdentifier: "EstateWelcomeVC") as! EstateWelcomeViewController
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
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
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
        DispatchQueue.main.async(execute: {
            let deliveryCountry = Country()
            let estateCountry = CountryEstate()
            
            if estateCountry.getCurrentCountry()["name"] as? String == deliveryCountry.getCurrentCountry()["name"] as? String  {
                if let nav = self.navigationController {
                    nav.popViewController(animated: true)
                    return
                } else {
                    self.dismiss(animated: true)
                }
            }
            
            let alert = UIAlertController(
                title: setEstateLocale(name: "WARNING"),
                message: setEstateLocale(name: "ALERT_CHANGE_COUNTRY"),
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: setEstateLocale(name: "CHANGE_COUNTRY"),
                style: .default,
                handler: { _ in
                    
                    let profile = ProfileEstate()
                    profile.saveCabinetToken(token: "")
                    self.sendDevice()
                    GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: GloVar.shared.getPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, def: ""))
                    
                    
//                    if let nav = self.navigationController {
//                        nav.popViewController(animated: true)
//                        return
//                    } else {
//                        if let parent = self.parentVC {
//                            self.parentVC?.openWelcomePage()
//                            return
//                        } else {
//                            DispatchQueue.main.async(execute: {
//                                let vc = self.myStoryboard.instantiateViewController(withIdentifier: "LaunchVC") as! LaunchViewController
////                                vc.openWelcomePage()
////                                self.present(vc, animated: true)
////                                self.present(
////                                    vc,
////                                    animated: true,
////                                    completion: {
////                                        ProgressHUD.dismiss()
////                                    }
////                                )
//                            })
//                        }
//                    }
                    self.dismiss(animated: true)
                    self.loadLaunchPage()
                }
            )
            let cancelAction = UIAlertAction(
                title: setEstateLocale(name: "TO_CANCEL"),
                style: .cancel,
                handler: nil
            )
            alert.addAction(okAction)
            alert.addAction(cancelAction)
            self.present(alert, animated: true, completion: nil)
        })
    }
    
    func loadLaunchPage() {
        GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: "")
        GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, value: "")
        
        let nc1 = NotificationCenter.default
        nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_SECTION_PAGE), object: nil, userInfo: nil)
        
        let nc2 = NotificationCenter.default
        nc2.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)
        
        let nc3 = NotificationCenter.default
        nc3.post(name: NSNotification.Name(BROADCAST_OPEN_WELCOME_PAGE), object: nil, userInfo: nil)
        
    }
    
    func showAddressBottomSheet() {
        
        DispatchQueue.main.async(execute: {
            let smallVC = self.myStoryboard.instantiateViewController(withIdentifier: "WelcomeBottomSheetEstateCountryListVC") as! WelcomeBottomSheetEstateCountryListViewController
            smallVC.secParentVC = self
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
        
        
    }
    
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "GO_TO_ESTATE_TITLE")
        })
    }
    
    var realtyData: MainRealtyData?
    
    func loadMain() {
        if self.can_refresh == false {
            return
        }
        self.LIST.removeAll()
        
        self.can_refresh = false
        
        let country = CountryEstate()
        self.country_list = country.getSavedCountryList()
        self.current_country = country.getCurrentCountry()
        
        let change_address_row = [
            "cell": "realty_change_address_cell",
            "height": CGFloat(0),
            "flag": self.current_country["flag"] as! String,
            "address": self.current_country["name"] as! String
        ] as! [String: Any]
        self.LIST.append(change_address_row)
        
        let realty_select_kind_cell = [
            "cell": "realty_select_kind_cell",
            "height": CGFloat(0)
        ] as! [String: Any]
        self.LIST.append(realty_select_kind_cell)
        
        
        ProgressHUD.show()
        let realty = Realty()
        
        realty.getMainFromServer(activity: self,
                                 params: "",
                                 success: { item_data in
            let dispatchGroup = DispatchGroup()
            
            self.realtyData = item_data
            
            if item_data.day.count > 0 {
                dispatchGroup.enter()
                self.loadSectionWithPointList(section_list: item_data.day,
                                              type: .daily, completion: {
                    dispatchGroup.leave()
                })
                
            }
            if item_data.month.count > 0 {
                dispatchGroup.enter()
                self.loadSectionWithPointList(section_list: item_data.month,
                                              type: .longTerm, completion: {
                    dispatchGroup.leave()
                })
            }
            if item_data.sales.count > 0 {
                dispatchGroup.enter()
                self.loadSectionWithPointList(section_list: item_data.sales,
                                              type: .sales, completion: {
                    dispatchGroup.leave()
                })
            }
            
            dispatchGroup.notify(queue: .main) {
                self.table_view.reloadData()
                self.refresh_control.endRefreshing()
                self.can_refresh = true
            }
            
        },
            errorMessage: { error in
            self.showErrorAlert(error: error)
            ProgressHUD.dismiss()
            self.refresh_control.endRefreshing()
            self.can_refresh = true
        })
        
       
    }
    
    
    
    func loadSectionWithPointList(section_list: [MainRealtyItem], type: RealtyType, completion: () -> ()) {
        
        let section_with_point_list_row = [
            "cell": "realty_section_with_point_list_cell",
            "height": CGFloat(0),
            "type": type,
            "section": section_list,
            "point_list": section_list
        ] as! [String: Any]
        self.LIST.append(section_with_point_list_row)
        completion()
        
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

extension RealtyMainPageViewController {
    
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
    
    func correctVersion(ver: String) -> String {
        var ver_str = ver
        let separated: [String] = ver_str.components(separatedBy: ".")
        if separated.count == 1 {
            ver_str = "1.0.000"
        } else if separated.count == 2 {
            var two = ""
            if separated[1].count == 1 {
                two = "00" + separated[1]
            } else if separated[1].count == 2 {
                two = "0" + separated[1]
            } else {
                two = separated[1]
            }
            ver_str = separated[0] + "." + two + "." + "000"
        } else {
            var two = ""
            if separated[1].count == 1 {
                two = "00" + separated[1]
            } else if separated[1].count == 2 {
                two = "0" + separated[1]
            } else {
                two = separated[1]
            }
            
            var three = ""
            if separated[2].count == 1 {
                three = "00" + separated[2]
            } else if separated[2].count == 2 {
                three = "0" + separated[2]
            } else {
                three = separated[2]
            }
            
            
            ver_str = separated[0] + "." + two + "." + three
        }
        
        return ver_str
    }
    
    func checkAppVersion() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: { settings_data in
                
                let app_version = Int(self.correctVersion(ver: FULL_APP_VERSION).replacingOccurrences(of: ".", with: ""))!
                let server_app_version = Int(self.correctVersion(ver: (settings_data["ios_version"] as! String)).replacingOccurrences(of: ".", with: ""))!
                
                GloVar.shared.SETTINGS = settings_data
                
                if server_app_version > app_version {
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: setLocale(name: "ALERT_APP_UPDATE"),
                            preferredStyle: .alert
                        )
                        let laterAction = UIAlertAction(
                            title: setLocale(name: "LATER"),
                            style: .default,
                            handler: { _ in
                                
                            }
                        )
                        let settingsAction = UIAlertAction(
                            title: setLocale(name: "TO_UPDATE"),
                            style: .default,
                            handler: { _ in
                                if let url = URL(string: settings_data["ios_link"] as! String) {
                                    
                                    DispatchQueue.main.async(execute: {
                                        UIApplication.shared.open(url)
                                    })
                                }
                            }
                        )
                        alert.addAction(laterAction)
                        alert.addAction(settingsAction)
                        self.present(alert, animated: true, completion: nil)
                    })
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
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
                
                // Установка языка страны по умолчанию
                if lang_data.count > 0 {
                    for i in 0...lang_data.count - 1 {
                        if lang_data[i]["default"] as! Bool {
                                             
                            language.setCurrentLanguage(language_json: lang_data[i])
                            
                            // Устанавливаем новый язык
                            let new_lang = lang_data[i]["url"] as! String
                            LanguageManager.setAppleLanguageTo(lang: new_lang)
                            GloVar.shared.setCurrentLocale(locale: new_lang)
                            // Возвращаем событие смены языка
                            let nc = NotificationCenter.default
                            let dataToSend = [
                                "answer": new_lang
                            ]
                            nc.post(name: NSNotification.Name(BROADCAST_ESTATE_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                            
                            break
                        }
                    }
                }

            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }

    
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
    }
    
    // Для показа уведомлений
    @objc func showNotification(notification: NSNotification) {
    }
    
    @objc func resetLanguage(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            // Устанавливает тексты заново с текущим языком
            self.setCurrentText()
            
            ProgressHUD.dismiss()
        }
    }
    
    @objc func refreshMainPage(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            self.refreshPage()
            
            ProgressHUD.dismiss()
        }
    }
    // ******************************************
    // BROADCAST (КОНЕЦ)
    // ******************************************
}

extension RealtyMainPageViewController: UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    func refreshPage() {
        DispatchQueue.main.async(execute: {
            if self.can_refresh == false {
                return
            }
            
            self.loadMain()
            
            self.can_refresh = true
        })
    }
    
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
        
        if indexPath.row < LIST.count {
            if self.LIST[indexPath.row]["height"] as! CGFloat > 0 {
                return self.LIST[indexPath.row]["height"] as! CGFloat
            } else {
                return UITableView.automaticDimension
            }
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row < LIST.count {
            let row = self.LIST[indexPath.row]
            
            let cell = tableView.dequeueReusableCell(
                withIdentifier: row["cell"] as! String,
                for: indexPath
            )
            
            switch row["cell"] as! String {
            case "realty_nothing_estate_cell":
                (cell as! RealtyMainNothingEstateCell).refreshField(field: row, index: indexPath.row, vc: self)
                break
            case "realty_change_address_cell":
                (cell as! RealtyMainChangeAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
                break
            case "realty_section_with_point_list_cell":
                (cell as! RealtyMainSectionWithPointCell).refreshField(field: row, index: indexPath.row, vc: self)
                break
            case "realty_select_kind_cell":
                (cell as! RealtySelectKindCell).refreshField(field: row, index: indexPath.row, vc: self)
                break
            default:
                break
            }
            
            return cell
        }
        return UITableViewCell()
    }
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }
        
        self.refreshPage()
    }
}

extension RealtyMainPageViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 280 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 280 /* containerViewFrame.height / (4/3) */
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
