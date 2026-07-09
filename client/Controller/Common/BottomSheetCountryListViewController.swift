//
//  BottomSheetListViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetCountryListCheckedCell: UITableViewCell {
    
    @IBOutlet weak var nameCountryLabel: UILabel!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {

            //self.vc?.parentVC?.current_country = self.field!
            //self.vc?.parentVC?.changeFlag()
            self.vc?.performSegueToReturnBack()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetCountryListViewController) {
        DispatchQueue.main.async(execute: {
            self.nameCountryLabel.text = field["name"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: BottomSheetCountryListViewController?
}

class BottomSheetCountryListCell: UITableViewCell {
    @IBOutlet weak var nameCountryLabel: UILabel!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {
            
            let country = Country()
            country.getCountryListByUrlFromServer(
                activity: self.vc!,
                url: self.field!["domain_api"] as! String + country.COUNTRY_REQUEST_PATH,
                params: "",
                success: { country_data in
                    DispatchQueue.main.async(execute: {
                        
                        if country_data.count > 0 {
                            for i in 0...country_data.count - 1 {
                                if self.field!["iso"] as! String == country_data[i]["iso"] as! String {
                                    
                                    ProgressHUD.show()
                                    
                                    let current_country = self.field!
                                    
                                    let country = Country()
                                    country.getCountryListByUrlFromServer(
                                        activity: self.vc!,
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
                                                                activity: self.vc!,
                                                                params: "",
                                                                success: {settings_data in
                                                                    GloVar.shared.SETTINGS = settings_data
                                                                    
                                                                    let language = Language()
                                                                    language.getLanguageListFromServer(
                                                                        activity: self.vc!,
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
                                                                                activity: self.vc!,
                                                                                params: "",
                                                                                success: { section_data in
                                                                                    DispatchQueue.main.async(execute: {

                                                                                        self.vc?.parentVC?.current_country = country_data[i]
                                                                                        //self.vc?.parentVC?.getSettingsFromServer()
                                                                                        self.vc?.parentVC?.changeFlag()
                                                                                        self.vc?.parentVC?.setCurrentText()
                                                                                        self.vc?.performSegueToReturnBack()
                                                                                        ProgressHUD.dismiss()

                                                                                    })
                                                                                },
                                                                                error: { error in
                                                                                    self.vc!.showErrorAlert(error: error)
                                                                                    ProgressHUD.dismiss()
                                                                                }
                                                                            )
                                                                        },
                                                                        error: {error in
                                                                            self.vc!.showErrorAlert(error: error)
                                                                            ProgressHUD.dismiss()
                                                                        }
                                                                    )
                                                                },
                                                                error: {error in
                                                                    self.vc!.showErrorAlert(error: error)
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
                                            self.vc!.showErrorAlert(error: error)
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
                    self.vc!.showErrorAlert(error: error)
                }
            )
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetCountryListViewController) {
        DispatchQueue.main.async(execute: {
            self.nameCountryLabel.text = field["name"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: BottomSheetCountryListViewController?
}

class BottomSheetCountryListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetCountryListVC"
    
    var IS_SHOWN = false
    
    var parentVC: SearchCityViewController?
    
    @IBOutlet weak var backView: UIView!
    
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
            
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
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
                self.parentVC?.backFunction()
                self.parentVC = nil
            })
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self

        // Список стран
        self.showCountryList()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func showCountryList() {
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
                        var item = country_list[i]
                        item["height"] = CGFloat(50) as Any
                        if current_country["iso"] as! String == item["iso"] as! String {
                            item["cell"] = "bottom_sheet_check_list_cell" as Any
                        } else {
                            item["cell"] = "bottom_sheet_list_cell" as Any
                        }
                        self.LIST.append(item)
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
      
        if row["cell"] as! String == "bottom_sheet_list_cell" {
            (cell as! BottomSheetCountryListCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! BottomSheetCountryListCheckedCell).refreshField(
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
