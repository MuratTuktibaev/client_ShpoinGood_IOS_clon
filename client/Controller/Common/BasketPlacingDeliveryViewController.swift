//
//  BasketPlacingDeliveryViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BasketPlacingDeliveryViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BasketPlacingDeliveryVC"
    
    var IS_SHOWN = false
    
    var parentVC: BasketPlacingViewController?
    
    var current_order: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var dateFieldLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var timeFieldLabel: UILabel!
    
    @IBOutlet weak var dateContainerView: UIView!
    @IBOutlet weak var timeContainerView: UIView!
    @IBOutlet weak var readinessContainerView: UIView!
    @IBOutlet weak var readinessDescLabel: UILabel!
    
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var toolBarLabel: UIBarButtonItem!
    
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
            
            self.byReadnessButton.layer.borderWidth = 0.5
            self.byReadnessButton.layer.cornerRadius = 12
            
            self.atTheTimeButton.layer.borderWidth = 0.5
            self.byReadnessButton.layer.cornerRadius = 12
            
            if self.current_order!["delivery_date"] as! String == "" {
                self.selectByReadness()
            } else {
                self.selectAtTheTime()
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
    @IBOutlet weak var backButton: MKButton!
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        self.performSegueToReturnBack()
    }

    @IBOutlet weak var byReadnessButton: MKButton!
    @IBAction func byReadnessButton_Click(_ sender: Any) {
        GloVar.shared.delay(byReadnessButton.rippleDuration) {
            self.selectByReadness()
        }
    }
    
    @IBOutlet weak var atTheTimeButton: MKButton!
    @IBAction func atTheTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(atTheTimeButton.rippleDuration) {
            self.selectAtTheTime()
        }
    }
    
    @IBOutlet weak var selectDateButton: MKButton!
    @IBAction func selectDateButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectDateButton.rippleDuration) {

            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()

            var begin_date: Date?
            if self.dateFieldLabel.text == setLocale(name: "SELECT_DATE") {
                begin_date = self.getNextWorkingDate(from: Date(), skipTodayIfClosed: true)
            } else {
                begin_date = getDateFromFormatString(date_str: self.dateFieldLabel.text!, format_string: "dd.MM.yyyy")
            }
            
            if let bd = begin_date {
                begin_date = self.getNextWorkingDate(from: bd, skipTodayIfClosed: false)
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "dd.MM.yyyy")
            let week_day_str = getFormatStringFromDate(date: begin_date!, format_string: "EEEE")
            DispatchQueue.main.async(execute: {
                self.dateFieldLabel.text = date_str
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
            self.datePicker.datePickerMode = .date
            self.datePicker.locale = Locale(identifier: GloVar.shared.getCurrentLocale())
            self.datePicker.date = begin_date!
            self.datePicker.minimumDate = self.getNextWorkingDate(from: Date(), skipTodayIfClosed: true)
            self.datePicker.addTarget(
                self,
                action: #selector(self.dateChanged(_:)),
                for: .valueChanged
            )
            self.datePicker.frame = CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 300)
            self.view.addSubview(self.datePicker)
            
            self.toolBar = UIToolbar(frame: CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 50))
            //self.toolBar.barStyle = .blackTranslucent
            self.toolBar.barTintColor = COLOR_APP_BACK
            let cancel_button = UIBarButtonItem(
                title: setLocale(name: "CANCEL"),
                style: .done,
                target: self,
                action: #selector(self.onDateCancelButtonClick)
            )
            cancel_button.tintColor = COLOR_APP_PURPLE
            self.toolBarLabel = UIBarButtonItem(
                title: week_day_str,
                style: .plain,
                target: nil,
                action: nil
            )
            self.toolBarLabel.tintColor = COLOR_APP_TEXT_DARK
            let done_button = UIBarButtonItem(
                title: setLocale(name: "TO_SELECT"),
                style: .done,
                target: self,
                action: #selector(self.onDateDoneButtonClick)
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
    @objc func dateChanged(_ sender: UIDatePicker?) {
        if let date = sender?.date {
            let correctedDate = self.getNextWorkingDate(from: date, skipTodayIfClosed: false)
            if correctedDate != date {
                sender?.setDate(correctedDate, animated: true)
            }
            let date_str = getFormatStringFromDate(date: correctedDate, format_string: "dd.MM.yyyy")
            self.dateFieldLabel.text = date_str
            let week_day_str = getFormatStringFromDate(date: correctedDate, format_string: "EEEE")
            self.toolBarLabel.title = week_day_str
        }
    }
    @objc func onDateDoneButtonClick() {
        self.current_order!["delivery_date"] = self.dateFieldLabel.text!
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
    }
    
    @objc func onDateCancelButtonClick() {
        self.dateFieldLabel.text = setLocale(name: "SELECT_DATE")
        self.current_order!["delivery_date"] = ""
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
    }
    
    @IBOutlet weak var selectTimeButton: MKButton!
    @IBAction func selectTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectTimeButton.rippleDuration) {
            if self.dateFieldLabel.text == setLocale(name: "SELECT_DATE") {
                self.showErrorAlert(error: setLocale(name: "SELECT_DATE"))
                return
            }

            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()

            // Получите текущую дату и время
            let currentDate = Date()
            // Добавьте 60 минут к текущему времени
            let minDate = Calendar.current.date(byAdding: .minute, value: 60, to: currentDate) ?? currentDate

            var currentSelectedDate = currentDate
            var isToday = false
            if let delivery_date = self.dateFieldLabel.text, delivery_date != setLocale(name: "SELECT_DATE") {
                currentSelectedDate = getDateFromFormatString(date_str: delivery_date, format_string: "dd.MM.yyyy") ?? currentDate
                let todayStr = getFormatStringFromDate(date: currentDate, format_string: "dd.MM.yyyy")
                if delivery_date == todayStr {
                    isToday = true
                }
            }

            var pickerMinDate: Date?
            var pickerMaxDate: Date?
            if let wDates = self.getWorkingDates(for: currentSelectedDate) {
                let openingPlus60 = Calendar.current.date(byAdding: .minute, value: 60, to: wDates.from) ?? wDates.from
                pickerMinDate = openingPlus60
                pickerMaxDate = wDates.to
                if isToday {
                    pickerMinDate = max(minDate, openingPlus60)
                }
            }

            var begin_date: Date?
            if self.timeFieldLabel.text == setLocale(name: "SELECT_TIME") {
                begin_date = pickerMinDate ?? minDate
            } else {
                begin_date = getDateFromFormatString(date_str: self.timeFieldLabel.text!, format_string: "HH:mm")
                if let bDate = begin_date {
                    let calendar = Calendar.current
                    var timeComponents = calendar.dateComponents([.hour, .minute], from: bDate)
                    var todayComponents = calendar.dateComponents([.year, .month, .day], from: pickerMinDate ?? minDate)
                    todayComponents.hour = timeComponents.hour
                    todayComponents.minute = timeComponents.minute
                    begin_date = calendar.date(from: todayComponents)
                    
                    if let pMin = pickerMinDate, begin_date! < pMin {
                        begin_date = pMin
                    }
                    if let pMax = pickerMaxDate, begin_date! > pMax {
                        begin_date = pMax
                    }
                }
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
            self.datePicker.locale = Locale(identifier: GloVar.shared.getCurrentLocale())
            
            self.datePicker.date = begin_date!
            if let pMin = pickerMinDate {
                self.datePicker.minimumDate = pMin
            }
            if let pMax = pickerMaxDate {
                self.datePicker.maximumDate = pMax
            }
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
                title: setLocale(name: "CANCEL"),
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
                title: setLocale(name: "TO_SELECT"),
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
            self.timeFieldLabel.text = date_str
        }
    }
    @objc func onTimeDoneButtonClick() {
        self.current_order!["delivery_time"] = self.timeFieldLabel.text!
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()

        let working_from = self.current_order!["working_from"] as! String
        let working_to = self.current_order!["working_to"] as! String
        if (
            working_from != "" &&
            working_to != ""
        ) {
            func timeToMinutes(_ time: String) -> Int? {
                let parts = time.split(separator: ":").map { String($0) }
                if parts.count != 2 { return nil }
                guard let hours = Int(parts[0]), let minutes = Int(parts[1]) else { return nil }
                return hours * 60 + minutes
            }
            
            guard let fromMinutes = timeToMinutes(working_from),
                  let toMinutes = timeToMinutes(working_to),
                  let checkMinutes = timeToMinutes(self.timeFieldLabel.text!)
            else {
                return
            }
            
            let beginMinutes = fromMinutes
            var valid = false
            if fromMinutes == toMinutes {
                valid = true
            } else if toMinutes > fromMinutes {
                valid = checkMinutes >= beginMinutes && checkMinutes <= toMinutes
            } else {
                valid = checkMinutes >= beginMinutes || checkMinutes <= toMinutes
            }
            
            if !valid {
                let time_begin_str = working_from
                let time_end_str = working_to
                
                var alert_text = setLocale(name: "DELIVERY_TIME_SELECT_ALERT")
                if let method = self.current_order?["method"] as? String, method == "pickup" {
                    alert_text = setLocale(name: "PICKUP_TIME_SELECT_ALERT")
                }
                alert_text = alert_text.replacingOccurrences(of: "{time_begin}", with: time_begin_str)
                alert_text = alert_text.replacingOccurrences(of: "{time_end}", with: time_end_str)
                
                self.showErrorAlert(error: alert_text)
                
                DispatchQueue.main.async(execute: {
                    self.timeFieldLabel.text = setLocale(name: "SELECT_TIME")
                })
            }

            }
        }
    
    @objc func onTimeCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.timeFieldLabel.text = setLocale(name: "SELECT_TIME")
            self.current_order!["delivery_time"] = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }

    @IBOutlet weak var selectDeliveryTimeButton: MKButton!
    @IBAction func selectDeliveryTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectDeliveryTimeButton.rippleDuration) {
            if self.dateContainerView.isHidden == false {
                let delivery_date = self.current_order!["delivery_date"] as! String
                let delivery_time = self.current_order!["delivery_time"] as! String
                if delivery_date == "" {
                    self.showErrorAlert(error: setLocale(name: "SELECT_DATE"))
                    return
                }
                
                if delivery_time == "" {
                    self.showErrorAlert(error: setLocale(name: "SELECT_TIME"))
                    return
                }
                    
                
                let selected_date_time_str = delivery_date + " " + delivery_time
                let dt = getDateFromFormatString(date_str: selected_date_time_str, format_string: "dd.MM.yyyy HH:mm")
                let now = Date()
                if dt! <= now {
                    self.showErrorAlert(error: setLocale(name: "TIME_LATE"))
                    return
                }
            }
            
            DispatchQueue.main.async(execute: {
                self.parentVC!.current_order = self.current_order!
                self.parentVC!.table_view.reloadData()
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
        self.headerLabel.text = setLocale(name: "SELECT_TIME_AND_DATE")
        self.dateLabel.text = setLocale(name: "DATE_LABEL")
        self.timeLabel.text = setLocale(name: "TIME_LABEL")
        self.readinessDescLabel.text = setLocale(name: "PREORDER_PREPARE_AFTER_OPENING")
        
        self.byReadnessButton.setTitle(setLocale(name: "BY_READINESS"), for: .normal)
        self.atTheTimeButton.setTitle(setLocale(name: "AT_THE_TIME"), for: .normal)
        self.selectDeliveryTimeButton.setTitle(setLocale(name: "TO_SELECT"), for: .normal)
    }
    
    func selectByReadness() {
        DispatchQueue.main.async(execute: {
            self.byReadnessButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
            self.byReadnessButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
            self.byReadnessButton.layer.masksToBounds = true
            let readness_title = NSAttributedString(string: setLocale(name: "BY_READINESS"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
            self.byReadnessButton.setAttributedTitle(readness_title, for: .normal)
            
            self.atTheTimeButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
            self.atTheTimeButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
            self.atTheTimeButton.layer.masksToBounds = true
            let attime_title = NSAttributedString(string: setLocale(name: "AT_THE_TIME"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
            self.atTheTimeButton.setAttributedTitle(attime_title, for: .normal)
            
            self.current_order!["delivery_date"] = ""
            self.current_order!["delivery_time"] = ""
            self.dateFieldLabel.text = setLocale(name: "SELECT_DATE")
            self.timeFieldLabel.text = setLocale(name: "SELECT_TIME")
            self.dateContainerView.isHidden = true
            self.timeContainerView.isHidden = true
            self.readinessContainerView.isHidden = false
        })
    }
    
    func selectAtTheTime() {
        DispatchQueue.main.async(execute: {
            self.byReadnessButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
            self.byReadnessButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
            self.byReadnessButton.layer.masksToBounds = true
            let readness_title = NSAttributedString(string: setLocale(name: "BY_READINESS"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
            self.byReadnessButton.setAttributedTitle(readness_title, for: .normal)
            
            self.atTheTimeButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
            self.atTheTimeButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
            self.atTheTimeButton.layer.masksToBounds = true
            let attime_title = NSAttributedString(string: setLocale(name: "AT_THE_TIME"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
            self.atTheTimeButton.setAttributedTitle(attime_title, for: .normal)
            
            if self.current_order!["delivery_date"] as! String == "" {
                self.dateFieldLabel.text = setLocale(name: "SELECT_DATE")
            } else {
                self.dateFieldLabel.text = self.current_order!["delivery_date"] as? String
            }
            if self.current_order!["delivery_time"] as! String == "" {
                self.timeFieldLabel.text = setLocale(name: "SELECT_TIME")
            } else {
                self.timeFieldLabel.text = self.current_order!["delivery_time"] as? String
            }
            self.dateContainerView.isHidden = false
            self.timeContainerView.isHidden = false
            self.readinessContainerView.isHidden = true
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

extension BasketPlacingDeliveryViewController {
    func getNextWorkingDate(from date: Date, skipTodayIfClosed: Bool) -> Date {
        let calendar = Calendar.current
        var targetDate = date
        
        if skipTodayIfClosed {
            let nowPlus60 = calendar.date(byAdding: .minute, value: 60, to: Date()) ?? Date()
            var isBeyondWorkingHours = false
            
            if let wDates = self.getWorkingDates(for: targetDate) {
                if nowPlus60 > wDates.to {
                    isBeyondWorkingHours = true
                }
            } else {
                isBeyondWorkingHours = true
            }
            
            if isBeyondWorkingHours {
                targetDate = calendar.date(byAdding: .day, value: 1, to: targetDate) ?? targetDate
            }
        }
        
        // Skip weekends (1 = Sunday, 7 = Saturday)
        while true {
            let weekday = calendar.component(.weekday, from: targetDate)
            if weekday == 1 || weekday == 7 {
                targetDate = calendar.date(byAdding: .day, value: 1, to: targetDate) ?? targetDate
            } else {
                break
            }
        }
        
        return targetDate
    }
    
    func getWorkingDates(for date: Date) -> (from: Date, to: Date)? {
        let working_from = self.current_order?["working_from"] as? String ?? ""
        let working_to = self.current_order?["working_to"] as? String ?? ""
        if working_from == "" || working_to == "" { return nil }
        
        let calendar = Calendar.current
        var fromComponents = calendar.dateComponents([.year, .month, .day], from: date)
        var toComponents = fromComponents
        
        let fromParts = working_from.split(separator: ":").map { String($0) }
        let toParts = working_to.split(separator: ":").map { String($0) }
        
        if fromParts.count == 2, toParts.count == 2,
           let fH = Int(fromParts[0]), let fM = Int(fromParts[1]),
           let tH = Int(toParts[0]), let tM = Int(toParts[1]) {
            
            fromComponents.hour = fH
            fromComponents.minute = fM
            
            toComponents.hour = tH
            toComponents.minute = tM
            
            if let fromDate = calendar.date(from: fromComponents),
               var toDate = calendar.date(from: toComponents) {
                
                // If closing time is less than opening time (e.g. open till 04:00 AM)
                if toDate <= fromDate {
                    toDate = calendar.date(byAdding: .day, value: 1, to: toDate) ?? toDate
                }
                
                return (from: fromDate, to: toDate)
            }
        }
        return nil
    }
}
