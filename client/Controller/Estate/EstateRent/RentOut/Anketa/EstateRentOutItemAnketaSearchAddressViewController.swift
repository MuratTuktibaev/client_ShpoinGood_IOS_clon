//
//  EstateRentOutItemAnketaSearchAddressViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 10.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemAnketaSearchAddressMyCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAnketaSearchAddressViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemAnketaSearchAddressViewController?
}

class EstateRentOutItemAnketaSearchAddressCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var addressButton: MKButton!
    @IBAction func addressButton_Click(_ sender: Any) {
        GloVar.shared.delay(addressButton.rippleDuration) {
            if self.field!["kind"] as! String == "house" {
                // Сохраняем данные в анкету
                var anketa = Array<[String: Any]>()
                do {
                    anketa = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_ESTATE_RENT_OUT_ANKETA, def: "[]"))
                } catch {

                }
                
                if anketa.count > 0 {
                    for i in 0...anketa.count - 1 {
                        if anketa[i]["type"] as! String == "group" {
                            var group_items = anketa[i]["items"] as! Array<[String: Any]>
                            if group_items.count > 0 {
                                for j in 0...group_items.count - 1 {
                                    if (
                                        group_items[j]["type"] as! String == "map" &&
                                        group_items[j]["key"] as! String == "address"
                                    ) {
                                        group_items[j]["value"] = self.field!["address"]
                                        group_items[j]["lat"] = self.field!["lat"]
                                        group_items[j]["lng"] = self.field!["lng"]
                                        group_items[j]["city_id"] = self.field!["city_id"]
                                        anketa[i]["items"] = group_items
                                        GloVar.shared.setPref(key: PREF_ESTATE_RENT_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                                        break
                                    }
                                }
                            }
                        }
                    }
                }
                
                ProgressHUD.dismiss()
                self.vc!.view.endEditing(true)
                self.vc!.backFunction()
            } else {
                DispatchQueue.main.async(execute: {
                    self.vc!.statusTextLabel.text = setEstateLocale(name: "ENTER_FULL_ADDRESS")
                    self.vc?.findAddressTextField.text = self.field!["short"] as? String
                    
                    self.vc?.findAddressTextField.becomeFirstResponder()
                    let newPosition = self.vc?.findAddressTextField.endOfDocument
                    self.vc?.findAddressTextField.selectedTextRange = self.vc?.findAddressTextField.textRange(from: newPosition!, to: newPosition!)
                })
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAnketaSearchAddressViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field![self.field!["show"] as! String] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemAnketaSearchAddressViewController?
}

class EstateRentOutItemAnketaSearchAddressViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAnketaSearchAddressVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateRentOutItemAnketaSearchCityViewController?
    
    var current_country = [String: Any]()
    var current_city = [String: Any]()
    var country_list = Array<[String: Any]>()

    var timer_is_busy = false
    var text_changed = false
    
    var searchTimer: Timer?
    
    var FROM_ACTIVITY = ""
    
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var findAddressTextField: UITextField!
    @IBAction func findAddressTextField_Change(_ sender: Any) {
        self.LIST = Array<[String: Any]>()
        self.table_view.reloadData()
        self.text_changed = true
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
        
        // Статус поиска
        self.statusTextLabel.text = ""
        
        let country = CountryEstate()
        self.country_list = country.getSavedCountryList()
        self.current_country = country.getCurrentCountry()

        DispatchQueue.main.async(execute: {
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
        })
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        self.flagImage.downloaded(
            from: self.current_country["flag"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_offer.png"
        )
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.current_city["name"] as? String
        })
        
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
        ProgressHUD.dismiss()
        
        if self.timer_is_busy == false && self.text_changed {
            if self.findAddressTextField.text!.count >= GEOCODER_MIN_SYMBOLS {
                
                self.timer_is_busy = true
                self.text_changed = false
                DispatchQueue.main.async(execute: {
                    self.statusTextLabel.text = setEstateLocale(name: "IN_SEARCH")
                })
                self.getAddressFromServer()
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
        self.searchTimer?.invalidate()
        self.searchTimer = nil
        self.performSegueToReturnBack()
        self.parentVC!.backFunction()
        self.parentVC = nil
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
            self.findAddressTextField.attributedPlaceholder = NSAttributedString(string: setEstateLocale(name: "ENTER_ADDRESS"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
        })
    }

    func getAddressFromServer() {
        let geo = GeoEstate()
        let country_name = self.current_country["name"] as! String
        let city_name = self.current_city["name"] as! String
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
    
    func refreshAddressList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        let ADDITIONAL_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    if (
                        data[i]["short"] is NSNull ||
                        data[i]["address"] as! String == "" ||
                        data[i]["short"] as! String == "" ||
                        data[i]["city_id"] is NSNull
                    ) {
                        
                    } else {
                        if (
                            data[i]["city_id"] as! Int == self.current_city["id"] as! Int &&
                            data[i]["country_id"] as! Int == self.current_country["id"] as! Int
                        ) {
                            
                            if (
                                (
                                    data[i]["kind"] as! String != "house" &&
                                    (data[i]["short"] as! String).lowercased().contains((self.findAddressTextField.text?.lowercased())!)
                                ) ||
                                data[i]["kind"] as! String == "house"
                            ) {
                                var address = data[i]
                                address["cell"] = "address_cell" as Any
                                address["height"] = CGFloat(0) as Any
                                address["show"] = "short"
                                NEW_LIST.append(address)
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
                    add_header["name"] = setEstateLocale(name: "ADDITIONALLY")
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
                    my_header["name"] = setEstateLocale(name: "MY_ADDRESSES")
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
                self.table_view.reloadData()
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setEstateLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
            })
            
        } else {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setEstateLocale(name: "NOTHING_FOUND")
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
            (cell as! EstateRentOutItemAnketaSearchAddressCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
            break
        case "my_header_cell":
            (cell as! EstateRentOutItemAnketaSearchAddressMyCell).refreshField(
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

