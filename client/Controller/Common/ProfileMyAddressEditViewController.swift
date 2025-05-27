//
//  ProfileMyAddressEditViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import CoreLocation

class ProfileMyAddressEditAddressCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var addressButton: MKButton!
    @IBAction func addressButton_Click(_ sender: Any) {
        GloVar.shared.delay(addressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
//                if self.vc!.current_address == nil || self.vc!.current_address?["id"] is NSNull {
//                    
//                } else {
//                    self.vc!.showErrorAlert(error: setLocale(name: "ALERT_NO_EDIT_MY_ADDRESS_FIELD"))
//                    return
//                }
                
                let order = Order()
                let basket_order_list = order.getBasketOrderList()
                if basket_order_list.count > 0 {
                    
                    let alert = UIAlertController(
                        title: setLocale(name: "WARNING"),
                        message: setLocale(name: "ALERT_NO_EMPTY_BASKET"),
                        preferredStyle: .alert
                    )
                    let cancelAction = UIAlertAction(
                        title: setLocale(name: "CANCEL"),
                        style: .default,
                        handler: nil
                    )
                    let clearBasketAction = UIAlertAction(
                        title: setLocale(name: "CLEAR_BASKET"),
                        style: .default,
                        handler: {_ in
                            order.clearBasket()
                        }
                    )
                    alert.addAction(cancelAction)
                    alert.addAction(clearBasketAction)
                    self.vc!.present(alert, animated: true, completion: nil)
                    
                    return
                }
                
                ProgressHUD.show()
                
                let locationManager = CLLocationManager()
                
                //if CLLocationManager.locationServicesEnabled() {
                    switch CLLocationManager.authorizationStatus() {
                    case .notDetermined:
                        locationManager.requestAlwaysAuthorization()
                        ProgressHUD.dismiss()
                        break
                    case .restricted, .denied:
                        
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SearchCityVC") as! SearchCityViewController
                        vc.FROM_ACTIVITY = "ProfileMyAddressEditVC"
                        let country = Country()
                        vc.OLD_COUNTRY = country.getCurrentCountry()
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )

                        break
                    case .authorizedAlways, .authorizedWhenInUse:
                        
                        let vc = WelcomeMapVC()
                        vc.modalPresentationStyle = .overFullScreen
                        vc.FROM_ACTIVITY = "ProfileMyAddressEditVC"
                        let country = Country()
                        vc.OLD_COUNTRY = country.getCurrentCountry()
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                        
                        break
                    @unknown default:
                        print("Location services are not enabled")
                        ProgressHUD.dismiss()
                    }
                //} else {
                //    print("Location services are not enabled")
                //    ProgressHUD.dismiss()
                //}
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyAddressEditViewController) {
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = field["label"] as? String
            self.nameLabel.text = field["text"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ProfileMyAddressEditViewController?

}

class ProfileMyAddressEditSubAddressOneCell: UITableViewCell {
    @IBOutlet weak var headerOneLabel: UILabel!
    @IBOutlet weak var textFieldOne: UITextField!
    @IBAction func textFieldOne_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textFieldOne.text
        if self.vc!.current_address != nil {
            self.vc!.current_address!["entrance"] = self.textFieldOne.text
        }
    }
    @IBOutlet weak var headerTwoLabel: UILabel!
    @IBOutlet weak var textFieldTwo: UITextField!
    @IBAction func textFieldTwo_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text2"] = self.textFieldTwo.text
        if self.vc!.current_address != nil {
            self.vc!.current_address!["intercom"] = self.textFieldOne.text
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyAddressEditViewController) {
        
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textFieldOne, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.headerOneLabel.text = field["label"] as? String
            self.headerTwoLabel.text = field["label2"] as? String
            
            self.textFieldOne.text = field["text"] as? String
            self.textFieldOne.attributedPlaceholder = NSAttributedString(string: field["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingViewOne = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textFieldOne.frame.height))
            self.textFieldOne.rightView = paddingViewOne
            self.textFieldOne.rightViewMode = .always
            self.textFieldOne.leftView = paddingViewOne
            self.textFieldOne.leftViewMode = .always
            self.textFieldOne.layer.cornerRadius = 12
            self.textFieldOne.layer.masksToBounds = true
            self.textFieldOne.clipsToBounds = true
            
            setKeyboard(field: self.textFieldTwo, keyboard: field["keyboard2"] as! UIKeyboardType, capitalize: field["capitalize2"] as! Bool)
            
            self.textFieldTwo.text = field["text2"] as? String
            self.textFieldTwo.attributedPlaceholder = NSAttributedString(string: field["hint2"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingViewTwo = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textFieldTwo.frame.height))
            self.textFieldTwo.rightView = paddingViewTwo
            self.textFieldTwo.rightViewMode = .always
            self.textFieldTwo.leftView = paddingViewTwo
            self.textFieldTwo.leftViewMode = .always
            self.textFieldTwo.layer.cornerRadius = 12
            self.textFieldTwo.layer.masksToBounds = true
            self.textFieldTwo.clipsToBounds = true
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ProfileMyAddressEditViewController?
}

class ProfileMyAddressEditSubAddressTwoCell: UITableViewCell {
    @IBOutlet weak var headerOneLabel: UILabel!
    @IBOutlet weak var textFieldOne: UITextField!
    @IBAction func textFieldOne_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textFieldOne.text
        if self.vc!.current_address != nil {
            self.vc!.current_address!["apartment"] = self.textFieldOne.text
        }
    }
    @IBOutlet weak var headerTwoLabel: UILabel!
    @IBOutlet weak var textFieldTwo: UITextField!
    @IBAction func textFieldTwo_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text2"] = self.textFieldTwo.text
        if self.vc!.current_address != nil {
            self.vc!.current_address!["floor"] = self.textFieldOne.text
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyAddressEditViewController) {
        
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textFieldOne, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.headerOneLabel.text = field["label"] as? String
            self.headerTwoLabel.text = field["label2"] as? String
            
            self.textFieldOne.text = field["text"] as? String
            self.textFieldOne.attributedPlaceholder = NSAttributedString(string: field["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingViewOne = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textFieldOne.frame.height))
            self.textFieldOne.rightView = paddingViewOne
            self.textFieldOne.rightViewMode = .always
            self.textFieldOne.leftView = paddingViewOne
            self.textFieldOne.leftViewMode = .always
            self.textFieldOne.layer.cornerRadius = 12
            self.textFieldOne.layer.masksToBounds = true
            self.textFieldOne.clipsToBounds = true
            
            setKeyboard(field: self.textFieldTwo, keyboard: field["keyboard2"] as! UIKeyboardType, capitalize: field["capitalize2"] as! Bool)
            
            self.textFieldTwo.text = field["text2"] as? String
            self.textFieldTwo.attributedPlaceholder = NSAttributedString(string: field["hint2"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingViewTwo = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textFieldTwo.frame.height))
            self.textFieldTwo.rightView = paddingViewTwo
            self.textFieldTwo.rightViewMode = .always
            self.textFieldTwo.leftView = paddingViewTwo
            self.textFieldTwo.leftViewMode = .always
            self.textFieldTwo.layer.cornerRadius = 12
            self.textFieldTwo.layer.masksToBounds = true
            self.textFieldTwo.clipsToBounds = true
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ProfileMyAddressEditViewController?
}

class ProfileMyAddressEditViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileMyAddressEditVC"
    
    var IS_SHOWN = false
    
    var my_address_list: Array<[String: Any]>?
    var current_address: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    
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
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            if self.current_address == nil {
                self.headerLabel.text = setLocale(name: "NEW_ADDRESS")
                self.loadAnketa()
            } else {
                self.headerLabel.text = setLocale(name: "EDIT_ADDRESS")
                self.refreshAnketa()
            }
        })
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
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
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.resetAddress(notification:)),
            name: Notification.Name(rawValue: BROADCAST_REFRESH_PROFILE_NEW_ADDRESS_FIELD),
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
    
    @objc func resetAddress(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            let geo = Geo()
            let address = geo.getDefaultDeliveryAddress()
            if !address.keys.contains("error") {
                var find_address_index = -1
                if self.my_address_list!.count > 0 {
                    for i in 0...self.my_address_list!.count - 1 {
                        let item = self.my_address_list![i]
                        if (
                            address["address"] as! String == item["address"] as! String &&
                            address["short"] as! String == item["short"] as! String &&
                            address["city"] as! String == item["city"] as! String &&
                            address["country_id"] as! Int == item["country_id"] as! Int
                        ) {
                            find_address_index = i
                            break
                        }
                    }
                }
                
                if find_address_index == -1 {
                    self.current_address = address
                } else {
                    self.current_address = self.my_address_list![find_address_index]
                }
                
                if self.current_address?["id"] is NSNull || self.current_address?["id"] == nil {
                    self.headerLabel.text = setLocale(name: "NEW_ADDRESS")
                } else {
                    self.headerLabel.text = setLocale(name: "EDIT_ADDRESS")
                }
                
                self.refreshAnketa()
            }
            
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

    @IBOutlet weak var saveAddressButton: MKButton!
    @IBAction func saveAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(saveAddressButton.rippleDuration) {
            if self.current_address == nil {
                return
            }
            if self.LIST.count > 0 {
                if self.current_address!["address"] is NSNull || self.current_address!["address"] == nil {
                    self.showErrorAlert(error: setLocale(name: "SELECT_ADDRESS"))
                    return
                }
                
                let profile = Profile()
                
                var params = [String: Any]()
                params["address"] = self.current_address!["address"] as Any
                params["short"] = self.current_address!["short"] as Any
                params["lat"] = self.current_address!["lat"] as Any
                params["lng"] = self.current_address!["lng"] as Any
                params["country_id"] = self.current_address!["country_id"] as Any
                params["city_id"] = self.current_address!["city_id"] as Any
                params["city"] = self.current_address!["city"] as Any

                params["entrance"] = self.current_address!["entrance"] as Any
                params["floor"] = self.current_address!["floor"] as Any
                params["apartment"] = self.current_address!["apartment"] as Any
                params["intercom"] = self.current_address!["intercom"] as Any
                params["comment"] = self.current_address!["comment"] as Any
                
                if self.current_address!["id"] is Int {
                    
                    profile.editProfileNewAddressToServer(
                        activity: self,
                        address_id: String(self.current_address!["id"] as! Int),
                        params: params,
                        success: {address_data in
                            DispatchQueue.main.async(execute: {
                                let alert = UIAlertController(
                                    title: setLocale(name: "INFORMATION"),
                                    message: setLocale(name: "OPERATION_COMPLETE"),
                                    preferredStyle: .alert
                                )
                                let okAction = UIAlertAction(
                                    title: "OK",
                                    style: .default,
                                    handler: {_ in
                                        self.performSegueToReturnBack()
                                    }
                                )
                                alert.addAction(okAction)
                                self.present(alert, animated: true, completion: nil)
                            })
                        },
                        error: {error in
                            self.showErrorAlert(error: error)
                        }
                    )

                } else {
                    
                    profile.addProfileNewAddressToServer(
                        activity: self,
                        params: params,
                        success: {address_data in
                            DispatchQueue.main.async(execute: {
                                let alert = UIAlertController(
                                    title: setLocale(name: "INFORMATION"),
                                    message: setLocale(name: "OPERATION_COMPLETE"),
                                    preferredStyle: .alert
                                )
                                let okAction = UIAlertAction(
                                    title: "OK",
                                    style: .default,
                                    handler: {_ in
                                        self.performSegueToReturnBack()
                                    }
                                )
                                alert.addAction(okAction)
                                self.present(alert, animated: true, completion: nil)
                            })
                        },
                        error: {error in
                            self.showErrorAlert(error: error)
                        }
                    )
                }
            }
        }
    }
    
    @IBOutlet weak var deleteButton: MKButton!
    @IBAction func deleteButton_Click(_ sender: Any) {
        GloVar.shared.delay(deleteButton.rippleDuration) {
            if self.current_address == nil {
                return
            }
            
            let id = self.current_address!["id"]
            if id is Int {
                
            } else {
                return
            }
            
            let profile = Profile()
            profile.deleteProfileNewAddressToServer(
                activity: self,
                address_id: String(id as! Int),
                params: "",
                success: {address_data in
                    self.current_address!["id"] = NSNull()
                    let geo = Geo()
                    geo.saveDefaultDeliveryAddress(address: self.current_address!)
                    
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "INFORMATION"),
                            message: setLocale(name: "OPERATION_COMPLETE"),
                            preferredStyle: .alert
                        )
                        let okAction = UIAlertAction(
                            title: "OK",
                            style: .default,
                            handler: {_ in
                                self.performSegueToReturnBack()
                            }
                        )
                        alert.addAction(okAction)
                        self.present(alert, animated: true, completion: nil)
                    })
                },
                error: {error in
                    self.showErrorAlert(error: error)
                }
            )
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.saveAddressButton.setTitle(setLocale(name: "SAVE"), for: .normal)
    }
    
    func loadAnketa() {
        self.LIST = Array<[String: Any]>()
     
        // Адрес
        let address_field = [
            "cell": "my_address_edit_cell",
            "height": CGFloat(0),
            "name": "address",
            "label": setLocale(name: "ADDRESS"),
            "text": "",
            "hint": setLocale(name: "SELECT_ADDRESS"),
            "keyboard": UIKeyboardType.default,
            "capitalize": true
        ] as [String : Any]
        self.LIST.append(address_field)

        // Подъезд/домофон
        let sub_address_one_field = [
            "cell": "my_sub_address_one_cell",
            "height": CGFloat(90),
            "name": "sub_address_one",
            "label": setLocale(name: "ENTRANCE"),
            "label2": setLocale(name: "INTERCOM"),
            "text": "",
            "hint": "",
            "text2": "",
            "hint2": "",
            "keyboard": UIKeyboardType.default,
            "keyboard2": UIKeyboardType.default,
            "capitalize": false,
            "capitalize2": false
        ] as [String : Any]
        self.LIST.append(sub_address_one_field)

        // Квартира/этаж
        let sub_address_two_field = [
            "cell": "my_sub_address_two_cell",
            "height": CGFloat(90),
            "name": "sub_address_one",
            "label": setLocale(name: "APARTMENT"),
            "label2": setLocale(name: "FLOOR"),
            "text": "",
            "hint": "",
            "text2": "",
            "hint2": "",
            "keyboard": UIKeyboardType.default,
            "keyboard2": UIKeyboardType.default,
            "capitalize": false,
            "capitalize2": false
        ] as [String : Any]
        self.LIST.append(sub_address_two_field)

        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
    }
    
    func refreshAnketa() {
        if self.current_address == nil {
            return
        }
        
        if !self.current_address!.keys.contains("id") {
            self.current_address!["id"] = NSNull()
        }
        
        if !self.current_address!.keys.contains("entrance") {
            self.current_address!["entrance"] = ""
        }
        
        if !self.current_address!.keys.contains("intercom") {
            self.current_address!["intercom"] = ""
        }
        
        if !self.current_address!.keys.contains("apartment") {
            self.current_address!["apartment"] = ""
        }
        
        if !self.current_address!.keys.contains("floor") {
            self.current_address!["floor"] = ""
        }
        
        if !self.current_address!.keys.contains("comment") {
            self.current_address!["comment"] = ""
        }
        
        if !self.current_address!.keys.contains("country_flag") {
            self.current_address!["country_flag"] = ""
        }

        self.LIST = Array<[String: Any]>()
     
        // Адрес
        let address_field = [
            "cell": "my_address_edit_cell",
            "height": CGFloat(0),
            "name": "address",
            "label": setLocale(name: "ADDRESS"),
            "text": self.current_address!["address"] as! String,
            "hint": setLocale(name: "SELECT_ADDRESS"),
            "keyboard": UIKeyboardType.default,
            "capitalize": true
        ] as [String : Any]
        self.LIST.append(address_field)

        // Подъезд/домофон
        let sub_address_one_field = [
            "cell": "my_sub_address_one_cell",
            "height": CGFloat(90),
            "name": "sub_address_one",
            "label": setLocale(name: "ENTRANCE"),
            "label2": setLocale(name: "INTERCOM"),
            "text": self.current_address!["entrance"] as! String,
            "hint": "",
            "text2": self.current_address!["intercom"] as! String,
            "hint2": "",
            "keyboard": UIKeyboardType.default,
            "keyboard2": UIKeyboardType.default,
            "capitalize": false,
            "capitalize2": false
        ] as [String : Any]
        self.LIST.append(sub_address_one_field)

        // Квартира/этаж
        let sub_address_two_field = [
            "cell": "my_sub_address_two_cell",
            "height": CGFloat(90),
            "name": "sub_address_one",
            "label": setLocale(name: "APARTMENT"),
            "label2": setLocale(name: "FLOOR"),
            "text": self.current_address!["apartment"] as! String,
            "hint": "",
            "text2": self.current_address!["floor"] as! String,
            "hint2": "",
            "keyboard": UIKeyboardType.default,
            "keyboard2": UIKeyboardType.default,
            "capitalize": false,
            "capitalize2": false
        ] as [String : Any]
        self.LIST.append(sub_address_two_field)

        DispatchQueue.main.async(execute: {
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
        case "my_address_edit_cell":
            (cell as! ProfileMyAddressEditAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_sub_address_one_cell":
            (cell as! ProfileMyAddressEditSubAddressOneCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_sub_address_two_cell":
            (cell as! ProfileMyAddressEditSubAddressTwoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
        }
        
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
