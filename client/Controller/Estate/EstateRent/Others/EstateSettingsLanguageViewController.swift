//
//  EstateSettingsLanguageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateSettingsCheckedCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var selectButton: MKButton!
    @IBAction func selectButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectButton.rippleDuration) {
            self.vc?.performSegueToReturnBack()
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateSettingsLanguageViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateSettingsLanguageViewController?
}

class EstateSettingsCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var selectButton: MKButton!
    @IBAction func selectButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectButton.rippleDuration) {
            
            let language = Language()
            language.setCurrentLanguage(language_json: self.field!)
            
            let new_lang = language.getCurrentLanguage(default_language: DEFAULT_LOCALE)
            
            // Устанавливаем новый язык
            LanguageManager.setAppleLanguageTo(lang: new_lang)
            GloVar.shared.setCurrentEstateLocale(locale: new_lang)
            
            
            let country = Country()
            country.getCountryListFromServer(activity: self.vc!,
                                             params: "",
                                             success: { country_data in
                // Сохраняем список стран
                country.saveCountryList(country_list: array_to_json_str(from: country_data)!)
            },
                                            error: {  _ in }
            )
            
            let countryEstate = CountryEstate()
            countryEstate.getCountryListFromServer(activity: self.vc!,
                                             params: "",
                                             success: { country_data in
                
                // Сохраняем список стран
                countryEstate.saveCountryList(country_list: array_to_json_str(from: country_data)!)
            },
                                            error: {  _ in }
            )
            
            
            // Возвращаем событие смены языка
            let nc = NotificationCenter.default
            let dataToSend = [
                "answer": new_lang
            ]
            nc.post(name: NSNotification.Name(BROADCAST_ESTATE_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
            
            self.vc?.performSegueToReturnBack()
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateSettingsLanguageViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateSettingsLanguageViewController?
}

class EstateSettingsLanguageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateSettingsLanguageVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    var FROM_ACTIVITY = ""
    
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
        
        self.refreshLanguageList()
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
        
        if self.FROM_ACTIVITY == "EstateSettingsVC" {
            let profile = ProfileEstate()
            let cabinet_token = profile.getCabinetToken()
            if cabinet_token == "" {
                self.backFunction()
                return
            }
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "LANGUAGE")
        })
    }
    
    func refreshLanguageList() {
        let language = Language()
        let current_locale = language.getCurrentLanguage(default_language: DEFAULT_LOCALE)
        self.LIST = Array<[String: Any]>()
        
        //let language_list = language.getSavedCurrentLanguageList()

        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: { lang_data in
                DispatchQueue.main.async(execute: {
                    var language_list = lang_data
                    language.saveLanguageList(language_list: array_to_json_str(from: language_list)!)
                    
                    let countryIso = Country().getCurrentCountry()["iso"] as? String
                    let currentLocaleToCheck = (countryIso == "kz") ? "kk" : current_locale

                    if let index = language_list.firstIndex(where: { $0["url"] as? String == currentLocaleToCheck }) {
                        var preferredItem = language_list.remove(at: index)
                        language_list.insert(preferredItem, at: 0)
                    }
                    
                    if language_list.count > 0 {
                        for i in 0...language_list.count - 1 {
                            var item = language_list[i]
                            
                            item["height"] = CGFloat(50) as Any
                            if item["url"] as! String == current_locale {
                                item["cell"] = "lang_check_cell" as Any
                            } else {
                                item["cell"] = "lang_cell" as Any
                            }
                            self.LIST.append(item)
                        }
                    }
                    self.table_view.reloadData()
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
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
      
        if row["cell"] as! String == "lang_check_cell" {
            (cell as! EstateSettingsCheckedCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! EstateSettingsCell).refreshField(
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

