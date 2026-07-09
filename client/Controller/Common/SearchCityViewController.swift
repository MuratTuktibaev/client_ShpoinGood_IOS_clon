//
//  SearchCityViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 27.06.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class SearchCityCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var cityButton: MKButton!
    @IBAction func cityButton_Click(_ sender: Any) {
        GloVar.shared.delay(cityButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let geo = Geo()
                geo.saveCurrentCity(city: self.field!)
                
                let vc = self.vc?.storyboard?.instantiateViewController(withIdentifier: "SearchAddressVC") as! SearchAddressViewController
                if self.vc?.parentVC == nil {
                    vc.parentVC = self.vc
                } else {
                    vc.parentVC = self.vc?.parentVC
                }
                vc.oldAddress = self.vc?.oldAddress ?? [:]
                vc.current_country = self.vc!.current_country
                vc.FROM_ACTIVITY = self.vc!.FROM_ACTIVITY
                vc.OLD_COUNTRY = self.vc!.OLD_COUNTRY
                
                // Устанавливаем контейнер анимации
                let animationContainerView = UIView(frame: self.vc!.view.bounds)
                animationContainerView.frame = self.vc!.view.bounds
                self.vc!.view.addSubview(animationContainerView)
                UIView.transition(
                    with: animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        animationContainerView.addSubview(vc.view)
                        vc.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
                
                self.vc!.searchTimer?.invalidate()
                self.vc?.searchTimer = nil
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: SearchCityViewController!) {
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = field["short"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchCityViewController?
}

class SearchCityViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SearchCityVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: UIViewController?
    
    var country_list = Array<[String: Any]>()
    var current_country = [String: Any]()
    
    var timer_is_busy = false
    var text_changed = false
    
    var searchTimer: Timer?
    var oldAddress: [String: Any] = [:]
    var FROM_ACTIVITY = ""
    var OLD_COUNTRY: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var findCityTextField: UITextField!
    @IBAction func findCityTextField_Change(_ sender: Any) {
        self.LIST = Array<[String: Any]>()
        self.table_view.reloadData()
        self.text_changed = true
    }
    
    @IBOutlet weak var statusTextLabel: UILabel!
    @IBOutlet weak var flagImage: UIImageView!
    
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
            
            // Поиск города
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.findCityTextField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 40, height: self.findCityTextField.frame.height))
            self.findCityTextField.leftView = paddingLeftView
            self.findCityTextField.leftViewMode = .always
            self.findCityTextField.rightView = paddingRightView
            self.findCityTextField.rightViewMode = .always
            self.findCityTextField.layer.cornerRadius = 12
            self.findCityTextField.layer.masksToBounds = true
            self.findCityTextField.clipsToBounds = true
            
            if self.oldAddress.count > 0 {
                self.findCityTextField.text = self.oldAddress["city"] as! String
                self.getCityFromServer()
            }
            // Устанавливаем надписи элементов
            self.setCurrentText()
        })
        
        // Флаг
        let country = Country()
        self.country_list = country.getSavedCountryList()
        self.current_country = country.getCurrentCountry()
        
        self.changeFlag()
        
        if self.searchTimer == nil {
            self.searchTimer = Timer.scheduledTimer(
                timeInterval: TIMER_SEARCH_DURATION,
                target: self,
                selector: #selector(self.timerShedule(theTimer:)),
                userInfo: 0,
                repeats: true
            )
        }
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
        if self.timer_is_busy == false && self.text_changed {
            if self.findCityTextField.text!.count >= GEOCODER_MIN_SYMBOLS {
                DispatchQueue.main.async(execute: {
                    self.timer_is_busy = true
                    self.text_changed = false
                    self.statusTextLabel.text = setLocale(name: "IN_SEARCH")
                    self.getCityFromServer()
                })
            }
        }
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
                                                            
                                                            self.searchTimer?.invalidate()
                                                            self.searchTimer = nil
                                                            
                                                            if self.parentVC == nil {
                                                                self.performSegueToReturnBack()
                                                            } else {
                                                                self.parentVC!.performSegueToReturnBack()
                                                            }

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
    
    @IBOutlet weak var findCityClearButton: MKButton!
    @IBAction func findCityClearButton_Click(_ sender: Any) {
        GloVar.shared.delay(findCityClearButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = ""
                self.findCityTextField.text = ""
                self.timer_is_busy = false
                self.LIST = Array<[String: Any]>()
                self.table_view.reloadData()
            })
        }
    }
    
    @IBOutlet weak var flagButton: MKButton!
    @IBAction func flagButton_Click(_ sender: Any) {
        GloVar.shared.delay(flagButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetCountryListVC") as! BottomSheetCountryListViewController
                smallVC.parentVC = self
                smallVC.transitioningDelegate = self 
                smallVC.modalPresentationStyle = .custom
                self.present(smallVC, animated: true, completion: nil)
            })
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
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "SELECT_CITY")
            self.findCityTextField.attributedPlaceholder = NSAttributedString(string: setLocale(name: "ENTER_CITY"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
        })
    }

    func changeFlag() {
        let flag_url = self.current_country["flag"] as! String
        self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
    }
    
    func getSettingsFromServer() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS = settings_data
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }

    func getCityFromServer() {
        let geo = Geo()
        let country_name = self.current_country["name"] as! String
        let query = country_name + ", " + self.findCityTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        var params = [String: Any]()
        params["query"] = query as Any
        params["count"] = GEOCODER_CITY_RESULT_COUNT as Any
        geo.getCityByTextFromServer(
            activity: self,
            url: self.current_country["domain_api"] as! String,
            params: params,
            success: { data in
                self.refreshCityList(data: data)
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )
    }
    
    func refreshCityList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    if (
                        data[i]["short"] is NSNull ||
                        data[i]["address"] as! String == ""
                    ) {
                        
                    } else {
                        /*
                        if (
                            data[i]["city_id"] is Int ||
                            (data[i]["short"] as! String).lowercased().contains((self.findCityTextField.text?.lowercased())!)
                        ) {
                            
                            if (
                                data[i]["kind"] as! String == "locality" ||
                                data[i]["kind"] as! String == "province" ||
                                data[i]["kind"] as! String == "area" ||
                                data[i]["kind"] as! String == "station"
                            ) {
                                var city = data[i]
                                city["cell"] = "city_cell" as Any
                                city["height"] = CGFloat(50) as Any
                                NEW_LIST.append(city)
                            }
                        }
                        */
                        if (
                            data[i]["city_id"] is Int ||
                            data[i]["kind"] as! String == "locality" ||
                            data[i]["kind"] as! String == "province" ||
                            data[i]["kind"] as! String == "area" ||
                            data[i]["kind"] as! String == "station"
                        ) {
                            var city = data[i]
                            city["cell"] = "city_cell" as Any
                            city["height"] = CGFloat(50) as Any
                            NEW_LIST.append(city)
                        }
                    }
                }
                
                self.LIST = NEW_LIST
                self.table_view.reloadData()
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
            })
            
        } else {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
            })
        }
        
        self.timer_is_busy = false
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
      
        (cell as! SearchCityCell).refreshField(
            field: row,
            index: indexPath.row,
            vc: self
        )
        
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

extension SearchCityViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 246 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 246 /* containerViewFrame.height / (4/3) */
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
