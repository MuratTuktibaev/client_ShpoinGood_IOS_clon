//
//  PartnerCountryViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 28.06.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class PartnerCountryOneEditCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textField.text
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PartnerCountryViewController) {
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.headerLabel.text = field["label"] as? String
            
            self.textField.text = field["text"] as? String
            self.textField.attributedPlaceholder = NSAttributedString(string: field["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            self.textField.rightView = paddingView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PartnerCountryViewController?
}

class PartnerCountryTwoEditCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textFieldOne: UITextField!
    @IBAction func textFieldOne_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textFieldOne.text
    }
    @IBOutlet weak var textFieldTwo: UITextField!
    @IBAction func textFieldTwo_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text2"] = self.textFieldTwo.text
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PartnerCountryViewController) {
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textFieldOne, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.headerLabel.text = field["label"] as? String
            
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
    weak var vc: PartnerCountryViewController?
}

class PartnerCountryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PartnerCountryVC"
    
    var IS_SHOWN = false
    
    var address: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var viewBottom_Constraint: NSLayoutConstraint!
    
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
        
        // Прослушиваем событие показа клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillShow(notification:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        // Прослушиваем событие скрывания клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillHide(notification:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )

        // Устанавливаем надписи элементов
        self.setCurrentText()
        // Заполняем анкету заявки
        self.loadAnketa()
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
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }

    // При показе клавиатуры
    @objc func keyboardWillShow(notification: NSNotification) {
        if let info = notification.userInfo {
            let rect: CGRect = info["UIKeyboardFrameEndUserInfoKey"] as! CGRect
            self.view.layoutIfNeeded()
            
            UIView.animate(withDuration: 0.25, animations: {
                self.view.layoutIfNeeded()
                self.viewBottom_Constraint.constant = -rect.height
            }, completion: {(finished: Bool) in
                
            })
        }
    }
    
    // При скрывании клавиатуры
    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.25, animations: {
            self.view.layoutIfNeeded()
            self.viewBottom_Constraint.constant = 0
        }, completion: {(finished: Bool) in
            
        })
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

    @IBOutlet weak var sendRequestButton: MKButton!
    @IBAction func sendRequestButton_Click(_ sender: Any) {
        GloVar.shared.delay(sendRequestButton.rippleDuration) {
            
            var error_alert = ""
            
            var name_value = ""
            var country_value = ""
            var city_value = ""
            var email_value = ""
            var phone_code_value = ""
            var phone_number_value = ""

            if self.LIST.count > 0 {
                for i in 0...self.LIST.count - 1 {
                    
                    // Имя
                    if self.LIST[i]["name"] as! String == "name" {
                        name_value = self.LIST[i]["text"] as! String
                        if name_value == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_NAME")
                        }
                    }
                    
                    // Страна
                    if self.LIST[i]["name"] as! String == "country" {
                        country_value = self.LIST[i]["text"] as! String
                        if country_value == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_COUNTRY")
                        }
                    }

                    // Город
                    if self.LIST[i]["name"] as! String == "city" {
                        city_value = self.LIST[i]["text"] as! String
                        if city_value == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_CITY")
                        }
                    }

                    // Email
                    if self.LIST[i]["name"] as! String == "email" {
                        email_value = self.LIST[i]["text"] as! String
                        if email_value == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_EMAIL")
                        } else {
                            let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
                            let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
                            if !emailPred.evaluate(with: email_value) {
                                error_alert = error_alert + "\n- " + setLocale(name: "INVALID_EMAIL")
                            }
                        }
                    }

                    // Номер телефона
                    if self.LIST[i]["name"] as! String == "phone" {
                        phone_code_value = self.LIST[i]["text"] as! String
                        var phone_code_str = self.LIST[i]["text"] as! String
                        if !phone_code_str.contains("+") {
                            phone_code_str = ""
                        }
                        phone_code_str = phone_code_str.replacingOccurrences(of: "+", with: "")
                        phone_code_str = phone_code_str.replacingOccurrences(of: "#", with: "")
                        phone_code_str = phone_code_str.replacingOccurrences(of: "(", with: "")
                        phone_code_str = phone_code_str.replacingOccurrences(of: ")", with: "")
                        phone_code_str = phone_code_str.replacingOccurrences(of: "-", with: "")
                        if phone_code_str == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_PHONE_CODE")
                        }
                        phone_number_value = self.LIST[i]["text2"] as! String
                        if phone_number_value == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_PHONE_NUMBER")
                        }
                    }
                }
                
                if (error_alert != "") {
                    error_alert = setLocale(name: "INCOMPLETE_BID") + error_alert
                    self.showErrorAlert(error: error_alert)
                    
                    return
                }
                
                let bid = Bid()
                var params = [String: Any]()
                params["name"] = name_value as Any
                params["country_name"] = country_value as Any
                params["city_name"] = city_value as Any
                params["email"] = email_value as Any
                params["phone"] = (phone_code_value + phone_number_value) as Any
                bid.sendCountryBidToServer(
                    activity: self,
                    params: params as Any,
                    success: { data in
                        
                        DispatchQueue.main.async(execute: {
                            // Заявка успешно отправлена
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "BidCompleteVC") as! BidCompleteViewController
                            self.view.addSubview(vc.view)
                            vc.parentVC = self
                            vc.view.alpha = 0
                            
                            // Устанавливаем контейнер анимации
                            let animationContainerView = UIView(frame: self.view.bounds)
                            animationContainerView.frame = self.view.bounds
                            self.view.addSubview(animationContainerView)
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
                        })
                    },
                    error: {error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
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
            self.headerLabel.text = setLocale(name: "BECOME_PARTNER")
            
            self.sendRequestButton.setTitle(setLocale(name: "SEND_REQUEST"), for: .normal)
        })
        
        self.loadAnketa()
    }
    
    func loadAnketa() {
        self.LIST = Array<[String: Any]>()
        
        // Имя
        let name_field = [
            "cell": "one_edit_cell",
            "height": CGFloat(90),
            "name": "name",
            "label": setLocale(name: "WHAT_IS_YOUR_NAME"),
            "text": "",
            "hint": "",
            "keyboard": UIKeyboardType.default,
            "capitalize": true
        ] as [String : Any]
        self.LIST.append(name_field)
        
        // Страна
        let country_field = [
            "cell": "one_edit_cell",
            "height": CGFloat(90),
            "name": "country",
            "label": setLocale(name: "COUNTRY"),
            "text": self.address!["country"] as! String,
            "hint": "",
            "keyboard": UIKeyboardType.default,
            "capitalize": true
        ] as [String : Any]
        self.LIST.append(country_field)
        
        // Город
        let city_field = [
            "cell": "one_edit_cell",
            "height": CGFloat(90),
            "name": "city",
            "label": setLocale(name: "CITY"),
            "text": self.address!["city"] as! String,
            "hint": "",
            "keyboard": UIKeyboardType.default,
            "capitalize": true
        ] as [String : Any]
        self.LIST.append(city_field)
        
        // Email
        let email_field = [
            "cell": "one_edit_cell",
            "height": CGFloat(90),
            "name": "email",
            "label": "Email",
            "text": "",
            "hint": "",
            "keyboard": UIKeyboardType.emailAddress,
            "capitalize": false
        ] as [String : Any]
        self.LIST.append(email_field)

        // Номер телефона
        let phone_field = [
            "cell": "two_edit_cell",
            "height": CGFloat(90),
            "name": "phone",
            "label": setLocale(name: "PHONE_NUMBER"),
            "text": "+7",
            "hint": "",
            "text2": "",
            "hint2": "",
            "keyboard": UIKeyboardType.phonePad,
            "keyboard2": UIKeyboardType.numberPad,
            "capitalize": false,
            "capitalize2": false
        ] as [String : Any]
        self.LIST.append(phone_field)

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
        case "one_edit_cell":
            (cell as! PartnerCountryOneEditCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "two_edit_cell":
            (cell as! PartnerCountryTwoEditCell).refreshField(field: row, index: indexPath.row, vc: self)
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
