//
//  EstateProfileNotificationListViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateProfileNotificationListNothingCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateProfileNotificationListViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setEstateLocale(name: "NOTHING_FOUND")
            self.descLabel.text = setEstateLocale(name: "NOTHING_HERE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateProfileNotificationListViewController?
}

class EstateProfileNotificationListCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var selectButton: MKButton!
    @IBAction func selectButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Карточка объекта недвижимости
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateProfileNotificationItemVC") as! EstateProfileNotificationItemViewController
                vc.notification_id = self.field!["id"] as! Int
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

    func refreshField(field: [String: Any], index: Int, vc: EstateProfileNotificationListViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = self.field!["title"] as? String
            self.descLabel.text = self.field!["body"] as? String
            self.dateLabel.text = self.field!["created"] as? String
        })
        
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateProfileNotificationListViewController?
}

class EstateProfileNotificationListNewCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var selectButton: MKButton!
    @IBAction func selectButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Карточка объекта недвижимости
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateProfileNotificationItemVC") as! EstateProfileNotificationItemViewController
                vc.notification_id = self.field!["id"] as! Int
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

    func refreshField(field: [String: Any], index: Int, vc: EstateProfileNotificationListViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = self.field!["title"] as? String
            self.descLabel.text = self.field!["body"] as? String
            self.dateLabel.text = self.field!["created"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateProfileNotificationListViewController?
}

class EstateProfileNotificationListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateProfileNotificationListVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = NOTIFICATION_LIST_CNT
    
    var can_refresh = true

    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var totalNewHeaderLabel: UILabel!
    @IBOutlet weak var totalNewLabel: UILabel!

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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshNotificationList(clear: true)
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "NOTIFICATIONS")
            self.totalNewHeaderLabel.text = setEstateLocale(name: "UNREAD")
        })
    }
    
    func refreshNotificationList(clear: Bool) {
        if self.can_refresh == false {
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
        
        var params = [String: Any]()
        params["page_size"] = self.page_size
        params["page"] = self.page_current

        let profile = ProfileEstate()
        profile.getProfileNotificationListFromServer(
            activity: self,
            params: params,
            success: { notification_data in
                
                let list = notification_data["items"] as! Array<[String: Any]>
                
                self.total_count = notification_data["total_count"] as! Int
                self.page_count = notification_data["page_count"] as! Int
                self.page_current = notification_data["page_current"] as! Int
                self.page_size = notification_data["page_size"] as! Int

                // Не прочитанные
                DispatchQueue.main.async(execute: {
                    self.totalNewLabel.text = String(notification_data["total_new"] as! Int)
                })
                
                if self.total_count == 0 {
                    let nothing_row = [
                        "cell": "nothing_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(nothing_row)
                    
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                    })
                    
                    return
                }
                
                if list.count > 0 {
                    for i in 0...list.count - 1 {
                        var item = list[i]
                        if item["viewed"] as! Bool {
                            item["cell"] = "notification_cell"
                        } else {
                            item["cell"] = "notification_new_cell"
                        }
                        item["height"] = CGFloat(0)
                        self.LIST.append(item)
                    }
                }
                
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                    self.refresh_control.endRefreshing()
                })
            },
            error: { error in
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.table_view.reloadData()
                    self.can_refresh = true
                    self.refresh_control.endRefreshing()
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
        
        switch row["cell"] as! String {
        case "nothing_cell":
            (cell as! EstateProfileNotificationListNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "notification_cell":
            (cell as! EstateProfileNotificationListCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "notification_new_cell":
            (cell as! EstateProfileNotificationListNewCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }

        let currentOffset = self.table_view.contentOffset.y
        let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
            if self.page_current < self.page_count {
                self.page_current = self.page_current + 1
                self.refreshNotificationList(clear: false)
            }
        }
    }
    
    @objc private func refreshTable(_ sender: Any) {
        self.refreshNotificationList(clear: true)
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
