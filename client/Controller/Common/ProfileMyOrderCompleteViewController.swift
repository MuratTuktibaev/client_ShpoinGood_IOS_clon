//
//  ProfileMyOrderCompleteViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 24.11.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileMyOrderCompleteNothingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderCompleteViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        // Текст
        self.txtLabel.text = setLocale(name: "NOTHING_HERE")
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderCompleteViewController?
}

class ProfileMyOrderCompleteCell: UITableViewCell {
    @IBOutlet weak var pointNameLabel: UILabel!
    @IBOutlet weak var orderNumberLabel: UILabel!
    @IBOutlet weak var paymentStatusLabel: UILabel!
    @IBOutlet weak var orderStatusLabel: UILabel!
    @IBOutlet weak var orderStatusBack: RoundedUIView!
    @IBOutlet weak var dateTimeLabel: UILabel!
    @IBOutlet weak var orderCostLabel: UILabel!
    
    @IBOutlet weak var openMyOrderButton: MKButton!
    @IBAction func openMyOrderButton_Click(_ sender: Any) {
        GloVar.shared.delay(openMyOrderButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileMyOrderItemVC") as! ProfileMyOrderItemViewController
                vc.order_id = self.field!["id"] as! Int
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

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderCompleteViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Наименование заведения
            let pointData = self.field!["point"] as! [String: Any]
            self.pointNameLabel.text = pointData["name"] as? String
            
            // Номер заказа
            let methodCode = self.field!["method"] as? String ?? "delivery"
            let methodText = methodCode == "pickup" ? setLocale(name: "PICKUP") : setLocale(name: "DELIVERY")
            
            let point = self.field!["point"] as! [String: Any]
            let section = (self.field?["section"] as? [String: Any]) ?? (point["section"] as? [String: Any])
            let sectionKey = section?["key"] as? String ?? ""
            let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            
            if isRestaurantOrShop {
                self.orderNumberLabel.text = setLocale(name: "ORDER") + " #" + String(self.field!["number"] as! Int) + ". " + methodText
            } else {
                self.orderNumberLabel.text = setLocale(name: "ORDER") + " #" + String(self.field!["number"] as! Int)
            }
            
            // Статус оплаты заказа
            DispatchQueue.main.async(execute: {
                if self.field!["payment_paid"] as! Bool {
                    self.paymentStatusLabel.textColor = COLOR_APP_GREEN
                    self.paymentStatusLabel.text = setLocale(name: "PAID")
                } else {
                    self.paymentStatusLabel.textColor = COLOR_APP_RED
                    self.paymentStatusLabel.text = setLocale(name: "NOT_PAID")
                }
                if self.field!["payment_online"] as! Bool {
                    self.paymentStatusLabel.isHidden = false
                } else {
                    self.paymentStatusLabel.isHidden = true
                }
                
                // Статус заказа
                switch self.field!["status_color"] as! String {
                case "blue":
                    self.orderStatusBack.backgroundColor = COLOR_APP_BLUE
                    break
                case "green":
                    self.orderStatusBack.backgroundColor = COLOR_APP_GREEN
                    break
                case "red":
                    self.orderStatusBack.backgroundColor = COLOR_APP_RED
                    break
                default:
                    break
                }
            })
            
            self.orderStatusLabel.text = self.field!["status_name"] as? String
            
            // Дата и время заказа
            self.dateTimeLabel.text = self.field!["date"] as? String
            
            // Сумма заказа
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.orderCostLabel.text = String(format: "%g", self.field!["cost"] as! Double) + symbol
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderCompleteViewController?
}

class ProfileMyOrderCompleteViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileMyOrderVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = ORDER_LIST_CNT
    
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
        
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            // Обновление списка
            if #available(iOS 10.0, *) {
                self.table_view.refreshControl = self.refresh_control
            } else {
                self.table_view.addSubview(self.refresh_control)
            }
            self.refresh_control.tintColor = COLOR_APP_PURPLE
            self.refresh_control.addTarget(self, action: #selector(self.refreshTable), for: .valueChanged)
        })
    }
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }

        self.refresh_control.beginRefreshing()
        self.refreshMyOrderList(clear: true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshMyOrderList(clear: true)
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func refreshMyOrderList(clear: Bool) {
        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.page_current = 1
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
        let profile = Profile()
        
        var params = [String: Any]()
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        profile.getProfileFinishedOrderListFromServer(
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
                        
                        item["cell"] = "my_order_list_cell"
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
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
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
            (cell as! ProfileMyOrderCompleteNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
        } else {
            (cell as! ProfileMyOrderCompleteCell).refreshField(field: row, index: indexPath.row, vc: self)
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
                self.refreshMyOrderList(clear: false)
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

