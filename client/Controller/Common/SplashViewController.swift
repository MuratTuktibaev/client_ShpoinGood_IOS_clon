//
//  SplashViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 21.06.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SplashViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SplashVC"
    
    var IS_SHOWN = false
    
    var currentCountry: [String: Any]?
    var currentCountryLanguages: Array<[String: Any]>?
    
    var parentVC: LaunchViewController?
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        // Устанавливаем надписи элементов
        DispatchQueue.main.async(execute: {
            self.setCurrentText()
        })
        
        // Определяем страну смартфона (если ранее не установлен)
        if GloVar.shared.getPref(key: PREF_COUNTRY_CODE_PHONE, def: "") == "" {
            let country_code = Locale.current.regionCode?.lowercased()
            GloVar.shared.setPref(key: PREF_COUNTRY_CODE_PHONE, value: country_code ?? "")
        }
        
        // Отправляем на сервер запрос на получение списка стран
        DispatchQueue.main.async(execute: {
            self.refreshButton.isHidden = true
        })
        self.getCountryListFromServer()
        
        // Проверка на новую установку приложения
        if (
            GloVar.shared.getPref(key: PREF_DEVICE_ID, def: "") == "" &&
            GloVar.shared.getPref(key: PREF_DEVICE_ID_IS_NEW, def: "") == "" &&
            GloVar.shared.getPref(key: PREF_ESTATE_DEVICE_ID_IS_NEW, def: "") == ""
        ) {
//            // AppMetrica - Проверка на новую установку приложения
//            GloVar.shared.sendAppMetrica(
//                activity: self,
//                event_name: "Install",
//                point: [String: Any](),
//                offer: [String: Any](),
//                order: [String: Any]()
//            )
//            // Facebook - Проверка на новую установку приложения
//            GloVar.shared.sendFacebook(
//                activity: self,
//                event_name: "Install",
//                point: [String: Any](),
//                offer: [String: Any](),
//                order: [String: Any]()
//            )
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
    @IBOutlet weak var refreshButton: MKButton!
    @IBAction func refreshButton_Click(_ sender: Any) {
        GloVar.shared.delay(refreshButton.rippleDuration) {
            self.refreshButton.isHidden = true
            self.getCountryListFromServer()
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.refreshButton.setTitle(setLocale(name: "TO_UPDATE"), for: .normal)
    }

    func getCountryListFromServer() {
        let country = Country()
        self.currentCountry = country.getCurrentCountry()
        if !self.currentCountry!.keys.contains("error") {
            
            if self.currentCountry!["name"] is NSNull {
                
            } else {
                
                country.getCountryListFromServer(
                    activity: self,
                    params: "",
                    success: { country_data in
                        
                        // Код страны указанный в смартфоне
                        let country = Country()
                        
                        // Сохраняем список стран
                        country.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                        
                        let countryEstate = CountryEstate()
                        let estate_country = countryEstate.getCurrentCountry()
                        if estate_country.keys.contains("error") {
                            if self.currentCountry!["has_estate"] as! Bool {
                                countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                self.getSettingsEstateFromServer()
                            } else {
                                self.getSettingsFromServer()
                            }
                        } else {
                            countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                            self.getSettingsEstateFromServer()
                        }
                        
                        // Не активирована ни одна страна
                        if country_data.count == 0 {
                            self.showErrorAlert(error: setLocale(name: "NO_ACTIVE_COUNTRY"))
                            DispatchQueue.main.async(execute: {
                                self.refreshButton.isHidden = false
                            })
                            return
                        }
                        
                        self.currentCountry = country.getCountryByCode(country_code: self.currentCountry!["iso"] as! String)
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                        DispatchQueue.main.async(execute: {
                            self.refreshButton.isHidden = false
                        })
                    }
                )

                return
            }
        }
        
        country.getCountryListFromServer(
            activity: self,
            params: "",
            success: { country_data in
                
                // Код страны указанный в смартфоне
                let country = Country()
                let country_code = country.getPhoneCountryCode()
                //let country_code = "tr"
                
                // Сохраняем список стран
                country.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                let countryEstate = CountryEstate()
                countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)

                // Не активирована ни одна страна
                if country_data.count == 0 {
                    self.showErrorAlert(error: setLocale(name: "NO_ACTIVE_COUNTRY"))
                    DispatchQueue.main.async(execute: {
                        self.refreshButton.isHidden = false
                    })
                    return
                }
                
                if country_data.count == 1 {
                    // Если активна всего одна страна
                    
                    // Получаем первую (единственную) страну в списке
                    self.currentCountry = country.getCountryByIndex(index: 0)
                    if (self.currentCountry?.keys.contains("error"))! {
                        country.saveDefaultAsCurrentCountry(
                            success: {savedCountry in
                                self.currentCountry = savedCountry
                                
                                let countryEstate = CountryEstate()
                                let estate_country = countryEstate.getCurrentCountry()
                                if estate_country.keys.contains("error") {
                                    if self.currentCountry!["has_estate"] as! Bool {
                                        countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                        self.getSettingsEstateFromServer()
                                    } else {
                                        self.getSettingsFromServer()
                                    }
                                } else {
                                    countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                    self.getSettingsEstateFromServer()
                                }
                                
                            },
                            wrong: {error in
                                self.showErrorAlert(error: error)
                            }
                        )
                    } else {
                        country.saveCurrentCountry(country: self.currentCountry!)
                        
                        let countryEstate = CountryEstate()
                        let estate_country = countryEstate.getCurrentCountry()
                        if estate_country.keys.contains("error") {
                            if self.currentCountry!["has_estate"] as! Bool {
                                countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                self.getSettingsEstateFromServer()
                            } else {
                                self.getSettingsFromServer()
                            }
                        } else {
                            countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                            self.getSettingsEstateFromServer()
                        }
                    }
                    
                } else {
                    // Если несколько стран в списке
                    
                    // Ищем страну смартфона в списке стран
                    self.currentCountry = country.getCountryByCode(country_code: country_code)
                    
                    if self.currentCountry!.keys.contains("error") {
                        country.saveDefaultAsCurrentCountry(
                            success: { savedCountry in
                                
                                // Запоминаем страну
                                self.currentCountry = savedCountry
                                
                                let countryEstate = CountryEstate()
                                let estate_country = countryEstate.getCurrentCountry()
                                if estate_country.keys.contains("error") {
                                    if self.currentCountry!["has_estate"] as! Bool {
                                        countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                        self.getSettingsEstateFromServer()
                                    } else {
                                        self.getSettingsFromServer()
                                    }
                                } else {
                                    countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                    self.getSettingsEstateFromServer()
                                }
                            },
                            wrong: { error in
                                self.showErrorAlert(error: error)
                            }
                        )
                    } else {
                        country.saveCurrentCountry(country: self.currentCountry!)
                        
                        let countryEstate = CountryEstate()
                        let estate_country = countryEstate.getCurrentCountry()
                        if estate_country.keys.contains("error") {
                            if self.currentCountry!["has_estate"] as! Bool {
                                countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                                self.getSettingsEstateFromServer()
                            } else {
                                self.getSettingsFromServer()
                            }
                        } else {
                            countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                            self.getSettingsEstateFromServer()
                        }
                    }
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
                DispatchQueue.main.async(execute: {
                    self.refreshButton.isHidden = false
                })
            }
        )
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
                DispatchQueue.main.async(execute: {
                    self.refreshButton.isHidden = false
                })
            }
        )
    }
    
    func getLanguageListFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: { lang_data in
                self.currentCountryLanguages = lang_data
                
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                if self.currentCountryLanguages?.count == 0 {
                    self.showErrorAlert(error: setLocale(name: "NO_COUNTRY_LANGUAGES"))
                    DispatchQueue.main.async(execute: {
                        self.refreshButton.isHidden = false
                    })
                    return
                }
                
                if (language.getCurrentLanguage(default_language: "") == "") {
                    if self.currentCountryLanguages!.count > 0 {
                        for i in 0...self.currentCountryLanguages!.count - 1 {
                            if self.currentCountryLanguages![i]["default"] as! Bool {
                                language.setCurrentLanguage(language_json: self.currentCountryLanguages![i])
                                break
                            }
                        }
                    }
                }
                
                if self.currentCountry!["name"] is NSNull {
                    // Если настроенный язык не применим в данной стране
                    //self.getCountryListFromServer()
                    self.showErrorAlert(error: setLocale(name: "NO_COUNTRY_LANGUAGES"))
                    DispatchQueue.main.async(execute: {
                        self.refreshButton.isHidden = false
                    })
                } else {
                    // Открываем следущую страницу
                    self.goToNextPage()
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
                DispatchQueue.main.async(execute: {
                    self.refreshButton.isHidden = false
                })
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
                DispatchQueue.main.async(execute: {
                    self.refreshButton.isHidden = false
                })
            }
        )
    }
    
    func getLanguageListEstateFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: { lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                if lang_data.count == 0 {
                    self.showErrorAlert(error: setLocale(name: "NO_COUNTRY_LANGUAGES"))
                    DispatchQueue.main.async(execute: {
                        self.refreshButton.isHidden = false
                    })
                    return
                }
                
                if (language.getCurrentLanguage(default_language: "") == "") {
                    if lang_data.count > 0 {
                        for i in 0...lang_data.count - 1 {
                            if lang_data[i]["default"] as! Bool {
                                language.setCurrentLanguage(language_json: lang_data[i])
                                break
                            }
                        }
                    }
                }
                
                self.getSettingsFromServer()
                
            },
            error: { error in
                self.showErrorAlert(error: error)
                DispatchQueue.main.async(execute: {
                    self.refreshButton.isHidden = false
                })
            }
        )
    }

    func goToNextPage() {
        let section = Section()
        section.getSectionListFromServer(
            activity: self,
            params: "",
            success: { section_data in
                if (
                    section_data.count > 0 &&
                    section_data[0]["key"] as! String == "estate"
                ) {
                    self.parentVC!.openEstateMainPage()
                    GloVar.shared.estate_back_active = false
                } else {
                    
                    GloVar.shared.estate_back_active = true
                    
                    // Проверяем есть ли сохраненный адрес по умолчанию
                    let geo = Geo()
                    if geo.getDefaultDeliveryAddress().keys.contains("error") {
                        // Окно приветствия
                        GloVar.shared.setPref(key: PREF_SHOW_ADDRESS_ALERT, value: "")
                        self.parentVC!.openWelcomePage()
                    } else {
                        // Очищаем устаревшие избранные
                        let favorite = Favorite()
                        let favorite_list = favorite.getSavedFavoriteList()
                        var new_favorite_list = Array<[String: Any]>()
                        if favorite_list.count > 0 {
                            for i in 0...favorite_list.count - 1 {
                                if (
                                    favorite_list[i].keys.contains("country") &&
                                    favorite_list[i].keys.contains("city")
                                ) {
                                    new_favorite_list.append(favorite_list[i])
                                }
                            }
                        }
                        favorite.saveFavoriteList(favorite_list: new_favorite_list)
                        
                        // Главная страница
                        GloVar.shared.setPref(key: PREF_SHOW_ADDRESS_ALERT, value: "1")
                        self.parentVC!.openMainPage()
                    }
                }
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
