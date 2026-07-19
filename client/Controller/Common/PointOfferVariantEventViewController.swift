//
//  PointOfferVariantEventViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class PointOfferVariantTimeCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var timeNameLabel: UILabel!
    @IBOutlet weak var timeButton: MKButton!
    @IBAction func timeButton_Click(_ sender: Any) {
        GloVar.shared.delay(timeButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.vc!.selectDateLabel.text == setLocale(name: "SELECT_DATE") {
                    self.vc!.showErrorAlert(error: setLocale(name: "SELECT_DATE"))
                    return
                }
                
                let now = Date()
                let time = self.field!["time"] as! String
                let dt_str = self.vc!.selectDateLabel.text! + " " + time
                let dt = getDateFromFormatString(
                    date_str: dt_str,
                    format_string: "dd.MM.yyyy HH:mm"
                )
                
                if dt! <= now {
                    self.vc!.current_time = ""
                    self.vc!.showErrorAlert(error: setLocale(name: "TIME_LATE"))
                    self.vc!.refreshTime()
                    return
                }
                
                self.vc!.current_time = self.field!["time"] as! String
                self.vc!.refreshTime()
            })
        }
    }
    
    func refreshField(field: [String: Any], vc: PointOfferVariantEventViewController) {
        
        self.field = field
        self.vc = vc
        
        
        DispatchQueue.main.async(execute: {
            self.timeNameLabel.text = self.field!["time"] as? String
        
            if self.field!["time"] as! String == self.vc!.current_time {

                self.backView.backgroundColor = COLOR_APP_PURPLE
                self.timeNameLabel.textColor = COLOR_APP_WHITE
            } else {
                self.backView.backgroundColor = COLOR_APP_WHITE
                self.timeNameLabel.textColor = COLOR_APP_TEXT_DARK
            }
        })
    }

    var field: [String: Any]?
    weak var vc: PointOfferVariantEventViewController?
}

class PointOfferVariantCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!
    
    @IBOutlet weak var minusButton: MKButton!
    @IBAction func minusButton_Click(_ sender: Any) {
        GloVar.shared.delay(minusButton.rippleDuration) {
            if self.vc!.TIME_LIST.count > 0 {
                for i in 0...self.vc!.TIME_LIST.count - 1 {
                    if self.vc!.current_time == self.vc!.TIME_LIST[i]["time"] as! String {
                        var variant_list = self.vc!.TIME_LIST[i]["variants"] as! Array<[String: Any]>
                        
                        if variant_list.count > 0 {
                            for j in 0...variant_list.count - 1 {
                                if self.field!["id"] as! Int == variant_list[j]["id"] as! Int {
                                    var count = variant_list[j]["count"] as! Int - 1
                                    if count < 0 {
                                        count = 0
                                    }
                                    variant_list[j]["count"] = count
                                    self.countLabel.text = String(count)
                                    self.vc!.TIME_LIST[i]["variants"] = variant_list
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    @IBOutlet weak var plusButton: MKButton!
    @IBAction func plusButton_Click(_ sender: Any) {
        GloVar.shared.delay(plusButton.rippleDuration) {
            if self.vc!.TIME_LIST.count > 0 {
                for i in 0...self.vc!.TIME_LIST.count - 1 {
                    if self.vc!.current_time == self.vc!.TIME_LIST[i]["time"] as! String {
                        var variant_list = self.vc!.TIME_LIST[i]["variants"] as! Array<[String: Any]>
                        
                        if variant_list.count > 0 {
                            for j in 0...variant_list.count - 1 {
                                if self.field!["id"] as! Int == variant_list[j]["id"] as! Int {
                                    let count = variant_list[j]["count"] as! Int + 1
                                    variant_list[j]["count"] = count
                                    self.countLabel.text = String(count)
                                    self.vc!.TIME_LIST[i]["variants"] = variant_list
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PointOfferVariantEventViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.priceLabel.text = String(format: "%g", self.field!["price"] as! Double) + symbol
            self.countLabel.text = String(self.field!["count"] as! Int)
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOfferVariantEventViewController?
}

class PointOfferVariantEventViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointOfferVariantEventVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    private weak var pickupOnlyLabel: UILabel?
    private weak var pickupView: UIView?
    private weak var pickupHeaderLabel: UILabel?
    private weak var pickupValueLabel: UILabel?
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var selectDateLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    
    var current_point: [String: Any]?
    var current_offer_id: Int?
    var current_offer: [String: Any]?
    var TIME_LIST = Array<[String: Any]>()
    var current_time = ""
    
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var toolBarLabel: UIBarButtonItem!

    @IBOutlet weak var collectionView: UICollectionView!
    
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
        
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
            }
        })
        
        self.getOffer()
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

    @IBOutlet weak var selectDateButton: MKButton!
    @IBAction func selectDateButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectDateButton.rippleDuration) {
            var begin_date: Date?
            if self.selectDateLabel.text == setLocale(name: "SELECT_DATE") {
                begin_date = Date()
            } else {
                begin_date = getDateFromFormatString(date_str: self.selectDateLabel.text!, format_string: "dd.MM.yyyy")
            }
            
            let date_str = getFormatStringFromDate(date: begin_date!, format_string: "dd.MM.yyyy")
            let week_day_str = getFormatStringFromDate(date: begin_date!, format_string: "EEEE")
            DispatchQueue.main.async(execute: {
                self.selectDateLabel.text = date_str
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
                action: #selector(self.onCancelButtonClick)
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
                action: #selector(self.onDoneButtonClick)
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
            let date_str = getFormatStringFromDate(date: date, format_string: "dd.MM.yyyy")
            self.selectDateLabel.text = date_str
            let week_day_str = getFormatStringFromDate(date: date, format_string: "EEEE")
            self.toolBarLabel.title = week_day_str
        }
    }
    @objc func onDoneButtonClick() {
        DispatchQueue.main.async(execute: {
            let dt = getDateFromFormatString(date_str: self.selectDateLabel.text!, format_string: "dd.MM.yyyy")
            
            var detail = self.current_offer!["detail"] as! [String: Any]
            let dt_from: Date?
            var dt_from_str = ""
            var from_valid = true
            if detail["date_from"] is NSNull {
                dt_from = nil
            } else {
                dt_from = getDateFromFormatString(date_str: detail["date_from"] as! String, format_string: "yyyy-MM-dd")
                dt_from_str = getFormatStringFromDate(date: dt_from!, format_string: "dd.MM.yyyy")
                from_valid = dt! >= dt_from!
            }
            let dt_to: Date?
            var dt_to_str = ""
            var to_valid = true
            if detail["date_to"] is NSNull {
                detail["date_to"] = nil
            } else {
                dt_to = getDateFromFormatString(date_str: detail["date_to"] as! String, format_string: "yyyy-MM-dd")
                dt_to_str = getFormatStringFromDate(date: dt_to!, format_string: "dd.MM.yyyy")
                to_valid = dt! > dt_to!
            }
            var dt_today = Date()
            let dt_today_str = getFormatStringFromDate(date: dt_today, format_string: "dd.MM.yyyy")
            dt_today = getDateFromFormatString(date_str: dt_today_str, format_string: "dd.MM.yyyy")!
            
            let today_valid = dt! >= dt_today
            
            let week_day = Calendar.current.component(.weekday, from: dt!)
            
            let week_old = detail["week_days"] as! Array<String>
            var week = Array<String>()
            var week_name = Array<String>()
            if week_old.count > 0 {
                for i in 0...week_old.count - 1 {
                    switch week_old[i] {
                    case "1":
                        week.append("2")
                        week_name.append(setLocale(name: "MONDAY"))
                        break
                    case "2":
                        week.append("3")
                        week_name.append(setLocale(name: "TUESDAY"))
                        break
                    case "3":
                        week.append("4")
                        week_name.append(setLocale(name: "WEDNESDAY"))
                        break
                    case "4":
                        week.append("5")
                        week_name.append(setLocale(name: "THURSDAY"))
                        break
                    case "5":
                        week.append("6")
                        week_name.append(setLocale(name: "FRIDAY"))
                        break
                    case "6":
                        week.append("7")
                        week_name.append(setLocale(name: "SATURDAY"))
                        break
                    case "7":
                        week.append("1")
                        week_name.append(setLocale(name: "SUNDAY"))
                        break
                    default:
                        break
                    }
                }
            }
            
            var week_valid = false
            if week.count > 0 {
                for i in 0...week.count - 1 {
                    if week[i] == String(week_day) {
                        week_valid = true
                    }
                }
            }
            
            let date_is_valid = today_valid && from_valid && to_valid && week_valid
            
            if date_is_valid == false {
                var alert_text = setLocale(name: "ALERT_DATE_WRONG")
                alert_text = alert_text.replacingOccurrences(of: "{date_from}", with: dt_from_str)
                alert_text = alert_text.replacingOccurrences(of: "{date_to}", with: dt_to_str)
                if week_name.count > 0 {
                    for i in 0...week_name.count - 1 {
                        alert_text = alert_text + "\n - " + week_name[i]
                    }
                }
                
                self.selectDateLabel.text = setLocale(name: "SELECT_DATE")
                
                self.showErrorAlert(error: alert_text)
            }
            
            self.current_time = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            self.refreshTime()
        })
    }
    
    @objc func onCancelButtonClick() {
        DispatchQueue.main.async(execute: {
            self.selectDateLabel.text = setLocale(name: "SELECT_DATE")
            self.current_time = ""
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            self.refreshTime()
        })
    }
    
    @IBOutlet weak var intoBasketButton: MKButton!
    @IBAction func intoBasketButton_Click(_ sender: Any) {
        GloVar.shared.delay(intoBasketButton.rippleDuration) {
            var alert_text = ""
            if self.selectDateLabel.text == setLocale(name: "SELECT_DATE") {
                alert_text = alert_text + "\n - " +  setLocale(name: "SELECT_DATE")
            }
            
            if self.current_time == "" {
                alert_text = alert_text + "\n - " +  setLocale(name: "SELECT_TIME")
            }
            
            var count: Int = 0
            if self.TIME_LIST.count > 0 {
                for i in 0...self.TIME_LIST.count - 1 {
                    if self.current_time == self.TIME_LIST[i]["time"] as! String {
                        let variant_list = self.TIME_LIST[i]["variants"] as! Array<[String: Any]>
                        
                        if variant_list.count > 0 {
                            for j in 0...variant_list.count - 1 {
                                let cnt = variant_list[j]["count"] as! Int
                                count = count + cnt
                            }
                        }
                    }
                }
            }
            
            if count == 0 {
                alert_text = alert_text + "\n - " + setLocale(name: "NOT_SELECT_TICKET")
            }
            
            if alert_text != "" {
                alert_text = setLocale(name: "ALERT_ORDER_NOT_ADD_TO_BASKET") + ": " + alert_text
                self.showErrorAlert(error: alert_text)
                return
            }
            
            if self.TIME_LIST.count > 0 {
                for i in 0...self.TIME_LIST.count - 1 {
                    self.TIME_LIST[i].removeValue(forKey: "cell")
                    self.TIME_LIST[i].removeValue(forKey: "height")
                }
            }
            let order = Order()
            order.addItemToBasketEventVariant(
                activity: self,
                point: self.current_point!,
                offer: self.current_offer!,
                select_time: self.current_time,
                select_date: self.selectDateLabel.text!,
                time_list: self.TIME_LIST)
            
            self.performSegueToReturnBack()
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.headerLabel.text = setLocale(name: "BOOK_NOW")
        self.dateLabel.text = setLocale(name: "DATE_LABEL")
        self.selectDateLabel.text = setLocale(name: "SELECT_DATE")
        self.timeLabel.text = setLocale(name: "TIME_LABEL")
        
        self.intoBasketButton.setTitle(setLocale(name: "INTO_BASKET"), for: .normal)
    }
    
    func getOffer() {
        let offer = Offer()
        offer.getOfferItemFromServer(
            activity: self,
            offer_id: String(self.current_offer_id!),
            params: "",
            success: { offer_data in
                self.current_offer = offer_data
                let detail = self.current_offer!["detail"] as! [String: Any]
                self.TIME_LIST = detail["times"] as! Array<[String: Any]>
                self.refreshTime()
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshTime() {
        DispatchQueue.main.async(execute: {
            self.collectionView.reloadData()
            self.LIST = Array<[String: Any]>()
            self.refreshVariants()
            
            // Карточка самовывоза в header (как на PointOneLevelVC)
            let section = self.current_point?["section"] as? [String: Any]
            let sectionKey = section?["key"] as? String ?? ""
            let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            
            let hasDelivery = self.current_point?["has_delivery"] as? Bool ?? true
            let hasPickup   = (self.current_point?["has_pickup"]  as? Bool ?? false) && isRestaurantOrShop
            
            if !isRestaurantOrShop {
                self.pickupOnlyLabel?.isHidden = true
                
                self.pickupView?.isHidden = false
                self.pickupHeaderLabel?.text = setLocale(name: "ADDRESS") + ":"
                
                let region = self.current_point?["region"] as? String ?? ""
                let street = self.current_point?["street"] as? String ?? ""
                let house  = self.current_point?["house"]  as? String ?? ""
                let address = self.current_point?["address"] as? String ?? ""
                self.pickupValueLabel?.text = (region.isEmpty && street.isEmpty) ? address : [region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                
                if let pv = self.pickupView {
                    self.table_view.tableHeaderView = pv
                }
            } else if !hasDelivery && hasPickup {
                self.pickupOnlyLabel?.isHidden = false
                self.pickupOnlyLabel?.text = setLocale(name: "ONLY_PICKUP")
                
                self.pickupView?.isHidden = false
                self.pickupHeaderLabel?.text = setLocale(name: "GET_HERE")
                
                let region = self.current_point?["region"] as? String ?? ""
                let street = self.current_point?["street"] as? String ?? ""
                let house  = self.current_point?["house"]  as? String ?? ""
                let address = self.current_point?["address"] as? String ?? ""
                self.pickupValueLabel?.text = (region.isEmpty && street.isEmpty) ? address : [region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                
                if let pv = self.pickupView {
                    self.table_view.tableHeaderView = pv
                }
            } else {
                self.pickupOnlyLabel?.isHidden = true
                self.pickupView?.isHidden = true
                self.table_view.tableHeaderView = nil
            }
        })
    }
    
    func refreshVariants() {
        if self.current_time != "" {
            if self.TIME_LIST.count > 0 {
                for i in 0...self.TIME_LIST.count - 1 {
                    if self.current_time == self.TIME_LIST[i]["time"] as! String {
                        var variant_list = self.TIME_LIST[i]["variants"] as! Array<[String: Any]>
                        
                        if variant_list.count > 0 {
                            for j in 0...variant_list.count - 1 {
                                if variant_list[j].keys.contains("count") == false {
                                    variant_list[j]["count"] = 0
                                }
                                
                                var variant_item = variant_list[j]
                                variant_item["cell"] = "variant_item_cell"
                                variant_item["height"] = CGFloat(0)
                                self.LIST.append(variant_item)
                            }
                        }
                                                
                        self.TIME_LIST[i]["variants"] = variant_list
                    }
                }
            }
        }
        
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
        case "variant_item_cell":
            (cell as! PointOfferVariantCell).refreshField(field: row, index: indexPath.row, vc: self)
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
    // ВРЕМЯ (НАЧАЛО)
    // ******************************************
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.TIME_LIST.count
    }
    
    /*
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 320, height: 140)
    }
    */
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "time_item_cell", for: indexPath) as! PointOfferVariantTimeCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                field: self.TIME_LIST[indexPath.row],
                vc: self
            )
        })

        return cell
    }
    // ******************************************
    // ВРЕМЯ (КОНЕЦ)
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
