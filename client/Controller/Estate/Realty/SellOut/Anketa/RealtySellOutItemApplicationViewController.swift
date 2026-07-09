//
//  RealtySellOutItemApplicationViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 04.04.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtySellOutItemApplicationNothingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemApplicationViewController) {
        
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
    weak var vc: RealtySellOutItemApplicationViewController?
}

class RealtySellOutItemApplicationItemCell: UITableViewCell {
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
    @IBOutlet weak var headerTimeZoneLabel: UILabel!
    @IBOutlet weak var valueTimeZoneLabel: UILabel!
    @IBOutlet weak var headerTimeToCallLabel: UILabel!
    @IBOutlet weak var valueTimeToCallLabel: UILabel!
    @IBOutlet weak var headerLangLabel: UILabel!
    @IBOutlet weak var valueLangLabel: UILabel!
    
    @IBOutlet weak var paidStatusLabel: UILabel!
    @IBOutlet weak var paidStatusOptionLabel: UILabel!
    
    @IBOutlet weak var cancelStatusLabel: UILabel!
    @IBOutlet weak var cancelStatusOptionLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemApplicationViewController) {
        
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
            self.idLabel.text = setEstateLocale(name: "APPLICATION") + " #" + String(self.field!["id"] as! Int)
            
            // Дата создания
            self.createdLabel.text = self.field!["created"] as? String
            
            // Устанавливаем картинку
            let estate = self.field!["realty"] as? [String: Any]
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
            let images = estate?["images"] as? Array<String>
            if images?.count ?? 0 > 0 {
                self.prepareForReuse()
                self.photoImageView.downloadToTableView(
                    at: self,
                    urlStr: images![0],
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_point.png",
                    image_frame: self.photoImageBackView.frame
                )
            } else {
                self.photoImageView.image = UIImage(named: "no_photo_point")
            }
            
            // Цена
            self.priceLabel.text = estate?["price_label"] as? String
            
            // Свойства
            let dot = " \u{25CF} "
            var properties = ""
            let properties_object = estate?["properties"] as? [String: Any]
            let properties_array = properties_object?["short"] as? Array<String>
            if properties_array?.count ?? 0 > 0 {
                for j in 0...properties_array!.count - 1 {
                    if j == 0 {
                        properties = properties_array![j]
                    } else {
                        properties = properties + dot + properties_array![j]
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
            
            // Часовой пояс
            self.headerTimeZoneLabel.text = setEstateLocale(name: "TIMEZONE")
            self.valueTimeZoneLabel.text = self.field!["time_zone"] as? String
            
            // Время для звонка
            self.headerTimeToCallLabel.text = setEstateLocale(name: "TIME_TO_CALL")
            self.valueTimeToCallLabel.text = String(self.field!["time_call"] as? Int ?? 0)
            
            // Язык коммуникации
            self.headerLangLabel.text = setEstateLocale(name: "LANGUAGE_OF_COMMUNICATION")
            self.valueLangLabel.text = self.field!["lang_communication"] as? String
            
            //Статус оплаты
            if let payment = self.field?["payment"] as? [String: Any] {
                self.paidStatusLabel.text = setEstateLocale(name: "PAYMENTS")
                
                let attributedString = NSMutableAttributedString(string: "")
                let color = payment["color"] as! String
                var colorName: UIColor = COLOR_APP_BLUE
                switch color {
                case "blue":
                    colorName = COLOR_APP_BLUE
                case "green":
                    colorName = COLOR_APP_GREEN
                case "red":
                    colorName = COLOR_APP_RED
                case "orange":
                    colorName = COLOR_APP_ORANGE
                default:
                    break
                }
                
                let statusAttribute: [NSAttributedString.Key: Any] = [
                    .font: UIFont(name: "Rubik-Regular", size: 14)!,
                    .foregroundColor: COLOR_APP_TEXT_DARK
                ]
                attributedString.append(NSAttributedString(string: setEstateLocale(name: "PAYMENT_STATUS"), attributes: statusAttribute))
                attributedString.append(NSAttributedString(string: "  " + (payment["status"] as! String), attributes: [.font: UIFont(name: "Rubik-Regular", size: 14)!, .foregroundColor: colorName]))
                
                self.paidStatusOptionLabel.attributedText = attributedString
            }
            
            //Отмена
            if let cancel_reason = self.field?["cancel_reason"] as? String {
                self.cancelStatusLabel.isHidden = false
                self.cancelStatusOptionLabel.isHidden = false
                self.cancelStatusLabel.text = setEstateLocale(name: "REASON_FOR_CANCELLATION")
                self.cancelStatusOptionLabel.text = cancel_reason
            } else {
                self.cancelStatusLabel.isHidden = true
                self.cancelStatusOptionLabel.isHidden = true
            }
            
            
            
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: RealtySellOutItemApplicationViewController?
}

class RealtySellOutItemApplicationApplyBookingButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var applyBookingButton: MKButton!
    @IBAction func applyBookingButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyBookingButton.rippleDuration) {
           
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemApplicationViewController) {
        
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
    weak var vc: RealtySellOutItemApplicationViewController?
}

class RealtySellOutItemApplicationCancelBookingButtonCell: UITableViewCell {
    @IBOutlet weak var bgView: RoundedUIView!
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var cancelBookingButton: MKButton!
    @IBAction func cancelBookingButton_Click(_ sender: Any) {
        GloVar.shared.delay(cancelBookingButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                switch self.currentState {
                case .can_pay_request_cell:
                    //ALERT_ASK_REQUEST_PAYMENT
    
                    let alert_text = setEstateLocale(name: "ALERT_ASK_REQUEST_PAYMENT") //ALERT_TO_CANCEL_REASON_CANCELLATION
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
                            let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAddPaymentValueVC") as! RealtySellOutItemAddPaymentValueViewController
                            smallVC.parentVC = self.vc!
                            smallVC.orderId = self.field!["id"] as! Int
                            self.vc!.present(smallVC, animated: true, completion: nil)
//                            let id = self.field!["id"] as! Int
//                            ProgressHUD.show()
//                            let estate = Realty()
//                            estate.sendSellOutItemToPayRequestApplicationOnServer(
//                                activity: self.vc!,
//                                id: String(self.vc!.item_id!),
//                                booking_id: String(id),
//                                params: "",
//                                success: { item_booking in
//                                    self.vc!.refreshList(clear: true)
//                                    ProgressHUD.dismiss()
//                                },
//                                error: { error in
//                                    ProgressHUD.dismiss()
//                                    self.vc!.showErrorAlert(error: error)
//                                }
//                            )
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
                    break
                case .can_confirm_cell:
                    //ALERT_ASK_CONFIRMORDER
                    
                    // ?????????
                    let alert_text = setEstateLocale(name: "ALERT_ASK_CONFIRMORDER") //ALERT_TO_CANCEL_REASON_CANCELLATION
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
                            let estate = Realty()
                            estate.sendSellOutItemToConfirmApplicationOnServer(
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
                    break
                case .can_cancel_cell:
                    let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemApplicationCancelReasonSheetVC") as! RealtySellOutItemApplicationCancelReasonSheetViewController
                    smallVC.parentVC = self.vc!
                    smallVC.orderId = self.field!["id"] as! Int
                    smallVC.transitioningDelegate = self.vc!
                    smallVC.modalPresentationStyle = .custom
                    self.vc!.present(smallVC, animated: true, completion: nil)
                    
                    break
                case .can_pay_cancel_cell:
//                    // ?????????
//                    let alert_text = setEstateLocale(name: "ALERT_TO_CANCEL_REASON_CANCELLATION") //ALERT_TO_CANCEL_REASON_CANCELLATION
//                    let alert = UIAlertController(
//                        title: setEstateLocale(name: "WARNING"),
//                        message: alert_text,
//                        preferredStyle: .alert
//                    )
//                    let yesAction = UIAlertAction(
//                        title: setEstateLocale(name: "YES"),
//                        style: .default,
//                        handler: { _ in
//                            alert.dismiss(animated: true)
                            
                            let id = self.field!["id"] as! Int
                            ProgressHUD.show()
                            let estate = Realty()
                            estate.sendSellOutItemToCancelPaymentApplicationOnServer(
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
                            
//                        }
//                    )
//                    let noAction = UIAlertAction(
//                        title: setEstateLocale(name: "NO"),
//                        style: .cancel,
//                        handler: { _ in
//                            alert.dismiss(animated: true)
//                        }
//                    )
//                    alert.addAction(yesAction)
//                    alert.addAction(noAction)
//                    self.vc!.present(alert, animated: true, completion: nil)
                    
                    break
                case .can_finish_cell:
                    // ?????????
                    let alert_text = setEstateLocale(name: "ALERT_ASK_FINISH_APPLICATION") //ALERT_TO_CANCEL_REASON_CANCELLATION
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
                            let estate = Realty()
                            estate.sendSellOutItemToFinishApplicationOnServer(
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
                }
                
            })
        }
        
    }
    
    enum CurrentButtonState {
        case can_pay_request_cell
        case can_confirm_cell
        case can_cancel_cell
        case can_pay_cancel_cell
        case can_finish_cell
    }
    
    var currentState = CurrentButtonState.can_pay_request_cell
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemApplicationViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        //UIColor.appColorPurple
        DispatchQueue.main.async(execute: {
            if (field["cell_type"] as! String) == "can_pay_request_cell" {
                self.currentState = .can_pay_request_cell
                self.buttonLabel.text = setEstateLocale(name: "REQUEST_PAYMENT")
                self.bgView.backgroundColor = .appColorPurple
            }
            if (field["cell_type"] as! String) == "can_confirm_cell" {
                self.currentState = .can_confirm_cell
                self.buttonLabel.text = setEstateLocale(name: "CONFIRM_ORDER")
                self.bgView.backgroundColor = .appColorPurple
            }
            if (field["cell_type"] as! String) == "can_cancel_cell" {
                self.currentState = .can_cancel_cell
                self.buttonLabel.text = setEstateLocale(name: "TO_CANCEL")
                self.cancelBookingButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
                self.cancelBookingButton.layer.borderWidth = 0.5
                self.bgView.backgroundColor = .appColorWhite
            }
            if (field["cell_type"] as! String) == "can_pay_cancel_cell" {
                self.currentState = .can_pay_cancel_cell
                self.buttonLabel.text = setEstateLocale(name: "CANCEL_PAYMENT")
                self.cancelBookingButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
                self.cancelBookingButton.layer.borderWidth = 0.5
                self.bgView.backgroundColor = .appColorWhite
            }
            if (field["cell_type"] as! String) == "can_finish_cell" {
                self.currentState = .can_finish_cell
                self.currentState = .can_confirm_cell
                self.buttonLabel.text = setEstateLocale(name: "COMPLETE_DEAL")
                self.bgView.backgroundColor = .appColorPurple
            }
            
            if self.bgView.backgroundColor == .appColorPurple {
                self.buttonLabel.textColor = .white
            } else {
                self.buttonLabel.textColor = .black
            }
            
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: RealtySellOutItemApplicationViewController?
}

class RealtySellOutItemApplicationCancelRentButtonCell: UITableViewCell {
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
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemApplicationViewController) {
        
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
    weak var vc: RealtySellOutItemApplicationViewController?
}

class RealtySellOutItemApplicationViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate, UIViewControllerTransitioningDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutItemApplicationVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = RENT_OUT_LIST_CNT
    
    var can_refresh = true
    
    weak var parentVC: RealtySellOutItemViewController?
    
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
        DispatchQueue.main.async {
            self.refresh_control.beginRefreshing()
        }
        
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.page_current = 1
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
        let estate = Realty()
        
        var params = [String: Any]()
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        params["status"] = "active"
        estate.getSellOutItemApplicationsListFromServer(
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
                        if let buttonsDict = item["buttons"] as? [String: Any] {
                            // Кнопка "can_pay_request"
                            if buttonsDict["can_pay_request"] as? Bool ?? false {
                                item["cell"] = "can_cancel_cell"
                                item["cell_type"] = "can_pay_request_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                            }
                            
                            // Кнопка "Подтвердить"
                            if buttonsDict["can_confirm"] as? Bool ?? false {
                                item["cell"] = "can_cancel_cell"
                                item["cell_type"] = "can_confirm_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                            }
                            
                            // Кнопка "can_finish"
                            if buttonsDict["can_finish"] as? Bool ?? false {
                                item["cell"] = "can_cancel_cell"
                                item["cell_type"] = "can_finish_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                            }
                            
                            // Кнопка "Отмена"
                            if buttonsDict["can_cancel"] as? Bool ?? false {
                                item["cell"] = "can_cancel_cell"
                                item["cell_type"] = "can_cancel_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                            }
                            
                            // Кнопка "can_pay_cancel"
                            if buttonsDict["can_pay_cancel"] as? Bool ?? false {
                                item["cell"] = "can_cancel_cell"
                                item["cell_type"] = "can_pay_cancel_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                            }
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
            (cell as! RealtySellOutItemApplicationNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "booking_cell":
            (cell as! RealtySellOutItemApplicationItemCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "can_cancel_cell":
            (cell as! RealtySellOutItemApplicationCancelBookingButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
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


