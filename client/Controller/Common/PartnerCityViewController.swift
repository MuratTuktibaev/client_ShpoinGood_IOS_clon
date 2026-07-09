//
//  PartnerCityViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 06.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class PartnerCityCountryCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var flagImage: UIImageView!

    func refreshField(field: [String: Any], index: Int, vc: PartnerCityViewController) {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = field["label"] as? String
            self.nameLabel.text = field["text"] as? String
        })
        
        self.flagImage.downloaded(
            from: field["flag"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_offer.png"
        )
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PartnerCityViewController?
}

class PartnerCityCityCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: PartnerCityViewController) {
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
    weak var vc: PartnerCityViewController?
}

class PartnerCitySectionCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var sectionButton: MKButton!
    @IBAction func sectionButton_Click(_ sender: Any) {
        GloVar.shared.delay(sectionButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PartnerCitySectionListVC") as! PartnerCitySectionListViewController
                vc.parentVC = self.vc!
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: PartnerCityViewController) {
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
    weak var vc: PartnerCityViewController?
}

class PartnerCityTextFieldCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textField.text
    }
    @IBAction func textField_Focus(_ sender: Any) {
        
    }
    @IBAction func textField_Unfocus(_ sender: Any) {
        
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PartnerCityViewController) {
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
    weak var vc: PartnerCityViewController?
}

class PartnerCityPhoneCell: UITableViewCell {
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var flagButton: MKButton!
    @IBAction func flagButton_Click(_ sender: Any) {
        GloVar.shared.delay(flagButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.vc!.view.endEditing(true)
                
                let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "BottomSheetPhoneCountryListVC") as! BottomSheetPhoneCountryListViewController
                smallVC.parentVC = self.vc!
                smallVC.phone_country_list = self.vc!.phone_country_list
                smallVC.phone_country = self.vc!.phone_country
                smallVC.transitioningDelegate = self.vc!
                smallVC.modalPresentationStyle = .custom
                self.vc!.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var phoneField: UITextField!
    @IBAction func phoneField_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.phoneField.text
    }
    @IBAction func phoneField_Focus(_ sender: Any) {
        
    }
    @IBAction func textField_Unfocus(_ sender: Any) {
        
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PartnerCityViewController) {
        
        //setKeyboard(field: self.phoneField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = field["label"] as? String
            
            self.phoneField.text = field["text"] as? String
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.phoneField.frame.height))
            self.phoneField.rightView = paddingView
            self.phoneField.rightViewMode = .always
            self.phoneField.leftView = paddingView
            self.phoneField.leftViewMode = .always
            self.phoneField.layer.cornerRadius = 12
            self.phoneField.layer.masksToBounds = true
            self.phoneField.clipsToBounds = true
        })
        
        self.field = field
        self.index = index
        self.vc = vc
        
        self.vc!.flagImage = self.flagImage
        
        if !self.vc!.phone_mask_delegated {
            self.vc!.delegatePhone = MaskedTextFieldDelegate(self.phoneField, self.field!["mask"] as! String, "")
            self.vc!.phone = self.phoneField
            
            self.vc!.phone.delegate = self.vc!.delegatePhone
            self.vc!.phone_mask_delegated = true
            self.vc!.phone.addTarget(self, action: #selector(maskOnFocus), for: .touchDown)
            self.vc!.phone.keyboardType = .numberPad
        } else {
            self.phoneField.text = ""
            self.vc!.delegatePhone.resetMask(sourceMask: self.vc!.phone_country!["phone_mask_ios"] as! String, sourceValue: self.phoneField.text!)
        }
        self.vc!.changeFlag(country: self.vc!.phone_country!, resign: self.vc!.phone_mask_delegated)
    }
    
    @objc func maskOnFocus(textField: UITextField) {
        /*
        let txt = textField.text!
        if let i = txt.firstIndex(of: "_") {
            let index: Int = txt.distance(from: txt.startIndex, to: i)
            if let newPosition = textField.position(from: textField.beginningOfDocument, offset: index) {
                textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
            }
        }
        */
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PartnerCityViewController?
}

class PartnerCityViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PartnerCityVC"
    
    var IS_SHOWN = false
    
    var current_country: [String: Any]?
    var address: [String: Any]?

    var delegatePhone: MaskedTextFieldDelegate!
    var phone: UITextField!
    var phone_mask_delegated = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var viewBottom_Constraint: NSLayoutConstraint!
    
    var flagImage: UIImageView!
    var phone_country_list = Array<[String: Any]>()
    var phone_country: [String: Any]?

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

        
        // Заполняем анкету заявки
        let country = Country()
        self.current_country = country.getCurrentCountry()
        let geo = Geo()
        self.address = geo.getDefaultDeliveryAddress()

        // Устанавливаем надписи элементов
        DispatchQueue.main.async(execute: {
            self.setCurrentText()
        })
        
        country.getAllCountryListFromServer(
            activity: self,
            params: "",
            success: { country_data in
                self.phone_country_list = country_data
                if self.phone_country_list.count > 0 {
                    for i in 0...self.phone_country_list.count - 1 {
                        if self.phone_country_list[i]["iso"] as! String == self.current_country!["iso"] as! String {
                            DispatchQueue.main.async(execute: {
                                self.phone_country = self.phone_country_list[i]
                            })
                            break
                        }
                    }
                }

                self.loadAnketa()
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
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
            
            var country_value = ""
            var city_value = ""
            var name_value = ""
            var section_value = ""
            var email_value = ""
            var phone_number_value = ""

            if self.LIST.count > 0 {
                for i in 0...self.LIST.count - 1 {
                    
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
                    
                    // Имя
                    if self.LIST[i]["name"] as! String == "name" {
                        name_value = self.LIST[i]["text"] as! String
                        if name_value == "" {
                            error_alert = error_alert + "\n- " + setLocale(name: "EMPTY_NAME")
                        }
                    }
                    
                    // Раздел
                    if self.LIST[i]["name"] as! String == "section" {
                        section_value = self.LIST[i]["text"] as! String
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
                        phone_number_value = self.LIST[i]["text"] as! String
                        if phone_number_value.contains("_") {
                            error_alert = error_alert + "\n- " + setLocale(name: "INVALID_PHONE")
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
                params["country_id"] = self.current_country!["id"] as Any
                params["city_name"] = city_value as Any
                params["section_name"] = section_value as Any
                params["name"] = name_value as Any
                params["phone"] = phone_number_value as Any
                params["email"] = email_value as Any
                bid.sendCityBidToServer(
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
    
    func changeFlag(country: [String: Any], resign: Bool) {
        DispatchQueue.main.async(execute: {
            let flag_url = country["flag"] as! String
            self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
            
            if resign {
                self.phone.text = ""
                self.delegatePhone.resetMask(sourceMask: country["phone_mask_ios"] as! String, sourceValue: self.phone.text!)
            }
        })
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
        self.headerLabel.text = setLocale(name: "BECOME_PARTNER")
        
        self.sendRequestButton.setTitle(setLocale(name: "SEND_REQUEST"), for: .normal)
    }
    
    func loadAnketa() {
        self.LIST = Array<[String: Any]>()
        
        // Страна
        let country_field = [
            "cell": "country_cell",
            "height": CGFloat(90),
            "name": "country",
            "label": setLocale(name: "COUNTRY"),
            "text": self.address!["country"] as! String,
            "flag": self.current_country!["flag"] as! String
        ] as [String : Any]
        self.LIST.append(country_field)
        
        // Город
        let city_field = [
            "cell": "city_cell",
            "height": CGFloat(90),
            "name": "city",
            "label": setLocale(name: "CITY"),
            "text": self.address!["city"] as! String
        ] as [String : Any]
        self.LIST.append(city_field)
        
        // Раздел
        let section_field = [
            "cell": "section_cell",
            "height": CGFloat(90),
            "name": "section",
            "label": setLocale(name: "SECTION"),
            "text": ""
        ] as [String : Any]
        self.LIST.append(section_field)

        // Имя
        let name_field = [
            "cell": "text_field_cell",
            "height": CGFloat(90),
            "name": "name",
            "label": setLocale(name: "WHAT_IS_YOUR_NAME"),
            "text": "",
            "hint": "",
            "keyboard": UIKeyboardType.default,
            "capitalize": true
        ] as [String : Any]
        self.LIST.append(name_field)
        
        // Номер телефона
        let phone_field = [
            "cell": "phone_cell",
            "height": CGFloat(90),
            "name": "phone",
            "label": setLocale(name: "PHONE_NUMBER"),
            "text": "",
            "template": self.current_country!["phone_template"] as! String,
            "mask": self.current_country!["phone_mask_ios"] as! String,
            "keyboard": UIKeyboardType.phonePad,
            "capitalize": false
        ] as [String : Any]
        self.LIST.append(phone_field)
        
        // Email
        let email_field = [
            "cell": "text_field_cell",
            "height": CGFloat(90),
            "name": "email",
            "label": "Email",
            "text": "",
            "hint": "",
            "keyboard": UIKeyboardType.emailAddress,
            "capitalize": false
        ] as [String : Any]
        self.LIST.append(email_field)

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
        case "country_cell":
            (cell as! PartnerCityCountryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "city_cell":
            (cell as! PartnerCityCityCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "section_cell":
            (cell as! PartnerCitySectionCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "phone_cell":
            (cell as! PartnerCityPhoneCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_field_cell":
            (cell as! PartnerCityTextFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension PartnerCityViewController: BonsaiControllerDelegate {
    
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
