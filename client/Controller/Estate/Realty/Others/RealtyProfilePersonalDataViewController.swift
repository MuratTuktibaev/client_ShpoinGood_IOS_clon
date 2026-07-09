//
//  RealtyProfilePersonalDataViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 09.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtyProfilePersonalDataLabelCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyProfilePersonalDataViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
            self.nameLabel.text = self.field!["text"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyProfilePersonalDataViewController?
}

class RealtyProfilePersonalDataFieldCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textField.text
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyProfilePersonalDataViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.headerLabel.text = self.field!["label"] as? String
            
            self.textField.text = self.field!["text"] as? String
            self.textField.attributedPlaceholder = NSAttributedString(string: self.field!["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            self.textField.rightView = paddingView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyProfilePersonalDataViewController?
}

class RealtyProfilePersonalDataViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyProfilePersonalDataVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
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
        
        self.getPersonalData()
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
        
        if GloVar.shared.go_to_estate_main_from_booking {
            self.backFunction()
            return
        }

        let profile = ProfileEstate()// MARK: NEED FIX 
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

    @IBOutlet weak var saveButton: MKButton!
    @IBAction func saveButton_Click(_ sender: Any) {
        GloVar.shared.delay(saveButton.rippleDuration) {
            var error_alert = ""

            var name_value = ""
            var email_value = ""

            if self.LIST.count > 0 {
                for i in 0...self.LIST.count - 1 {
                    // Имя
                    if self.LIST[i]["name"] as! String == "name" {
                        name_value = self.LIST[i]["text"] as! String
                        if name_value == "" {
                            error_alert = error_alert + "\n- " + setEstateLocale(name: "EMPTY_NAME")
                        }
                    }

                    // Email
                    if self.LIST[i]["name"] as! String == "email" {
                        email_value = self.LIST[i]["text"] as! String
                        if email_value != "" {
                            let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
                            let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
                            if !emailPred.evaluate(with: email_value) {
                                error_alert = error_alert + "\n- " + setEstateLocale(name: "INVALID_EMAIL")
                            }
                        }
                    }
                }
                
                if (error_alert != "") {
                    error_alert = setEstateLocale(name: "INCOMPLETE_BID") + error_alert
                    self.showErrorAlert(error: error_alert)
                    
                    return
                }
                
                let profile = ProfileEstate()// MARK: NEED FIX
                var params = [String: Any]()
                params["first_name"] = name_value as Any
                params["email"] = email_value as Any
                profile.sendProfilePersonalDataFromServer(
                    activity: self,
                    params: params,
                    success: {personal_data in
                        self.showErrorAlert(error: setEstateLocale(name: "ALERT_SAVE_PERSONAL_DATA_COMPLETE"))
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
            self.headerLabel.text = setEstateLocale(name: "PERSONAL_DATA")
            
            self.saveButton.setTitle(setEstateLocale(name: "SAVE"), for: .normal)
        })
    }

    func getPersonalData() {
        let profile = ProfileEstate()// MARK: NEED FIX
        profile.getProfilePersonalDataFromServer(
            activity: self,
            params: "",
            success: {personal_data in
                
                var first_name = ""
                if personal_data["first_name"] is NSNull {
                    first_name = ""
                } else {
                    first_name = personal_data["first_name"] as! String
                }
                var email = ""
                if personal_data["email"] is NSNull {
                    email = ""
                } else {
                    email = personal_data["email"] as! String
                }
                
                self.LIST = Array<[String: Any]>()
                
                // Имя
                let name_field = [
                    "cell": "text_field_cell",
                    "height": CGFloat(90),
                    "name": "name",
                    "label": setEstateLocale(name: "WHAT_IS_YOUR_NAME"),
                    "text": first_name,
                    "hint": setEstateLocale(name: "NAME"),
                    "keyboard": UIKeyboardType.default,
                    "capitalize": true
                ] as [String : Any]
                self.LIST.append(name_field)

                // Номер телефона
                let phone_field = [
                    "cell": "label_field_cell",
                    "height": CGFloat(90),
                    "name": "section",
                    "label": setEstateLocale(name: "PHONE_NUMBER"),
                    "text": personal_data["phone"] as! String
                ] as [String : Any]
                self.LIST.append(phone_field)
                
                // Email
                let email_field = [
                    "cell": "text_field_cell",
                    "height": CGFloat(90),
                    "name": "email",
                    "label": setEstateLocale(name: "EMAIL"),
                    "text": email,
                    "hint": "email",
                    "keyboard": UIKeyboardType.emailAddress,
                    "capitalize": false
                ] as [String : Any]
                self.LIST.append(email_field)

                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            },
            error: {error in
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
        
        switch row["cell"] as! String {
        case "label_field_cell":
            (cell as! RealtyProfilePersonalDataLabelCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_field_cell":
            (cell as! RealtyProfilePersonalDataFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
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


