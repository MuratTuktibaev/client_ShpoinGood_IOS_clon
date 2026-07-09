//
//  EstateToRentMyBookingCompleteViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 03.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateToRentMyBookingCompleteNothingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingCompleteViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Текст
            self.txtLabel.text = setEstateLocale(name: "NOTHING_HERE")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateToRentMyBookingCompleteViewController?
}

class EstateToRentMyBookingCompleteCell: UITableViewCell {
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var propertiesLabel: UILabel!
    @IBOutlet weak var statusBackView: RoundedUIView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var bookingDateLabel: UILabel!
    @IBOutlet weak var paidLabel: UILabel!
    @IBOutlet weak var costLabel: UILabel!
    @IBOutlet weak var payDateLabel: UILabel!
    
    @IBOutlet weak var openItemButton: MKButton!
    @IBAction func openItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(openItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentMyBookingItemVC") as? EstateToRentMyBookingItemViewController
                vc!.item_id = self.field!["id"] as? Int
                self.vc!.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingCompleteViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let estate = self.field!["estate"] as! [String: Any]

            // Свойства
            let dot = " \u{25CF} "
            var properties = ""
            let properties_object = estate["properties"] as! [String: Any]
            let properties_array = properties_object["short"] as! Array<String>
            if properties_array.count > 0 {
                for j in 0...properties_array.count - 1 {
                    if j == 0 {
                        properties = properties_array[j]
                    } else {
                        properties = properties + dot +  properties_array[j]
                    }
                }
            }
            self.propertiesLabel.text = properties
            
            // Статус
            let status = self.field!["status"] as! [String: Any]
            self.statusLabel.text = status["name"] as? String
            let color = status["color"] as! String
            switch color {
            case "blue":
                self.statusBackView.backgroundColor = COLOR_APP_BLUE
                break
            case "green":
                self.statusBackView.backgroundColor = COLOR_APP_GREEN
                break
            case "red":
                self.statusBackView.backgroundColor = COLOR_APP_RED
                break
            case "orange":
                self.statusBackView.backgroundColor = COLOR_APP_ORANGE
                break
            default:
                break
            }
            
            // Цена
            self.priceLabel.text = estate["price_label"] as? String
            
            // ID
            self.idLabel.text = setEstateLocale(name: "BOOKING") + " #" + String(self.field!["id"] as! Int)
            
            // Дата
            self.bookingDateLabel.text = self.field!["dates"] as? String
            
            // Оплачено/Не оплачено
            let payment = self.field!["payment"] as! [String: Any]
            self.paidLabel.text = payment["name"] as? String
            if payment["color"] as! String == "red" {
                self.paidLabel.textColor = COLOR_APP_RED
            } else {
                self.paidLabel.textColor = COLOR_APP_GREEN
            }
            
            // Сумма
            self.costLabel.text = self.field!["cost_label"] as? String
            
            // Оплатить до
            if payment["expired_at"] is NSNull {
                self.payDateLabel.isHidden = true
            } else {
                self.payDateLabel.text = payment["expired_at"] as? String
                self.payDateLabel.isHidden = false
            }
            
            // Задний фон
            if payment["paid"] as! Bool {
                self.backView.backgroundColor = COLOR_APP_WHITE
            } else {
                self.backView.backgroundColor = COLOR_APP_RED_BACK
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateToRentMyBookingCompleteViewController?
}

class EstateToRentMyBookingCompleteViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentMyBookingCompleteVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = RENT_OUT_LIST_CNT
    
    var can_refresh = true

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
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
    }
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }

        self.refresh_control.beginRefreshing()
        self.refreshList(clear: true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshList(clear: true)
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func refreshList(clear: Bool) {
        let profile = ProfileEstate()
        if profile.getCabinetToken() == "" {
            return
        }
        
        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.page_current = 1
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
        let estate = Estate()
        
        var params = [String: Any]()
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        params["status"] = "completed"
        estate.getToRentMyBookingFromServer(
            activity: self,
            params: params,
            success: {order_data in
                let order_list = order_data["items"] as! Array<[String: Any]>
                
                self.total_count = order_data["total_count"] as! Int
                self.page_count = order_data["page_count"] as! Int
                self.page_current = order_data["page_current"] as! Int
                self.page_size = order_data["page_size"] as! Int

                if order_list.count > 0 {
                    for i in 0...order_list.count - 1 {
                        var item = order_list[i]
                        
                        item["cell"] = "item_cell"
                        item["height"] = CGFloat(0)
                        self.LIST.append(item)
                    }
                } else {
                    var item = [String: Any]()
                    item["cell"] = "nothing_cell"
                    item["height"] = CGFloat(300)
                    self.LIST.append(item)
                }
                
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            },
            error: {error in
                //self.showErrorAlert(error: error)
                DispatchQueue.main.async(execute: {
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }

    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()

    let refresh_control = UIRefreshControl()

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
        
        if row["cell"] as! String == "nothing_cell" {
            (cell as! EstateToRentMyBookingCompleteNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
        } else {
            (cell as! EstateToRentMyBookingCompleteCell).refreshField(field: row, index: indexPath.row, vc: self)
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentOffset = self.table_view.contentOffset.y
        let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
            if self.page_current < self.page_count {
                self.page_current = self.page_current + 1
                self.refreshList(clear: false)
            }
        }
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

