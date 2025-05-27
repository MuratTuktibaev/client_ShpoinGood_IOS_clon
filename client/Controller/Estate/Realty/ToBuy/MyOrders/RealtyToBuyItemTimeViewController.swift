//
//  RealtyToBuyItemTimeViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 20.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
//EstateToRentItemTimeViewController
class RealtyToBuyItemTimeViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyToBuyItemTimeVC"
    
    var IS_SHOWN = false
    
    var parentVC: RealtyToBuyItemBookingAnketaViewController?
    var secParentVC: RealtySellOutItemAnketaRequestViewController?
    var current_order: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var fromDescLabel: UILabel!
    @IBOutlet weak var fromTimeLabel: UILabel!
    @IBOutlet weak var fromTimeFieldLabel: UILabel!
    
    @IBOutlet weak var toDescLabel: UILabel!
    
    @IBOutlet weak var toTimeLabel: UILabel!
    @IBOutlet weak var toTimeFieldLabel: UILabel!
    
    
    @IBOutlet weak var wrongTimeLabel: UILabel!
    
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var toolBarLabel: UIBarButtonItem!
    
    var item_id: Int?
    var guest_time_from = ""
    
    var from_time = ""
    var to_time = ""
    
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
        
        
        DispatchQueue.main.async(execute: {
            self.fromDescLabel.text = setEstateLocale(name: "RENT_FROM")
            self.toDescLabel.text = setEstateLocale(name: "RENT_TO")
            self.wrongTimeLabel.text = ""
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
        
        if GloVar.shared.go_to_estate_main_from_booking {
            self.backFunction()
            return
        }
        
        let profile = ProfileEstate()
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
        self.parentVC = nil
        self.secParentVC = nil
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
        self.parentVC = nil
        self.secParentVC = nil
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var fromSelectTimeButton: MKButton!
    @IBAction func fromSelectTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(fromSelectTimeButton.rippleDuration) {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            
            var begin_date: Date?
            if self.from_time == "" || self.from_time == setEstateLocale(name: "SELECT_TIME") {
                begin_date = Date()
            } else {
                begin_date = getDateFromFormatString(date_str: self.fromTimeFieldLabel.text!, format_string: "HH:mm")
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.fromTimeFieldLabel.text = date_str
            })
            
            self.datePicker = UIDatePicker.init()
            if self.traitCollection.userInterfaceStyle == .dark {
                self.datePicker.backgroundColor = COLOR_APP_TEXT_DARK
                self.datePicker.layer.backgroundColor = COLOR_APP_TEXT_DARK.cgColor
            } else {
                self.datePicker.backgroundColor = COLOR_APP_BACK
                self.datePicker.layer.backgroundColor = COLOR_APP_BACK.cgColor
            }
            
            if #available(iOS 13.4, *) {
                self.datePicker.preferredDatePickerStyle = .wheels
            }
            
            self.datePicker.autoresizingMask = .flexibleWidth
            self.datePicker.datePickerMode = .time
            self.datePicker.locale = Locale(identifier: GloVar.shared.getCurrentEstateLocale())
            self.datePicker.date = begin_date!
            self.datePicker.tag = 1
            self.datePicker.addTarget(
                self,
                action: #selector(self.fromTimeChanged(_:)),
                for: .valueChanged
            )
            self.datePicker.frame = CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 300)
            self.view.addSubview(self.datePicker)
            
            self.toolBar = UIToolbar(frame: CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 50))
            //self.toolBar.barStyle = .blackTranslucent
            self.toolBar.barTintColor = COLOR_APP_BACK
            let cancel_button = UIBarButtonItem(
                title: setEstateLocale(name: "CANCEL"),
                style: .done,
                target: self,
                action: #selector(self.fromTimeCancelButtonClick)
            )
            cancel_button.tintColor = COLOR_APP_PURPLE
            self.toolBarLabel = UIBarButtonItem(
                title: "",
                style: .plain,
                target: nil,
                action: nil
            )
            self.toolBarLabel.tintColor = COLOR_APP_TEXT_DARK
            let done_button = UIBarButtonItem(
                title: setEstateLocale(name: "TO_SELECT"),
                style: .done,
                target: self,
                action: #selector(self.fromTimeDoneButtonClick)
            )
            done_button.tintColor = COLOR_APP_PURPLE
            self.toolBar.items = [
                cancel_button,
                UIBarButtonItem(
                    barButtonSystemItem: .flexibleSpace,
                    target: nil,
                    action: nil
                ),
                self.toolBarLabel,
                UIBarButtonItem(
                    barButtonSystemItem: .flexibleSpace,
                    target: nil,
                    action: nil
                ),
                done_button
            ]
            self.toolBar.sizeToFit()
            self.view.addSubview(self.toolBar)
        }
    }
    
    @IBOutlet weak var toSelectTimeButton: MKButton!
    @IBAction func toSelectTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(toSelectTimeButton.rippleDuration) {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            
            var begin_date: Date?
            if self.to_time == "" || self.to_time == setEstateLocale(name: "SELECT_TIME") {
                begin_date = Date()
            } else {
                begin_date = getDateFromFormatString(date_str: self.toTimeFieldLabel.text!, format_string: "HH:mm")
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.toTimeFieldLabel.text = date_str
            })
            
            self.datePicker = UIDatePicker.init()
            if self.traitCollection.userInterfaceStyle == .dark {
                self.datePicker.backgroundColor = COLOR_APP_TEXT_DARK
                self.datePicker.layer.backgroundColor = COLOR_APP_TEXT_DARK.cgColor
            } else {
                self.datePicker.backgroundColor = COLOR_APP_BACK
                self.datePicker.layer.backgroundColor = COLOR_APP_BACK.cgColor
            }
            
            if #available(iOS 13.4, *) {
                self.datePicker.preferredDatePickerStyle = .wheels
            }
            
            self.datePicker.autoresizingMask = .flexibleWidth
            self.datePicker.datePickerMode = .time
            self.datePicker.locale = Locale(identifier: GloVar.shared.getCurrentEstateLocale())
            self.datePicker.date = begin_date!
            self.datePicker.tag = 2
            self.datePicker.addTarget(
                self,
                action: #selector(self.toTimeChanged(_:)),
                for: .valueChanged
            )
            self.datePicker.frame = CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 300)
            self.view.addSubview(self.datePicker)
            
            self.toolBar = UIToolbar(frame: CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 50))
            //self.toolBar.barStyle = .blackTranslucent
            self.toolBar.barTintColor = COLOR_APP_BACK
            let cancel_button = UIBarButtonItem(
                title: setEstateLocale(name: "CANCEL"),
                style: .done,
                target: self,
                action: #selector(self.toTimeCancelButtonClick)
            )
            cancel_button.tintColor = COLOR_APP_PURPLE
            self.toolBarLabel = UIBarButtonItem(
                title: "",
                style: .plain,
                target: nil,
                action: nil
            )
            self.toolBarLabel.tintColor = COLOR_APP_TEXT_DARK
            let done_button = UIBarButtonItem(
                title: setEstateLocale(name: "TO_SELECT"),
                style: .done,
                target: self,
                action: #selector(self.toTimeDoneButtonClick)
            )
            done_button.tintColor = COLOR_APP_PURPLE
            self.toolBar.items = [
                cancel_button,
                UIBarButtonItem(
                    barButtonSystemItem: .flexibleSpace,
                    target: nil,
                    action: nil
                ),
                self.toolBarLabel,
                UIBarButtonItem(
                    barButtonSystemItem: .flexibleSpace,
                    target: nil,
                    action: nil
                ),
                done_button
            ]
            self.toolBar.sizeToFit()
            self.view.addSubview(self.toolBar)
        }
    }
    
    @objc func fromTimeChanged(_ sender: UIDatePicker?) {
        if let date = sender?.date {
            let date_str = getFormatStringFromDate(date: date, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            
            DispatchQueue.main.async(execute: {
                self.fromTimeFieldLabel.text = date_str
            })
            self.from_time = date_str
            
        }
    }
    
    @objc func toTimeChanged(_ sender: UIDatePicker?) {
        if let date = sender?.date {
            let date_str = getFormatStringFromDate(date: date, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            
            DispatchQueue.main.async(execute: {
                self.toTimeFieldLabel.text = date_str
            })
            self.to_time = date_str
        }
    }
    
    @objc func fromTimeDoneButtonClick() {
        self.from_time = self.fromTimeFieldLabel.text ?? setEstateLocale(name: "SELECT_TIME")
        self.to_time = self.toTimeFieldLabel.text ?? setEstateLocale(name: "SELECT_TIME")
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
        
        guard let from_date = getDateFromFormatString(date_str: self.from_time, format_string: "HH:mm"),
              let to_date = getDateFromFormatString(date_str: self.to_time, format_string: "HH:mm")
        else { return }
        
        var wrong_text = ""
        if to_date < from_date {
            wrong_text = setEstateLocale(name: "ALERT_WRONG_TIME")
            wrong_text = wrong_text.replacingOccurrences(of: "{time}", with: self.guest_time_from)
        }
        
        DispatchQueue.main.async(execute: {
            self.wrongTimeLabel.text = wrong_text
        })
    }
    
    @objc func toTimeDoneButtonClick() {
        self.from_time = self.fromTimeFieldLabel.text ?? setEstateLocale(name: "SELECT_TIME")
        self.to_time = self.toTimeFieldLabel.text ?? setEstateLocale(name: "SELECT_TIME")
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
        
//        guard let from_date = getDateFromFormatString(date_str: self.from_time, format_string: "HH:mm"),
//              let to_date = getDateFromFormatString(date_str: self.to_time, format_string: "HH:mm")
//        else { return }
//
//        var wrong_text = ""
//        if to_date < from_date {
//            wrong_text = setEstateLocale(name: "ALERT_WRONG_TIME")
//            wrong_text = wrong_text.replacingOccurrences(of: "{time}", with: self.guest_time_from)
//        }
//
//        DispatchQueue.main.async(execute: {
//            self.wrongTimeLabel.text = wrong_text
//        })
    }
    
    @objc func fromTimeCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.fromTimeFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.from_time = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }
    
    @objc func toTimeCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.toTimeFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.to_time = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }
    
    @IBOutlet weak var saveTimeButton: MKButton!
    @IBAction func saveTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(saveTimeButton.rippleDuration) {
            
            DispatchQueue.main.async(execute: {
                if let parentVC = self.parentVC {
                    parentVC.to_time = self.to_time == "" ? nil : self.to_time
                    parentVC.from_time = self.from_time == "" ? nil : self.from_time
                    parentVC.buildPrepareRequest()
                    parentVC.buildAnketa()
                    self.parentVC = nil
                } else if let secParentVC = self.secParentVC {
                    secParentVC.to_time = self.to_time == "" ? nil : self.to_time
                    secParentVC.from_time = self.from_time == "" ? nil : self.from_time
                    secParentVC.buildPrepareRequest()
                    secParentVC.buildAnketa()
                    self.secParentVC = nil
                }
                self.performSegueToReturnBack()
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
            self.headerLabel.text = setEstateLocale(name: "TIME_TO_CALL")
            self.fromTimeLabel.text = setEstateLocale(name: "TIME_LABEL")
            self.toTimeLabel.text = setEstateLocale(name: "TIME_LABEL")
            self.fromTimeFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.toTimeFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.saveTimeButton.setTitle(setEstateLocale(name: "TO_SELECT"), for: .normal)
        })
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

