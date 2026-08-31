//
//  SearchAddressViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SearchAddressMyCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: SearchAddressViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchAddressViewController?
}

class SearchAddressSuggestCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var addressButton: MKButton!
    @IBAction func addressButton_Click(_ sender: Any) {
        GloVar.shared.delay(addressButton.rippleDuration) {
            
            let profile = Profile()
            let favorite = Favorite()
            let country = Country()
            var country_changed = false
            let saved_country = country.getCurrentCountry()
            if self.vc!.current_country["iso"] is NSNull {
                if saved_country["iso"] is NSNull {
                    country_changed = false
                } else {
                    country_changed = true
                }
            } else {
                if saved_country["iso"] is NSNull {
                    country_changed = true
                } else {
                    if saved_country["iso"] as! String != self.vc!.current_country["iso"] as! String {
                        country_changed = true
                    }
                }
            }
            
            if (
                profile.getCabinetToken() == "" ||
                country_changed == false
            ) {
                if country_changed {
                    // Очищаем избранные
                    favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                }
                self.chooseAddress()
            } else {
                let geo = Geo()
                let query = self.field!["id"] as! String
                var params = [String: Any]()
                params["query"] = query as Any
                params["count"] = GEOCODER_ADDRESS_RESULT_COUNT as Any
                geo.getAddressByTextSuggestDetailFromServer(
                    activity: self.vc!,
                    url: self.vc!.current_country["domain_api"] as! String,
                    params: params,
                    success: { data in
                        let address = data
                        
                        DispatchQueue.main.async(execute: {
                            if address["kind"] as! String == "house" || address["kind"] as! String == "establishment" {
                                let alert_text = setLocale(name: "ALERT_CHANGE_COUNTRY_AUTH")
                                let alert = UIAlertController(
                                    title: setLocale(name: "WARNING"),
                                    message: alert_text,
                                    preferredStyle: .alert
                                )
                                let continueAction = UIAlertAction(
                                    title: setLocale(name: "TO_CONTINUE"),
                                    style: .default,
                                    handler: { _ in
                                        alert.dismiss(animated: true)
                                        
                                        // Выходим из кабинета
                                        //profile.saveCabinetToken(token: "")
                                        self.vc!.sendDevice()
                                        
                                        // Очищаем избранные
                                        favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                                        
                                        // Используем уже загруженный адрес — без повторного запроса
                                        self.chooseAddress(cachedAddress: address)
                                    }
                                )
                                let cancelAction = UIAlertAction(
                                    title: setLocale(name: "CANCEL"),
                                    style: .cancel,
                                    handler: { _ in
                                        alert.dismiss(animated: true)
                                    }
                                )
                                alert.addAction(continueAction)
                                alert.addAction(cancelAction)
                                self.vc!.present(alert, animated: true, completion: nil)
                                
                                ProgressHUD.dismiss()
                            } else {
                                // Используем уже загруженный адрес — без повторного запроса
                                self.chooseAddress(cachedAddress: address)
                            }
                        })
                    },
                    error: { error in
                        self.vc!.showErrorAlert(error: error)
                        self.vc!.timer_is_busy = false
                        self.vc!.text_changed = false
                        self.vc!.LIST = Array<[String: Any]>()
                        DispatchQueue.main.async(execute: {
                            self.vc!.table_view.reloadData()
                        })
                    }
                )
            }
        }
    }
    
    func chooseAddress(cachedAddress: [String: Any]? = nil) {
        // Если адрес уже загружен (из проверки смены страны) — используем его без повторного запроса
        if let address = cachedAddress {
            self.handleAddressResult(address)
            return
        }
        
        let suggest = self.field!
        let geo = Geo()
        let query = suggest["id"] as! String
        var params = [String: Any]()
        params["query"] = query as Any
        params["count"] = GEOCODER_ADDRESS_RESULT_COUNT as Any
        geo.getAddressByTextSuggestDetailFromServer(
            activity: self.vc!,
            url: self.vc!.current_country["domain_api"] as! String,
            params: params,
            success: { data in
                self.handleAddressResult(data)
            },
            error: { error in
                self.vc!.showErrorAlert(error: error)
                self.vc!.timer_is_busy = false
                self.vc!.text_changed = false
                self.vc!.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.vc!.table_view.reloadData()
                })
            }
        )
    }
    
    private func handleAddressResult(_ address: [String: Any]) {
        if address["kind"] as! String == "house" || address["kind"] as! String == "establishment" {
            DispatchQueue.main.async(execute: {
                self.vc!.didSelectedAddress?(address)
                self.vc!.dismiss(animated: true)
            })
        } else {
            DispatchQueue.main.async(execute: {
                self.vc!.statusTextLabel.text = setLocale(name: "ENTER_FULL_ADDRESS")
                self.vc?.findAddressTextField.text = address["short"] as? String
                
                self.vc?.findAddressTextField.becomeFirstResponder()
                let newPosition = self.vc?.findAddressTextField.endOfDocument
                self.vc?.findAddressTextField.selectedTextRange = self.vc?.findAddressTextField.textRange(from: newPosition!, to: newPosition!)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: SearchAddressViewController) {
        DispatchQueue.main.async(execute: {
            if let city = field["city"] as? String {
                self.nameLabel.text = city + ", " + (field[field["show"] as! String] as? String ?? "")
            } else {
                self.nameLabel.text = field[field["show"] as! String] as? String
            }
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchAddressViewController?
}


class SearchAddressCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var addressButton: MKButton!
    @IBAction func addressButton_Click(_ sender: Any) {
        GloVar.shared.delay(addressButton.rippleDuration) {
            
            let profile = Profile()
            let favorite = Favorite()
            let country = Country()
            var country_changed = false
            let saved_country = country.getCurrentCountry()
            if self.vc!.current_country["iso"] is NSNull {
                if saved_country["iso"] is NSNull {
                    country_changed = false
                } else {
                    country_changed = true
                }
            } else {
                if saved_country["iso"] is NSNull {
                    country_changed = true
                } else {
                    if saved_country["iso"] as! String != self.vc!.current_country["iso"] as! String {
                        country_changed = true
                    }
                }
            }
            
            if (
                profile.getCabinetToken() == "" ||
                country_changed == false
            ) {
                if country_changed {
                    // Очищаем избранные
                    favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                }
                self.chooseAddress()
            } else {
                DispatchQueue.main.async(execute: {
                    if self.field!["kind"] as! String == "house" || self.field!["kind"] as! String == "establishment" {
                        let alert_text = setLocale(name: "ALERT_CHANGE_COUNTRY_AUTH")
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: alert_text,
                            preferredStyle: .alert
                        )
                        let continueAction = UIAlertAction(
                            title: setLocale(name: "TO_CONTINUE"),
                            style: .default,
                            handler: { _ in
                                alert.dismiss(animated: true)
                                
                                // Выходим из кабинета
                                //profile.saveCabinetToken(token: "")
                                self.vc!.sendDevice()
                                
                                // Очищаем избранные
                                favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                                
                                self.chooseAddress()
                            }
                        )
                        let cancelAction = UIAlertAction(
                            title: setLocale(name: "CANCEL"),
                            style: .cancel,
                            handler: { _ in
                                alert.dismiss(animated: true)
                            }
                        )
                        alert.addAction(continueAction)
                        alert.addAction(cancelAction)
                        self.vc!.present(alert, animated: true, completion: nil)
                        
                        ProgressHUD.dismiss()
                    } else {
                        self.chooseAddress()
                    }
                })
            }
        }
    }
    
    func chooseAddress() {
        
        if self.field!["kind"] as! String == "house" || self.field!["kind"] as! String == "establishment" {
            DispatchQueue.main.async(execute: {
                self.vc!.didSelectedAddress?(self.field ?? [:])
                self.vc!.dismiss(animated: true)
            })
        } else {
            DispatchQueue.main.async(execute: {
                self.vc!.statusTextLabel.text = setLocale(name: "ENTER_FULL_ADDRESS")
                self.vc?.findAddressTextField.text = self.field!["short"] as? String
                
                self.vc?.findAddressTextField.becomeFirstResponder()
                let newPosition = self.vc?.findAddressTextField.endOfDocument
                self.vc?.findAddressTextField.selectedTextRange = self.vc?.findAddressTextField.textRange(from: newPosition!, to: newPosition!)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: SearchAddressViewController) {
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = field[field["show"] as! String] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchAddressViewController?
}

class SearchAddressViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    var didSelectedAddress: (([String: Any]) -> ())?
    
    let ACTIVITY_NAME = "SearchAddressVC"
    
    var IS_SHOWN = false
    
    var parentVC: UIViewController?
    
    var current_country = [String: Any]()
    var current_city = [String: Any]()
    var country_list = Array<[String: Any]>()

    var timer_is_busy = false
    var text_changed = false
    
    var searchTimer: Timer?
    private var searchWorkItem: DispatchWorkItem?
    var oldAddress: [String: Any] = [:]
    var FROM_ACTIVITY = ""
    var OLD_COUNTRY: [String: Any]?
    
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var findAddressTextField: UITextField!
    @IBAction func findAddressTextField_Change(_ sender: Any) {
        
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
            self.text_changed = true
            self.debounceSearch()
        })
    }
    
    @IBOutlet weak var statusTextLabel: UILabel!
    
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
            // Статус поиска
            self.statusTextLabel.text = ""
            
            let country = Country()
            self.country_list = country.getSavedCountryList()
            self.current_country = country.getCurrentCountry()
            
            // Определяем город
            let geo = Geo()
            self.current_city = geo.getSavedCurrentCity()
            
            // Поиск адреса
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.findAddressTextField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 40, height: self.findAddressTextField.frame.height))
            self.findAddressTextField.leftView = paddingLeftView
            self.findAddressTextField.leftViewMode = .always
            self.findAddressTextField.rightView = paddingRightView
            self.findAddressTextField.rightViewMode = .always
            self.findAddressTextField.layer.cornerRadius = 12
            self.findAddressTextField.layer.masksToBounds = true
            self.findAddressTextField.clipsToBounds = true
            
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            self.headerLabel.text = self.current_city["city"] as? String ?? self.current_city["name"] as? String ?? ""
            
            if self.oldAddress.count > 0 {
                self.findAddressTextField.text = self.oldAddress["short"] as? String
                self.getAddressFromServerSuggest()
            }
        })
        
        //self.flagImage.kf.setImage(with: URL(string: self.current_country["flag"] as? String ?? self.current_country["country_flag"] as? String ?? "")) //Мурат убрал по ошибке
    
        self.refreshMyAddressList()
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
        searchWorkItem?.cancel()
        self.parentVC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ТАЙМЕР (НАЧАЛО)
    // ******************************************
    @objc func timerShedule(theTimer: Timer) {
        // Legacy timer — kept for backward compatibility but debounce is now primary
        DispatchQueue.main.async(execute: {
            ProgressHUD.dismiss()
            if self.timer_is_busy == false && self.text_changed {
                if self.findAddressTextField.text!.count >= GEOCODER_MIN_SYMBOLS {
                    
                    self.timer_is_busy = true
                    self.text_changed = false
                    self.statusTextLabel.text = setLocale(name: "IN_SEARCH")
                    self.getAddressFromServerSuggest()
                }
            }
        })
    }
    
    /// Debounce поиска — запускает поиск через 0.5 сек после последнего ввода
    func debounceSearch() {
        searchWorkItem?.cancel()
        
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            ProgressHUD.dismiss()
            if self.timer_is_busy == false && self.text_changed {
                if self.findAddressTextField.text!.count >= GEOCODER_MIN_SYMBOLS {
                    self.timer_is_busy = true
                    self.text_changed = false
                    self.statusTextLabel.text = setLocale(name: "IN_SEARCH")
                    self.getAddressFromServerSuggest()
                    
                    // Таймаут: сбрасываем timer_is_busy если ответ не пришёл за 15 секунд
                    DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in
                        if self?.timer_is_busy == true {
                            self?.timer_is_busy = false
                        }
                    }
                }
            }
        }
        
        searchWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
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
            self.searchTimer?.invalidate()
            self.searchTimer = nil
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
       dismiss(animated: true)
    }

    @IBOutlet weak var findAddressClearButton: MKButton!
    @IBAction func findAddressClearButton_Click(_ sender: Any) {
        GloVar.shared.delay(findAddressClearButton.rippleDuration) {
            
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = ""
                self.findAddressTextField.text = ""
                self.timer_is_busy = false
                self.LIST = Array<[String: Any]>()
                self.table_view.reloadData()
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
            self.findAddressTextField.attributedPlaceholder = NSAttributedString(string: setLocale(name: "ENTER_ADDRESS"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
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
            let geo = Geo()
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                params["country"] = geo.getDefaultDeliveryAddress()["country"] as? String
                params["city"] = geo.getDefaultDeliveryAddress()["city"] as? String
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
                
                // Установка языка страны по умолчанию
                if lang_data.count > 0 {
                    for i in 0...lang_data.count - 1 {
                        if lang_data[i]["default"] as! Bool {
                            // Устанавливаем новый язык
                            let new_lang = lang_data[i]["url"] as! String
                            LanguageManager.setAppleLanguageTo(lang: new_lang)
                            GloVar.shared.setCurrentLocale(locale: new_lang)
                            language.setCurrentLanguage(language_json: lang_data[i])
                            
                            // Возвращаем событие смены языка
                            let nc = NotificationCenter.default
                            let dataToSend = [
                                "answer": new_lang
                            ]
                            nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                            
                            
                            DispatchQueue.main.async(execute: {
                                if (
                                    self.FROM_ACTIVITY == "WelcomeVC" ||
                                    self.FROM_ACTIVITY == "MainPageVC"
                                ) {
                                    
                                    let section = Section()
                                    section.getSectionListFromServer(
                                        activity: self,
                                        params: "",
                                        success: { section_data in
                                            
                                            DispatchQueue.main.async(execute: {
                                                
                                                var has_estate = false
                                                if section_data.count > 0 {
                                                    for j in 0...section_data.count - 1 {
                                                        if section_data[j]["key"] as! String == "estate" {
//                                                            has_estate = true
                                                            break
                                                        }
                                                    }
                                                }
                                                
                                                if has_estate {
                                                    GloVar.shared.estate_back_active = true
                                                    
                                                    let countryEstate = CountryEstate()
                                                    countryEstate.saveCountryList(country_list: array_to_json_str(from: self.country_list)!)
                                                    countryEstate.saveCurrentCountry(country: self.current_country)
                                                    
                                                    let languageEstate = LanguageEstate()
                                                    languageEstate.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                                                    self.getSettingsEstateFromServer()
                                                    
                                                    if self.FROM_ACTIVITY == "WelcomeVC" {
                                                        if section_data.count > 0 {
                                                            if section_data.count == 1 {
                                                                GloVar.shared.estate_back_active = false
                                                                
                                                                let nc = NotificationCenter.default
                                                                nc.post(name: NSNotification.Name(BROADCAST_OPEN_ESTATE_MAIN_PAGE), object: nil, userInfo: nil)
                                                            } else {
                                                                let nc = NotificationCenter.default
                                                                nc.post(name: NSNotification.Name(BROADCAST_OPEN_MAIN_PAGE), object: nil, userInfo: nil)
                                                            }
                                                        }
                                                    }
                                                    
                                                } else {
                                                    
                                                    GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: "")
                                                    GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, value: "")
                                                    
                                                    let nc = NotificationCenter.default
                                                    nc.post(name: NSNotification.Name(BROADCAST_OPEN_MAIN_PAGE), object: nil, userInfo: nil)
                                                    
                                                    self.searchTimer?.invalidate()
                                                    self.searchTimer = nil
                                                    self.parentVC?.performSegueToReturnBack()
                                                }
                                            })
                                        },
                                        error: { error in
                                            self.showErrorAlert(error: error)
                                        }
                                    )
                                }

                                if self.FROM_ACTIVITY == "ProfileMyAddressEditVC" {
                                    let nc = NotificationCenter.default
                                    nc.post(name: NSNotification.Name(BROADCAST_REFRESH_PROFILE_NEW_ADDRESS_FIELD), object: nil, userInfo: nil)
                                    
                                    self.searchTimer?.invalidate()
                                    self.searchTimer = nil
                                    self.parentVC?.performSegueToReturnBack()
                                }
                            })
                            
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

    func getSettingsEstateFromServer() {
        let settings = SettingsEstate()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS_ESTATE = settings_data
                                
                self.searchTimer?.invalidate()
                self.searchTimer = nil
                self.parentVC?.performSegueToReturnBack()

            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }

    func getAddressFromServer() {
        let geo = Geo()
        let country_name = self.current_country["name"] as! String
        let city_name = self.current_city["city"] as? String ?? self.current_city["name"] as? String ?? ""
        let query = country_name + ", " + city_name + ", " +  self.findAddressTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        var params = [String: Any]()
        params["query"] = query as Any
        params["count"] = GEOCODER_ADDRESS_RESULT_COUNT as Any
        geo.getAddressByTextFromServer(
            activity: self,
            url: self.current_country["domain_api"] as! String,
            params: params,
            success: { data in
                self.refreshAddressList(data: data)
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.timer_is_busy = false
                self.text_changed = false
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )
    }

    func getAddressFromServerSuggest() {
        let geo = Geo()
        let country_name = self.current_country["name"] as? String ?? ""
        let city_name = self.current_city["city"] as? String ?? self.current_city["name"] as? String ?? ""
        let query = country_name + ", " + city_name + ", " +  self.findAddressTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        var params = [String: Any]()
        params["query"] = query as Any
        params["count"] = GEOCODER_ADDRESS_RESULT_COUNT as Any
        geo.getAddressByTextSuggestFromServer(
            activity: self,
            url: self.current_country["domain_api"] as! String,
            params: params,
            success: { data in
                self.refreshAddressListSuggest(data: data)
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.timer_is_busy = false
                self.text_changed = false
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )
    }

    func refreshAddressList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        var ADDITIONAL_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    if (
                        data[i]["short"] is NSNull ||
                        data[i]["address"] as! String == "" ||
                        data[i]["short"] as! String == ""
                    ) {
                        
                    } else {
                        if data[i]["city"] as! String == self.current_city["city"] as! String {
                            
                            if (
                                (
                                    (data[i]["kind"] as! String != "house" || data[i]["kind"] as! String != "establishment") &&
                                    (data[i]["short"] as! String).lowercased().contains((self.findAddressTextField.text?.lowercased())!)
                                ) ||
                                data[i]["kind"] as! String == "house" || data[i]["kind"] as! String == "establishment"
                            ) {
                                var address = data[i]
                                address["cell"] = "address_cell" as Any
                                address["height"] = CGFloat(0) as Any
                                address["show"] = "short"
                                NEW_LIST.append(address)
                            }
                        } else {
                            if (
                                data[i]["kind"] as! String == "house" ||
                                data[i]["kind"] as! String == "street" ||
                                data[i]["kind"] as! String == "area" ||
                                data[i]["kind"] as! String == "district" ||
                                data[i]["kind"] as! String == "oblast" ||
                                data[i]["kind"] as! String == "province" ||
                                data[i]["kind"] as! String == "other" ||
                                data[i]["kind"] as! String == "establishment"
                            ) {
                                var address = data[i]
                                address["cell"] = "address_cell" as Any
                                address["height"] = CGFloat(0) as Any
                                address["show"] = "address"
                                ADDITIONAL_LIST.append(address)
                            }
                        }
                    }
                }
                
                self.LIST = NEW_LIST
                
                // Дополнительно
                if ADDITIONAL_LIST.count > 0 {
                    // Показываем заголовок дополнительных адресов
                    var add_header = [String: Any]()
                    add_header["cell"] = "my_header_cell" as Any
                    add_header["height"] = CGFloat(70) as Any
                    add_header["name"] = setLocale(name: "ADDITIONALLY")
                    self.LIST.append(add_header)
                    
                    // Показываем дополнительные адреса
                    for j in 0...ADDITIONAL_LIST.count - 1 {
                        self.LIST.append(ADDITIONAL_LIST[j])
                    }
                }
                
                // Мои адреса
                if self.MY_LIST.count > 0 {
                    // Показываем заголовок моих адресов
                    var my_header = [String: Any]()
                    my_header["cell"] = "my_header_cell" as Any
                    my_header["height"] = CGFloat(70) as Any
                    my_header["name"] = setLocale(name: "MY_ADDRESSES")
                    self.LIST.append(my_header)
                    
                    // Показываем мои адреса
                    for j in 0...self.MY_LIST.count - 1 {
                        var my_address = self.MY_LIST[j]
                        my_address["cell"] = "address_cell" as Any
                        my_address["height"] = CGFloat(0) as Any
                        my_address["show"] = "short"
                        self.LIST.append(my_address)
                    }
                }
                
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
                self.table_view.reloadData()
            })
            
        } else {
            
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
            })
        }
        
        self.timer_is_busy = false
        self.text_changed = false
    }

    func refreshAddressListSuggest(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    var address = data[i]
                    address["cell"] = "address_suggest_cell" as Any
                    address["height"] = CGFloat(0) as Any
                    address["show"] = "address"
                    address["city"] = address["city"] as? String
                    NEW_LIST.append(address)
                }
                
                self.LIST = NEW_LIST
                
                // Мои адреса
                if self.MY_LIST.count > 0 {
                    // Показываем заголовок моих адресов
                    var my_header = [String: Any]()
                    my_header["cell"] = "my_header_cell" as Any
                    my_header["height"] = CGFloat(70) as Any
                    my_header["name"] = setLocale(name: "MY_ADDRESSES")
                    self.LIST.append(my_header)
                    
                    // Показываем мои адреса
                    for j in 0...self.MY_LIST.count - 1 {
                        var my_address = self.MY_LIST[j]
                        my_address["cell"] = "address_cell" as Any
                        my_address["height"] = CGFloat(0) as Any
                        my_address["show"] = "short"
                        self.LIST.append(my_address)
                    }
                }
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
                self.table_view.reloadData()
            })
            
        } else {
            
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
            })
        }
        
        self.timer_is_busy = false
        self.text_changed = false
    }

    func refreshMyAddressList() {
        ProgressHUD.show()
        
        DispatchQueue.main.async(execute: {
            let profile = Profile()
            if profile.getCabinetToken() == "" {
                self.MY_LIST = Array<[String: Any]>()
                ProgressHUD.dismiss()
                
                if self.searchTimer == nil {
                    self.searchTimer = Timer.scheduledTimer(
                        timeInterval: TIMER_SEARCH_DURATION,
                        target: self,
                        selector: #selector(self.timerShedule(theTimer:)),
                        userInfo: 0,
                        repeats: true
                    )
                }
            } else {
                profile.getProfileAddressListFromServer(
                    activity: self,
                    url: self.current_country["domain_api"] as! String,
                    params: "",
                    success: {address_data in
                        self.MY_LIST = address_data
                        
                        DispatchQueue.main.async(execute: {
                            ProgressHUD.dismiss()
                            if self.searchTimer == nil {
                                self.searchTimer = Timer.scheduledTimer(
                                    timeInterval: TIMER_SEARCH_DURATION,
                                    target: self,
                                    selector: #selector(self.timerShedule(theTimer:)),
                                    userInfo: 0,
                                    repeats: true
                                )
                            }
                        })
                    },
                    error: {error in
                        //self.showErrorAlert(error: error)
                        
                        DispatchQueue.main.async(execute: {
                            ProgressHUD.dismiss()
                            if self.searchTimer == nil {
                                self.searchTimer = Timer.scheduledTimer(
                                    timeInterval: TIMER_SEARCH_DURATION,
                                    target: self,
                                    selector: #selector(self.timerShedule(theTimer:)),
                                    userInfo: 0,
                                    repeats: true
                                )
                            }
                        })
                    }
                )
            }
        })
    }

    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    var MY_LIST = Array<[String: Any]>()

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
        case "address_cell":
            (cell as! SearchAddressCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
            break
        case "address_suggest_cell":
            (cell as! SearchAddressSuggestCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
            break
        case "my_header_cell":
            (cell as! SearchAddressMyCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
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
