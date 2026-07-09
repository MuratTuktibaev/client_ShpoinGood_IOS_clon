//
//  ProfileBonusHistoryViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 22.02.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileBonusHistoryDateCell: UITableViewCell {
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusHistoryViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusHistoryViewController?
}

class ProfileBonusHistoryEarnedCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusHistoryViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            self.descLabel.text = self.field!["desc"] as? String
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusHistoryViewController?
}

class ProfileBonusHistorySpentCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusHistoryViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            self.descLabel.text = self.field!["desc"] as? String
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusHistoryViewController?
}

class ProfileBonusHistoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileBonusHistoryVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var availableHeaderLabel: UILabel!
    @IBOutlet weak var availableValueLabel: UILabel!
    
    @IBOutlet weak var periodHeaderLabel: UILabel!
    @IBOutlet weak var periodValueLabel: UILabel!
    
    @IBOutlet weak var balanceBackView: UIView!
    @IBOutlet weak var balanceHeaderLabel: UILabel!
    @IBOutlet weak var balabceValueLabel: UILabel!
    
    @IBOutlet weak var selectPeriodBackView: UIView!
    @IBOutlet weak var selectPeriodHeaderLabel: UILabel!
    @IBOutlet weak var selectPeriodBeginValueLabel: UILabel!
    @IBOutlet weak var selectPeriodEndValueLabel: UILabel!
    
    var date_from = ""
    var date_to = ""
    var selected_date = ""
    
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
            
            self.balanceBackView.isHidden = true
            self.selectPeriodBackView.isHidden = true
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshBonusHistory()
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

    @IBOutlet weak var periodSelectButton: MKButton!
    @IBAction func periodSelectButton_Click(_ sender: Any) {
        GloVar.shared.delay(periodSelectButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.selectPeriodBeginValueLabel.text = setLocale(name: "BEGIN")
                self.selectPeriodEndValueLabel.text = setLocale(name: "END")
                self.selectPeriodBackView.isHidden = false
            })
        }
    }
    
    @IBOutlet weak var selectPeriodBeginButton: MKButton!
    @IBAction func selectPeriodBeginButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectPeriodBeginButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.toolBar.removeFromSuperview()
                self.datePicker.removeFromSuperview()
                
                let begin_date = Date()
                let date_show_str = getFormatStringFromDate(date: begin_date, format_string: "dd.MM.yyyy")
                self.selectPeriodBeginValueLabel.text = date_show_str
                let week_day_str = getFormatStringFromDate(date: begin_date, format_string: "EEEE")
                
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
                self.datePicker.date = begin_date
                self.datePicker.addTarget(
                    self,
                    action: #selector(self.dateBeginChanged(_:)),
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
                    action: #selector(self.onDateBeginCancelButtonClick)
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
                    action: #selector(self.onDateBeginDoneButtonClick)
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
            })
        }
    }
    @objc func dateBeginChanged(_ sender: UIDatePicker?) {
        DispatchQueue.main.async(execute: {
            if let date = sender?.date {
                let date_show_str = getFormatStringFromDate(date: date, format_string: "dd.MM.yyyy")
                let week_day_str = getFormatStringFromDate(date: date, format_string: "EEEE")
                self.toolBarLabel.title = week_day_str
                
                self.selectPeriodBeginValueLabel.text = date_show_str
            }
        })
    }
    @objc func onDateBeginDoneButtonClick() {
        DispatchQueue.main.async(execute: {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }
    
    @objc func onDateBeginCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.selectPeriodBeginValueLabel.text = setLocale(name: "BEGIN")
            
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }

    @IBOutlet weak var selectPeriodEndButton: MKButton!
    @IBAction func selectPeriodEndButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectPeriodEndButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.toolBar.removeFromSuperview()
                self.datePicker.removeFromSuperview()
                
                let end_date = Date()
                let date_show_str = getFormatStringFromDate(date: end_date, format_string: "dd.MM.yyyy")
                self.selectPeriodEndValueLabel.text = date_show_str
                let week_day_str = getFormatStringFromDate(date: end_date, format_string: "EEEE")
                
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
                self.datePicker.date = end_date
                self.datePicker.addTarget(
                    self,
                    action: #selector(self.dateEndChanged(_:)),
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
                    action: #selector(self.onDateEndCancelButtonClick)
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
                    action: #selector(self.onDateEndDoneButtonClick)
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

            })
        }
    }
    @objc func dateEndChanged(_ sender: UIDatePicker?) {
        
        DispatchQueue.main.async(execute: {
            if let date = sender?.date {
                let date_show_str = getFormatStringFromDate(date: date, format_string: "dd.MM.yyyy")
                let week_day_str = getFormatStringFromDate(date: date, format_string: "EEEE")
                self.toolBarLabel.title = week_day_str
                
                self.selectPeriodEndValueLabel.text = date_show_str
            }
        })
    }
    @objc func onDateEndDoneButtonClick() {
        
        DispatchQueue.main.async(execute: {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }
    
    @objc func onDateEndCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.selectPeriodEndValueLabel.text = setLocale(name: "END")
            
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        })
    }

    @IBOutlet weak var selectPeriodCancelButton: UIButton!
    @IBAction func selectPeriodCancelButton_Click(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            self.date_from = ""
            self.date_to = ""
            self.periodValueLabel.text = setLocale(name: "SELECT_PERIOD")
            self.selectPeriodBackView.isHidden = true
            self.balanceBackView.isHidden = true
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
        })
    }
    
    @IBOutlet weak var selectPeriodSelectButton: UIButton!
    @IBAction func selectPeriodSelectButton_Click(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            let period_begin_text = self.selectPeriodBeginValueLabel.text
            let period_end_text = self.selectPeriodEndValueLabel.text
            
            var alert_text = ""
            
            if period_begin_text == setLocale(name: "BEGIN") {
                alert_text = setLocale(name: "NO_PERIOD_BEGIN_ALERT")
            }
            
            if period_end_text == setLocale(name: "END") {
                if alert_text == "" {
                    alert_text = setLocale(name: "NO_PERIOD_END_ALERT")
                } else {
                    alert_text = alert_text + "\n" + setLocale(name: "NO_PERIOD_END_ALERT")
                }
            }
            
            var begin_dt: Date?
            var end_dt: Date?
            if alert_text == "" {
                begin_dt = getDateFromFormatString(date_str: period_begin_text!, format_string: "dd.MM.yyyy")
                end_dt = getDateFromFormatString(date_str: period_end_text!, format_string: "dd.MM.yyyy")
                let days = Calendar.current.dateComponents([.day], from: begin_dt!, to: end_dt!).day!
                if days > 365 {
                    alert_text = setLocale(name: "PERIOD_LIMIT_ALERT")
                }
                
                if end_dt! < begin_dt! {
                    if alert_text == "" {
                        alert_text = setLocale(name: "INCORRECT_PERIOD")
                    } else {
                        alert_text = alert_text + "\n" + setLocale(name: "INCORRECT_PERIOD")
                    }
                }
            }
            
            if alert_text != "" {
                self.showErrorAlert(error: alert_text)
                return
            }
            
            self.selectPeriodBackView.isHidden = true
            
            self.date_from = getFormatStringFromDate(date: begin_dt!, format_string: "yyyy-MM-dd")
            self.date_to = getFormatStringFromDate(date: end_dt!, format_string: "yyyy-MM-dd")
            
            self.refreshBonusHistoryList()
        })
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "BONUSES")
            self.availableHeaderLabel.text = setLocale(name: "AVAILABLE")
            self.periodHeaderLabel.text = setLocale(name: "PERIOD")
            self.periodValueLabel.text = setLocale(name: "SELECT_PERIOD")
            self.balanceHeaderLabel.text = setLocale(name: "BALANCE")
            
            self.selectPeriodHeaderLabel.text = setLocale(name: "SELECT_PERIOD")
            self.selectPeriodBeginValueLabel.text = setLocale(name: "BEGIN")
            self.selectPeriodEndValueLabel.text = setLocale(name: "END")
            
            self.selectPeriodCancelButton.setTitle(setLocale(name: "CANCEL"), for: .normal)
            self.selectPeriodSelectButton.setTitle(setLocale(name: "TO_SELECT"), for: .normal)
        })
    }
    
    func refreshBonusHistory() {
        DispatchQueue.main.async(execute: {
            self.balanceBackView.isHidden = true
            ProgressHUD.show()
            
            let profile = Profile()
            profile.getProfileBonusFromServer(
                activity: self,
                params: "",
                success: { bonus_data in
                    DispatchQueue.main.async(execute: {
                        // Доступно
                        let balance = bonus_data["balance"] as! [String: Any]
                        self.availableValueLabel.text = String(format: "%g", balance["current"] as! Double)
                        
                        // Список истории
                        self.refreshBonusHistoryList()
                    })
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
        })
    }
    
    func refreshBonusHistoryList() {
        DispatchQueue.main.async(execute: {
            self.balanceBackView.isHidden = false
            ProgressHUD.show()
            
            if self.date_from == "" || self.date_to == "" {
                self.periodValueLabel.text = setLocale(name: "SELECT_PERIOD")
                self.balanceBackView.isHidden = true
                ProgressHUD.dismiss()
                return
            }
            
            // Период
            let dt_from = getDateFromFormatString(date_str: self.date_from, format_string: "yyyy-MM-dd")
            let dt_from_show = getFormatStringFromDate(date: dt_from!, format_string: "dd.MM.yyyy")

            let dt_to = getDateFromFormatString(date_str: self.date_from, format_string: "yyyy-MM-dd")
            let dt_to_show = getFormatStringFromDate(date: dt_to!, format_string: "dd.MM.yyyy")
            self.periodValueLabel.text = dt_from_show + " - " + dt_to_show
            
            let profile = Profile()
            var params = [String: Any]()
            params["date_from"] = self.date_from
            params["date_to"] = self.date_to
            profile.getProfileBonusHistoryFromServer(
                activity: self,
                params: params,
                success: { history_data in
                    DispatchQueue.main.async(execute: {
                        self.LIST = Array<[String: Any]>()
                        
                        var balance = 0.0
                        if history_data.count > 0 {
                            for i in 0...history_data.count - 1 {
                                // Дата истории
                                var date_show_str = history_data[i]["date"] as! String
                                let dt = getDateFromFormatString(date_str: date_show_str, format_string: "yyyy-MM-dd")
                                date_show_str = getFormatStringFromDate(date: dt!, format_string: "dd.MM.yyyy")
                                let date_cell = [
                                    "cell": "date_cell" as Any,
                                    "height": CGFloat(0) as Any,
                                    "value": date_show_str
                                ]
                                self.LIST.append(date_cell)
                                
                                let items = history_data[i]["items"] as! Array<[String: Any]>
                                if items.count > 0 {
                                    for j in 0...items.count - 1 {
                                        let type = items[j]["type"] as! String
                                        let name = items[j]["name"] as! String
                                        let desc = items[j]["desc"] as! String
                                        let value_dbl = items[j]["cost"] as! Double
                                        let value_str = String(format: "%g", value_dbl)
                                        if type == "earning" {
                                            let earned_cell = [
                                                "cell": "earned_cell" as Any,
                                                "height": CGFloat(0) as Any,
                                                "name": name,
                                                "desc": desc,
                                                "value": "+" + value_str
                                            ]
                                            self.LIST.append(earned_cell)
                                            balance = balance + value_dbl
                                        } else {
                                            let spent_cell = [
                                                "cell": "spent_cell" as Any,
                                                "height": CGFloat(0) as Any,
                                                "name": name,
                                                "desc": desc,
                                                "value": "-" + value_str
                                            ]
                                            self.LIST.append(spent_cell)
                                            balance = balance - value_dbl
                                        }
                                    }
                                }
                            }
                        }
                        
                        self.table_view.reloadData()
                        
                        // Баланс
                        self.balabceValueLabel.text = String(format: "%g", balance)
                        
                        ProgressHUD.dismiss()
                        self.balanceBackView.isHidden = false
                    })
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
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
        case "date_cell":
            (cell as! ProfileBonusHistoryDateCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "earned_cell":
            (cell as! ProfileBonusHistoryEarnedCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "spent_cell":
            (cell as! ProfileBonusHistorySpentCell).refreshField(field: row, index: indexPath.row, vc: self)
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

