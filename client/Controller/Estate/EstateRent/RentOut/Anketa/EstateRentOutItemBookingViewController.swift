//
//  EstateRentOutItemBookingViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 04.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemBookingNothingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemBookingViewController) {
        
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
    weak var vc: EstateRentOutItemBookingViewController?
}

class EstateRentOutItemBookingItemCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var statusBackView: RoundedUIView!
    @IBOutlet weak var statusValueLabel: UILabel!
    
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var createdLabel: UILabel!
    
    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var propertiesLabel: UILabel!

    @IBOutlet weak var headerNameLabel: UILabel!
    @IBOutlet weak var valueNameLabel: UILabel!
    @IBOutlet weak var headerPhoneLabel: UILabel!
    @IBOutlet weak var valuePhoneLabel: UILabel!
    @IBOutlet weak var headerDatesLabel: UILabel!
    @IBOutlet weak var valueDatesLabel: UILabel!
    @IBOutlet weak var headerGuestCountLabel: UILabel!
    @IBOutlet weak var valueGuestCountLabel: UILabel!
    @IBOutlet weak var headerArrivalTimeLabel: UILabel!
    @IBOutlet weak var valueArrivalTimeLabel: UILabel!
    
    @IBOutlet weak var paidLabel: UILabel!
    @IBOutlet weak var costLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemBookingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Статус
            self.statusLabel.text = setEstateLocale(name: "STATUS")
            let status = self.field!["status"] as! [String: Any]
            self.statusValueLabel.text = status["name"] as? String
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
            
            // ID
            self.idLabel.text = setEstateLocale(name: "BOOKING") + " #" + String(self.field!["id"] as! Int)
            
            // Дата создания
            self.createdLabel.text = self.field!["created"] as? String
            
            // Устанавливаем картинку
            let estate = self.field!["estate"] as! [String: Any]
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
            let images = estate["images"] as! Array<String>
            if images.count > 0 {
                self.prepareForReuse()
                self.photoImageView.downloadToTableView(
                    at: self,
                    urlStr: images[0],
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_point.png",
                    image_frame: self.photoImageBackView.frame
                )
            } else {
                self.photoImageView.image = UIImage(named: "no_photo_point")
            }
            
            // Цена
            self.priceLabel.text = estate["price_label"] as? String
            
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
            
            // Имя
            self.headerNameLabel.text = setEstateLocale(name: "NAME")
            self.valueNameLabel.text = self.field!["name"] is NSNull ? setEstateLocale(name: "EMPTY_NAME") : self.field!["name"] as? String
            
            // Номер телефона
            self.headerPhoneLabel.text = setEstateLocale(name: "PHONE_NUMBER")
            self.valuePhoneLabel.text = self.field!["phone"] is NSNull ? setEstateLocale(name: "EMPTY_PHONE_NUMBER") : self.field!["phone"] as? String
            
            // Длительность аренды
            self.headerDatesLabel.text = setEstateLocale(name: "RENTAL_DURATION")
            self.valueDatesLabel.text = self.field!["rent_duration"] as? String
            
            // Количество гостей
            self.headerGuestCountLabel.text = setEstateLocale(name: "NUMBER_OF_GUESTS")
            self.valueGuestCountLabel.text = String(self.field!["guest_count"] as! Int)
            
            // Время приезда
            self.headerArrivalTimeLabel.text = setEstateLocale(name: "ARRIVAL_TIME")
            self.valueArrivalTimeLabel.text = self.field!["arrival_time"] as? String
            
            // Оплачено/Не оплачено
            let paid = self.field!["paid"] as! Bool
            if paid {
                self.paidLabel.text = setEstateLocale(name: "PAID")
                self.paidLabel.textColor = COLOR_APP_GREEN
                self.costLabel.isHidden = false
            } else {
                self.paidLabel.textColor = COLOR_APP_RED
                self.paidLabel.text = setEstateLocale(name: "NOT_PAID")
                self.costLabel.isHidden = true
            }
            
            // Сумма
            self.costLabel.text = self.field!["cost_label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemBookingViewController?
}

class EstateRentOutItemBookingApplyBookingButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!

    @IBOutlet weak var applyBookingButton: MKButton!
    @IBAction func applyBookingButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyBookingButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let alert_text = setEstateLocale(name: "ALERT_APPLY_BOOKING")
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let yesAction = UIAlertAction(
                    title: setEstateLocale(name: "YES"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        let id = self.field!["id"] as! Int
                        ProgressHUD.show()
                        let estate = Estate()
                        estate.sendRentOutItemToApplyBookingOnServer(
                            activity: self.vc!,
                            id: String(self.vc!.item_id!),
                            booking_id: String(id),
                            params: "",
                            success: { item_booking in
                                self.vc!.refreshList(clear: true)
                                ProgressHUD.dismiss()
                            },
                            error: { error in
                                ProgressHUD.dismiss()
                                self.vc!.showErrorAlert(error: error)
                            }
                        )
                    }
                )
                let noAction = UIAlertAction(
                    title: setEstateLocale(name: "NO"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(yesAction)
                alert.addAction(noAction)
                self.vc!.present(alert, animated: true, completion: nil)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemBookingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Кнопка "Подтвердить бронирование"
            self.buttonLabel.text = setEstateLocale(name: "APPLY_BOOKING")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemBookingViewController?
}

class EstateRentOutItemBookingCancelBookingButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!

    @IBOutlet weak var cancelBookingButton: MKButton!
    @IBAction func cancelBookingButton_Click(_ sender: Any) {
        GloVar.shared.delay(cancelBookingButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let alert_text = setEstateLocale(name: "ALERT_CANCEL_BOOKING")
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let yesAction = UIAlertAction(
                    title: setEstateLocale(name: "YES"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        let id = self.field!["id"] as! Int
                        ProgressHUD.show()
                        let estate = Estate()
                        estate.sendRentOutItemToCancelBookingOnServer(
                            activity: self.vc!,
                            id: String(self.vc!.item_id!),
                            booking_id: String(id),
                            params: "",
                            success: { item_booking in
                                self.vc!.refreshList(clear: true)
                                ProgressHUD.dismiss()
                            },
                            error: { error in
                                ProgressHUD.dismiss()
                                self.vc!.showErrorAlert(error: error)
                            }
                        )
                    }
                )
                let noAction = UIAlertAction(
                    title: setEstateLocale(name: "NO"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(yesAction)
                alert.addAction(noAction)
                self.vc!.present(alert, animated: true, completion: nil)
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemBookingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Кнопка "Отмена"
            self.buttonLabel.text = setEstateLocale(name: "TO_CANCEL")
            
            self.cancelBookingButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.cancelBookingButton.layer.borderWidth = 0.5
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemBookingViewController?
}

class EstateRentOutItemBookingCancelRentButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!

    @IBOutlet weak var cancelRentButton: MKButton!
    @IBAction func cancelRentButton_Click(_ sender: Any) {
        GloVar.shared.delay(cancelRentButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.field!["telegram_link"] is NSNull {
                    self.vc!.showErrorAlert(error: setEstateLocale(name: "ACTION_FAILED"))
                    return
                }
                
                let link = self.field!["problem_telegram"] as! String
                guard let url = URL(string: link) else {
                    return
                }
                UIApplication.shared.open(url)
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemBookingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Кнопка "Отмена аренды"
            self.buttonLabel.text = setEstateLocale(name: "TO_CANCEL_RENT")
            
            self.cancelRentButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.cancelRentButton.layer.borderWidth = 0.5
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemBookingViewController?
}

class EstateRentOutItemBookingViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemBookingVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = RENT_OUT_LIST_CNT
    
    var can_refresh = true
    
    weak var parentVC: EstateRentOutItemViewController?
    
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
        
        self.refresh_control.beginRefreshing()
        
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
        params["status"] = "active"
        estate.getRentOutItemBookingListFromServer(
            activity: self,
            id: String(self.item_id!),
            params: params,
            success: { order_data in
                let list = order_data["items"] as! Array<[String: Any]>
                
                self.total_count = order_data["total_count"] as! Int
                self.page_count = order_data["page_count"] as! Int
                self.page_current = order_data["page_current"] as! Int
                self.page_size = order_data["page_size"] as! Int

                if list.count > 0 {
                    for i in 0...list.count - 1 {
                        var item = list[i]
                        
                        item["cell"] = "booking_cell"
                        item["height"] = CGFloat(0)
                        self.LIST.append(item)
                        
                        // Кнопка "Подтвердить заселение"
                        if item["can_confirm"] as! Bool {
                            item["cell"] = "booking_confirm_cell"
                            item["height"] = CGFloat(0)
                            self.LIST.append(item)
                        }
                        
                        // Кнопка "Отмена"
                        if item["can_cancel"] as! Bool {
                            item["cell"] = "booking_cancel_cell"
                            item["height"] = CGFloat(0)
                            self.LIST.append(item)
                        }
                        
                        // Кнопка "Отмена аренды"
                        if item["telegram_link"] is NSNull {
                            item["cell"] = "rent_cancel_cell"
                            item["height"] = CGFloat(0)
                            self.LIST.append(item)
                        }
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
            error: { error in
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
        
        switch row["cell"] as! String {
        case "nothing_cell":
            (cell as! EstateRentOutItemBookingNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "booking_cell":
            (cell as! EstateRentOutItemBookingItemCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "booking_confirm_cell":
            (cell as! EstateRentOutItemBookingApplyBookingButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "booking_cancel_cell":
            (cell as! EstateRentOutItemBookingCancelBookingButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "rent_cancel_cell":
            (cell as! EstateRentOutItemBookingCancelRentButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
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


