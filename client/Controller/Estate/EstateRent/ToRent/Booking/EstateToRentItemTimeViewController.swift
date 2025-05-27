//
//  EstateToRentItemTimeViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateToRentItemTimeViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentItemTimeVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateToRentItemBookingAnketaViewController?
    
    var current_order: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var timeFieldLabel: UILabel!
    
    @IBOutlet weak var wrongTimeLabel: UILabel!
    
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var toolBarLabel: UIBarButtonItem!
    
    var item_id: Int?
    var guest_time_from = ""
    
    var arrival_time = ""
    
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
            var time_desc = ""

            if self.guest_time_from != "" {
                time_desc = setEstateLocale(name: "TIME_TO_DESC")
                time_desc = time_desc.replacingOccurrences(of: "{time}", with: self.guest_time_from)
            }
            
            self.descLabel.text = time_desc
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
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var selectTimeButton: MKButton!
    @IBAction func selectTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectTimeButton.rippleDuration) {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()

            var begin_date: Date?
            if self.arrival_time == "" {
                begin_date = Date()
            } else {
                begin_date = getDateFromFormatString(date_str: self.timeFieldLabel.text!, format_string: "HH:mm")
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.timeFieldLabel.text = date_str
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
                action: #selector(self.timeChanged(_:)),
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
                action: #selector(self.onTimeCancelButtonClick)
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
                action: #selector(self.onTimeDoneButtonClick)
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
    @objc func timeChanged(_ sender: UIDatePicker?) {
        if let date = sender?.date {
            let date_str = getFormatStringFromDate(date: date, format_string: "HH:mm", locale: NSLocale(localeIdentifier: "en_GB") as Locale)
            DispatchQueue.main.async(execute: {
                self.timeFieldLabel.text = date_str
            })
            self.arrival_time = date_str
        }
    }
    @objc func onTimeDoneButtonClick() {
        self.arrival_time = self.timeFieldLabel.text!
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()

        let from_date = getDateFromFormatString(date_str: self.guest_time_from, format_string: "HH:mm")
        let check_date = getDateFromFormatString(date_str: self.arrival_time, format_string: "HH:mm")

        var wrong_text = ""
        if self.guest_time_from != "" {
            if check_date! < from_date! {
                wrong_text = setEstateLocale(name: "ALERT_WRONG_TIME")
                wrong_text = wrong_text.replacingOccurrences(of: "{time}", with: self.guest_time_from)
            }
        }
        
        DispatchQueue.main.async(execute: {
            self.wrongTimeLabel.text = wrong_text
        })
    }
    
    @objc func onTimeCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.timeFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
            self.arrival_time = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }

    @IBOutlet weak var saveTimeButton: MKButton!
    @IBAction func saveTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(saveTimeButton.rippleDuration) {
            
            DispatchQueue.main.async(execute: {
                self.parentVC!.arrival_time = self.arrival_time == "" ? nil : self.arrival_time
                self.parentVC!.buildPrepareRequest()
                self.parentVC!.refreshAnketa()
                self.parentVC = nil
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
            self.headerLabel.text = setEstateLocale(name: "ARRIVAL_TIME")
            self.timeLabel.text = setEstateLocale(name: "TIME_LABEL")
            self.timeFieldLabel.text = setEstateLocale(name: "SELECT_TIME")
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

