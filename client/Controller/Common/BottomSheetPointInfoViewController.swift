//
//  BottomSheetPointInfoViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 30.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetPointInfoNameCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetPointInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetPointInfoViewController?
}

class BottomSheetPointInfoRatingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetPointInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetPointInfoViewController?
}

class BottomSheetPointInfoAddressCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetPointInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        self.txtLabel.numberOfLines = 0
        self.txtLabel.text = self.field!["text"] as? String
        self.descLabel.numberOfLines = 0
        self.descLabel.text = self.field!["desc"] as? String
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetPointInfoViewController?
}

class BottomSheetPointInfoMiddleTextCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetPointInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetPointInfoViewController?
}

class BottomSheetPointInfoViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetPointInfoVC"
    
    var IS_SHOWN = false
    
    var parentVC: UIViewController?
    var current_point: [String: Any]?

    @IBOutlet weak var backView: UIView!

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
            
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        })
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                if self.parentVC is PointOneLevelViewController {
                    (self.parentVC as! PointOneLevelViewController).backFunction()
                } else if self.parentVC is PointOneLevelCouponViewController {
                    (self.parentVC as! PointOneLevelCouponViewController).backFunction()
                } else if self.parentVC is PointTwoLevelViewController {
                    (self.parentVC as! PointTwoLevelViewController).backFunction()
                }
                self.parentVC = nil
            })
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.showPointInfo()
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func showPointInfo() {
        self.LIST = Array<[String: Any]>()
        
        // Наименование
        let name_item = [
            "cell": "name_cell",
            "height": CGFloat(0),
            "text": self.current_point!["name"] as! String
        ] as [String : Any]
        self.LIST.append(name_item)
        
        // Оценка
        let rating = buildRatingText(str_rating: self.current_point!["rating"] as! String)
        let rating_cell = [
            "cell": "rating_cell",
            "height": CGFloat(0),
            "text": rating
        ] as [String : Any]
        self.LIST.append(rating_cell)

        // Адрес
        var address = ""
        let region = ((self.current_point!["region"] as! String) == "") ? "" : (self.current_point!["region"] as! String) + ", "
        let city = (self.current_point!["city"] as? [String: Any])?["name"] as? String ?? ""
        let street = city + ", " + region + (self.current_point!["street"] as! String)

        if self.current_point!["house"] is NSNull {
            address = street
        } else {
            let house  = self.current_point!["house"] as! String
            if self.current_point!["house"] is String {
                address = street + ", " + house
            }
        }
        var work_till = setLocale(name: "WORK_TILL")
        work_till = work_till.replacingOccurrences(of: "{time}", with: self.current_point!["working_to"] as! String)
        let address_cell = [
            "cell": "address_cell",
            "height": CGFloat(0),
            "text": address,
            "desc": work_till
        ] as [String : Any]
        self.LIST.append(address_cell)
        
        // Минимальная сумма заказа
        if self.current_point!["min_cost"] as! Double > 0.0 {
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let min_cost = String(format: "%g", self.current_point!["min_cost"] as! Double)
            let min_cost_text = setLocale(name: "MINIMAL_ORDER_AMOUNT") + ": " + min_cost + symbol
            let min_cost_cell = [
                "cell": "desc_cell",
                "height": CGFloat(0),
                "text": min_cost_text
            ] as [String : Any]
            self.LIST.append(min_cost_cell)
        }
        
        // Список тегов
        var tags = ""
        let tag_arr = self.current_point!["tags"] as! Array<[String: Any]>
        if tag_arr.count > 0 {
            for i in 0...tag_arr.count - 1 {
                let tag_name = tag_arr[i]["name"] as! String
                if i == 0 {
                    tags = tag_arr[i]["name"] as! String
                } else {
                    tags = tags + ", " + tag_name
                }
            }
        }
        let tag_cell = [
            "cell": "desc_cell",
            "height": CGFloat(0),
            "text": tags
        ] as [String : Any]
        self.LIST.append(tag_cell)
        
        // Описание
        let desc_cell = [
            "cell": "desc_cell",
            "height": CGFloat(0),
            "text": self.current_point!["description"] as! String
        ] as [String : Any]
        self.LIST.append(desc_cell)
        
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
        return 10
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
        case "name_cell":
            (cell as! BottomSheetPointInfoNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "rating_cell":
            (cell as! BottomSheetPointInfoRatingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "address_cell":
            (cell as! BottomSheetPointInfoAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "desc_cell":
            (cell as! BottomSheetPointInfoMiddleTextCell).refreshField(field: row, index: indexPath.row, vc: self)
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
