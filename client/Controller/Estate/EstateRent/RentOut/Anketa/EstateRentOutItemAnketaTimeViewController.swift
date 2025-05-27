//
//  EstateRentOutItemAnketaTimeViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 14.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemAnketaTimeViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAnketaTimeVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateRentOutItemAnketaViewController?
    
    var current_order: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var timeFromLabel: UILabel!
    @IBOutlet weak var timeFromFieldLabel: UILabel!
    @IBOutlet weak var timeToLabel: UILabel!
    @IBOutlet weak var timeToFieldLabel: UILabel!
    
    @IBOutlet weak var timeFromContainerView: UIView!
    @IBOutlet weak var timeToContainerView: UIView!
    
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var toolBarLabel: UIBarButtonItem!
    
    var time_from = ""
    var time_to = ""
    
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
        
        self.anyTimeButton.layer.borderWidth = 0.5
        self.anyTimeButton.layer.cornerRadius = 12

        self.atTheTimeButton.layer.borderWidth = 0.5
        self.anyTimeButton.layer.cornerRadius = 12

        if self.time_from == "" {
            self.selectAnyTime()
        } else {
            self.selectAtTheTime()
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

    @IBOutlet weak var anyTimeButton: MKButton!
    @IBAction func anyTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(anyTimeButton.rippleDuration) {
            self.selectAnyTime()
        }
    }
    
    @IBOutlet weak var atTheTimeButton: MKButton!
    @IBAction func atTheTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(atTheTimeButton.rippleDuration) {
            self.selectAtTheTime()
        }
    }
    
    @IBOutlet weak var selectTimeFromButton: MKButton!
    @IBAction func selectTimeFromButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectTimeFromButton.rippleDuration) {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()

            var begin_date: Date?
            if self.timeFromFieldLabel.text == setEstateLocale(name: "SELECT_TIME") {
                begin_date = Date()
            } else {
                begin_date = getDateFromFormatString(date_str: self.timeFromFieldLabel.text!, format_string: "HH:mm")
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.timeFromFieldLabel.text = date_str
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
            self.datePicker.addTarget(
                self,
                action: #selector(self.timeFromChanged(_:)),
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
                action: #selector(self.onTimeFromCancelButtonClick)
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
                action: #selector(self.onTimeFromDoneButtonClick)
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
    @objc func timeFromChanged(_ sender: UIDatePicker?) {
        if let date = sender?.date {
            let date_str = getFormatStringFromDate(date: date, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.timeFromFieldLabel.text = date_str
            })
        }
    }
    @objc func onTimeFromDoneButtonClick() {
        self.time_from = self.timeFromFieldLabel.text!
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
    }
    
    @objc func onTimeFromCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.timeFromFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.time_from = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }

    @IBOutlet weak var selectTimeToButton: MKButton!
    @IBAction func selectTimeToButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectTimeToButton.rippleDuration) {

            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()

            var begin_date: Date?
            if self.timeToFieldLabel.text == setEstateLocale(name: "SELECT_TIME") {
                begin_date = Date()
            } else {
                begin_date = getDateFromFormatString(date_str: self.timeToFieldLabel.text!, format_string: "HH:mm")
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.timeToFieldLabel.text = date_str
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
            self.datePicker.addTarget(
                self,
                action: #selector(self.timeToChanged(_:)),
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
                action: #selector(self.onTimeToCancelButtonClick)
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
                action: #selector(self.onTimeToDoneButtonClick)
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
    @objc func timeToChanged(_ sender: UIDatePicker?) {
        if let date = sender?.date {
            let date_str = getFormatStringFromDate(date: date, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.timeToFieldLabel.text = date_str
            })
        }
    }
    @objc func onTimeToDoneButtonClick() {
        self.time_to = self.timeToFieldLabel.text!
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
    }
    
    @objc func onTimeToCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.timeToFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.time_to = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }

    @IBOutlet weak var selectTimeRangeButton: MKButton!
    @IBAction func selectTimeRangeButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectTimeRangeButton.rippleDuration) {
            if self.time_from == "" {
                self.showErrorAlert(error: setEstateLocale(name: "SELECT_TIME") + " " + setEstateLocale(name: "RENT_FROM"))
                return
            }
            
            if self.time_to == "" {
                self.showErrorAlert(error: setEstateLocale(name: "SELECT_TIME") + " " + setEstateLocale(name: "RENT_TO"))
                return
            }
            
            DispatchQueue.main.async(execute: {
                if self.parentVC!.anketa!.count > 0 {
                    for i in 0...self.parentVC!.anketa!.count - 1 {
                        if self.parentVC!.anketa![i]["type"] as! String == "time_range" {
                            if self.parentVC!.anketa![i]["key"] as! String == "guest_time" {
                                self.parentVC!.anketa![i]["guest_time_from"] = self.time_from
                                self.parentVC!.anketa![i]["guest_time_to"] = self.time_to
                                GloVar.shared.setPref(key: PREF_ESTATE_RENT_OUT_ANKETA, value: array_to_json_str(from: self.parentVC!.anketa!)!)
                                break
                            }
                        }
                    }
                }
                
                //self.parentVC!.refreshAnketa()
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
            self.headerLabel.text = setEstateLocale(name: "RECEPTION_TIME")
            self.timeFromLabel.text = setEstateLocale(name: "RENT_FROM")
            self.timeToLabel.text = setEstateLocale(name: "RENT_TO")
            
            self.anyTimeButton.setTitle(setEstateLocale(name: "ANY"), for: .normal)
            self.atTheTimeButton.setTitle(setEstateLocale(name: "AT_THE_TIME"), for: .normal)
            self.selectTimeRangeButton.setTitle(setEstateLocale(name: "TO_SELECT"), for: .normal)
        })
    }
    
    func selectAnyTime() {
        DispatchQueue.main.async(execute: {
            self.anyTimeButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
            self.anyTimeButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
            self.anyTimeButton.layer.masksToBounds = true
            let anytime_title = NSAttributedString(string: setEstateLocale(name: "ANY"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
            self.anyTimeButton.setAttributedTitle(anytime_title, for: .normal)
            
            self.atTheTimeButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
            self.atTheTimeButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
            self.atTheTimeButton.layer.masksToBounds = true
            let attime_title = NSAttributedString(string: setEstateLocale(name: "AT_THE_TIME"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
            self.atTheTimeButton.setAttributedTitle(attime_title, for: .normal)
            
            self.time_from = ""
            self.time_to = ""
            self.timeFromFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.timeToFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.timeFromContainerView.isHidden = true
            self.timeToContainerView.isHidden = true
        })
    }
    
    func selectAtTheTime() {
        DispatchQueue.main.async(execute: {
            self.anyTimeButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
            self.anyTimeButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
            self.anyTimeButton.layer.masksToBounds = true
            let anytime_title = NSAttributedString(string: setEstateLocale(name: "ANY"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
            self.anyTimeButton.setAttributedTitle(anytime_title, for: .normal)
            
            self.atTheTimeButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
            self.atTheTimeButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
            self.atTheTimeButton.layer.masksToBounds = true
            let attime_title = NSAttributedString(string: setEstateLocale(name: "AT_THE_TIME"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
            self.atTheTimeButton.setAttributedTitle(attime_title, for: .normal)
            
            if self.time_from == "" {
                self.timeFromFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            } else {
                self.timeFromFieldLabel.text = self.time_from
            }
            if self.time_to == "" {
                self.timeToFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            } else {
                self.timeToFieldLabel.text = self.time_to
            }
            self.timeFromContainerView.isHidden = false
            self.timeToContainerView.isHidden = false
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
