//
//  ExtraCountryListViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 14.11.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ExtraCountryListCheckedCell: UITableViewCell {
    @IBOutlet weak var flagImageView: UIImageView!
    @IBOutlet weak var nameCountryLabel: UILabel!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.selectCountry(current_country: self.field!, is_current: true)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ExtraCountryListViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.flagImageView.downloaded(
                from: self.field!["flag"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png"
            )
            
            self.nameCountryLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ExtraCountryListViewController?
}

class ExtraCountryListCell: UITableViewCell {
    @IBOutlet weak var flagImageView: UIImageView!
    @IBOutlet weak var nameCountryLabel: UILabel!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.selectCountry(current_country: self.field!, is_current: false)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ExtraCountryListViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.flagImageView.downloaded(
                from: self.field!["flag"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png"
            )
            
            self.nameCountryLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ExtraCountryListViewController?
}

class ExtraCountryListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ExtraCountryListVC"
    
    var IS_SHOWN = false
    
    var mode_type = ""
    var from_activity = ""
    
    var OLD_COUNTRY: [String: Any]?
    var parentVC: UIViewController?
    
    @IBOutlet weak var headerLabel: UILabel!
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
        })
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
            })
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self

        // Список стран
        self.refreshCountryList()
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
        ProgressHUD.show()
        
        let current_country = self.OLD_COUNTRY!
        
        let country = Country()
        country.getCountryListByUrlFromServer(
            activity: self,
            url: current_country["domain_api"] as! String + country.COUNTRY_REQUEST_PATH,
            params: "",
            success: { country_data in
                DispatchQueue.main.async(execute: {
                    
                    if country_data.count > 0 {
                        for i in 0...country_data.count - 1 {
                            if current_country["iso"] as! String == country_data[i]["iso"] as! String {
                                
                                country.saveCurrentCountry(country: country_data[i])
                                
                                let settings = Settings()
                                settings.getSettingsListFromServer(
                                    activity: self,
                                    params: "",
                                    success: {settings_data in
                                        GloVar.shared.SETTINGS = settings_data
                                        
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
                                                                
                                                                break
                                                            }
                                                        }
                                                        
                                                        if lang_found == false {
                                                            for i in 0...lang_data.count - 1 {
                                                                if lang_data[i]["default"] as! Bool {
                                                                    
                                                                    language.setCurrentLanguage(language_json: lang_data[i])
                                                                    
                                                                    break
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                                
                                                // Проверка количества разделов
                                                let section = Section()
                                                section.getSectionListFromServer(
                                                    activity: self,
                                                    params: "",
                                                    success: { section_data in
                                                        DispatchQueue.main.async(execute: {
                                                            
                                                            if self.parentVC != nil {
                                                                self.parentVC = nil
                                                            }
                                                            self.performSegueToReturnBack()

                                                            ProgressHUD.dismiss()
                                                        })
                                                    },
                                                    error: { error in
                                                        self.showErrorAlert(error: error)
                                                        ProgressHUD.dismiss()
                                                    }
                                                )
                                            },
                                            error: {error in
                                                self.showErrorAlert(error: error)
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                    },
                                    error: {error in
                                        self.showErrorAlert(error: error)
                                        ProgressHUD.dismiss()
                                    }
                                )
                                
                                break
                            }
                        }
                    }
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "SELECT_COUNTRY")
        })
    }
    
    func refreshCountryList() {
        let country = Country()
        let current_country = country.getCurrentCountry()
        country.getCountryListFromServer(
            activity: self,
            params: "",
            success: { country_data in
                let country_list = country_data
                self.LIST = Array<[String: Any]>()
                if country_list.count > 0 {
                    for i in 0...country_list.count - 1 {
                        
                        var append_it = false
                        switch self.mode_type {
                        case "estate":
                            append_it = country_data[i]["has_estate"] as! Bool
                            break
                        case "map":
                            append_it = true
                            break
                        default:
                            break
                        }
                        
                        if append_it {
                            var item = country_list[i]
                            item["height"] = CGFloat(50) as Any
                            if current_country["iso"] as! String == item["iso"] as! String {
                                item["cell"] = "extra_country_check_list_cell" as Any
                            } else {
                                item["cell"] = "extra_country_list_cell" as Any
                            }
                            self.LIST.append(item)
                        }
                    }
                }
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func selectCountry(current_country: [String: Any], is_current: Bool) {
        switch self.mode_type {
        case "estate":
            GloVar.shared.estate_back_active = false
            self.openEstateWithCountry(select_country: current_country, is_current: is_current)
            let profile = Profile()
            profile.saveCabinetToken(token: "")
            let profileEstate = ProfileEstate()
            profileEstate.saveCabinetToken(token: "")
            break
        case "map":
            self.openMapWithCountry(select_country: current_country, is_current: is_current)
            let profile = Profile()
            profile.saveCabinetToken(token: "")
            let profileEstate = ProfileEstate()
            profileEstate.saveCabinetToken(token: "")
            break
        default:
            break
        }
    }
    
    func openEstateWithCountry(select_country: [String: Any], is_current: Bool) {
        ProgressHUD.show()
        
        let current_country = select_country
        
        let country = Country()
        let countryEstate = CountryEstate()
        country.getCountryListByUrlFromServer(
            activity: self,
            url: current_country["domain_api"] as! String + country.COUNTRY_REQUEST_PATH,
            params: "",
            success: { country_data in
                DispatchQueue.main.async(execute: {
                    
                    if country_data.count > 0 {
                        for i in 0...country_data.count - 1 {
                            if current_country["iso"] as! String == country_data[i]["iso"] as! String {
                                
                                country.saveCurrentCountry(country: country_data[i])
                                countryEstate.saveCurrentCountry(country: country_data[i])
                                
                                let settings = SettingsEstate()
                                settings.getSettingsListFromServer(
                                    activity: self,
                                    params: "",
                                    success: {settings_data in
                                        GloVar.shared.SETTINGS_ESTATE = settings_data
                                        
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
                                                                
                                                                break
                                                            }
                                                        }
                                                        
                                                        if lang_found == false {
                                                            for i in 0...lang_data.count - 1 {
                                                                if lang_data[i]["default"] as! Bool {
                                                                    
                                                                    language.setCurrentLanguage(language_json: lang_data[i])
                                                                    
                                                                    break
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                                
                                                // Проверка количества разделов
                                                let section = Section()
                                                section.getSectionListFromServer(
                                                    activity: self,
                                                    params: "",
                                                    success: { section_data in
                                                        DispatchQueue.main.async(execute: {
                                                        //MARK: - UALI FIXXX
                                                            GloVar.shared.estate_back_active = false
                                                            
                                                        
                                                            let nc3 = NotificationCenter.default
                                                            nc3.post(name: NSNotification.Name(BROADCAST_OPEN_ESTATE_MAIN_PAGE), object: nil, userInfo: nil)
                                                            
                                                            if self.parentVC != nil {
                                                                self.parentVC = nil
                                                            }
                                                            self.performSegueToReturnBack()

                                                            ProgressHUD.dismiss()
                                                        })
                                                    },
                                                    error: { error in
                                                        self.showErrorAlert(error: error)
                                                        ProgressHUD.dismiss()
                                                    }
                                                )
                                            },
                                            error: {error in
                                                self.showErrorAlert(error: error)
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                    },
                                    error: {error in
                                        self.showErrorAlert(error: error)
                                        ProgressHUD.dismiss()
                                    }
                                )
                                
                                break
                            }
                        }
                    }
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )

        /*
        do {
            let countryEstate = CountryEstate()
            countryEstate.saveCountryList(country_list: array_to_json_str(from: self.vc!.country_list)!)
            countryEstate.saveCurrentCountry(country: self.vc!.current_country)
            
            let language = Language()
            let lang_str = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE)
            let lang = try json_str_to_object(string: lang_str)
            let languageEstate = Language()
            languageEstate.setCurrentLanguage(language_json: lang)
        } catch {
            return
        }
        
        let nc1 = NotificationCenter.default
        nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_SECTION_PAGE), object: nil, userInfo: nil)

        let nc2 = NotificationCenter.default
        nc2.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)
        
        let nc3 = NotificationCenter.default
        nc3.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN_PAGE), object: nil, userInfo: nil)
        
        self.backFunction()
        */
    }
    
    func openMapWithCountry(select_country: [String: Any], is_current: Bool) {
        ProgressHUD.show()
        
        let current_country = select_country
        
        let country = Country()
        country.getCountryListByUrlFromServer(
            activity: self,
            url: current_country["domain_api"] as! String + country.COUNTRY_REQUEST_PATH,
            params: "",
            success: { country_data in
                DispatchQueue.main.async(execute: {
                    
                    if country_data.count > 0 {
                        for i in 0...country_data.count - 1 {
                            if current_country["iso"] as! String == country_data[i]["iso"] as! String {
                                
                                country.saveCurrentCountry(country: country_data[i])
                                
                                let settings = Settings()
                                settings.getSettingsListFromServer(
                                    activity: self,
                                    params: "",
                                    success: {settings_data in
                                        GloVar.shared.SETTINGS = settings_data
                                        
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
                                                                
                                                                break
                                                            }
                                                        }
                                                        
                                                        if lang_found == false {
                                                            for i in 0...lang_data.count - 1 {
                                                                if lang_data[i]["default"] as! Bool {
                                                                    
                                                                    language.setCurrentLanguage(language_json: lang_data[i])
                                                                    
                                                                    break
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                                
                                                // Проверка количества разделов
                                                let section = Section()
                                                section.getSectionListFromServer(
                                                    activity: self,
                                                    params: "",
                                                    success: { section_data in
                                                        DispatchQueue.main.async(execute: {
                                                            
                                                            self.performSegueToReturnBack()
                                                            (self.parentVC as! MainPageViewController).openMapAddress(old_country: self.OLD_COUNTRY!)
                                                            ProgressHUD.dismiss()
                                                            self.parentVC = nil
                                                        })
                                                    },
                                                    error: { error in
                                                        self.showErrorAlert(error: error)
                                                        ProgressHUD.dismiss()
                                                    }
                                                )
                                            },
                                            error: {error in
                                                self.showErrorAlert(error: error)
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                    },
                                    error: {error in
                                        self.showErrorAlert(error: error)
                                        ProgressHUD.dismiss()
                                    }
                                )
                                
                                break
                            }
                        }
                    }
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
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
      
        if row["cell"] as! String == "extra_country_list_cell" {
            (cell as! ExtraCountryListCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! ExtraCountryListCheckedCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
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
