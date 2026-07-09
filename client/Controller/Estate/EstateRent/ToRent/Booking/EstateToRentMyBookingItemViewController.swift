//
//  EstateToRentMyBookingItemViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 03.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class EstateToRentMyBookingItemInfoCell: UITableViewCell {
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var createdLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // ID
            self.idLabel.text = setEstateLocale(name: "BOOKING") + " #" + String(self.field!["id"] as! Int)
            
            // Дата
            self.createdLabel.text = self.field!["created"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemStatusCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Статус
            self.headerLabel.text = self.field!["name"] as? String
            
            // Описание статуса
            self.descLabel.text = self.field!["desc"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemEstateCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var propertiesLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем картинку
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
            let images = self.field!["images"] as! Array<String>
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
            self.priceLabel.text = self.field!["price_label"] as? String
            
            // Свойства
            let dot = " \u{25CF} "
            var properties = ""
            let properties_object = self.field!["properties"] as! [String: Any]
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
            
            // Заголвки основной формы
            self.vc!.headerPriceLabel.text = self.field!["price_label"] as? String
            self.vc!.headerPropertiesLabel.text = properties
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemUserCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var headerNameLabel: UILabel!
    @IBOutlet weak var valueNameLabel: UILabel!
    @IBOutlet weak var headerDatesLabel: UILabel!
    @IBOutlet weak var valueDatesLabel: UILabel!
    @IBOutlet weak var headerPhoneLabel: UILabel!
    @IBOutlet weak var valuePhoneLabel: UILabel!
    @IBOutlet weak var headerEmailLabel: UILabel!
    @IBOutlet weak var valueEmailLabel: UILabel!
    @IBOutlet weak var headerGuestCountLabel: UILabel!
    @IBOutlet weak var valueGuestCountLabel: UILabel!
    @IBOutlet weak var headerArrivalTimeLabel: UILabel!
    @IBOutlet weak var valueArrivalTimeLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["label"] as? String
            
            // Имя
            self.headerNameLabel.text = setEstateLocale(name: "NAME")
            self.valueNameLabel.text = self.field!["name"] is NSNull ? setEstateLocale(name: "EMPTY_NAME") : self.field!["name"] as? String
            
            // Длительность бронирования
            self.headerDatesLabel.text = setEstateLocale(name: "DATE_LABEL")
            self.valueDatesLabel.text = self.field!["dates"] as? String
            
            // Номер телефона
            self.headerPhoneLabel.text = setEstateLocale(name: "PHONE_NUMBER")
            self.valuePhoneLabel.text = self.field!["phone"] is NSNull ? setEstateLocale(name: "EMPTY_PHONE_NUMBER") : self.field!["phone"] as? String
            
            // Email
            self.headerEmailLabel.text = setEstateLocale(name: "EMAIL")
            self.valueEmailLabel.text = self.field!["email"] is NSNull ? setEstateLocale(name: "EMPTY_EMAIL") : self.field!["email"] as? String
            
            // Количество гостей
            self.headerGuestCountLabel.text = setEstateLocale(name: "NUMBER_OF_GUESTS")
            self.valueGuestCountLabel.text = String(self.field!["guest_count"] as! Int)
            
            // Время заезда
            self.headerArrivalTimeLabel.text = setEstateLocale(name: "ARRIVAL_TIME")
            self.valueArrivalTimeLabel.text = self.field!["arrival_time"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemPriceCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var priceValueLabel: UILabel!
    @IBOutlet weak var feeLabel: UILabel!
    @IBOutlet weak var feeValueLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var totalValueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["label"] as? String
            
            // Описание расчета
            self.priceLabel.text = self.field!["price_label"] as? String
            self.priceValueLabel.text = self.field!["price_value_label"] as? String
            
            // Комиссия
            self.feeLabel.text = self.field!["fee_label"] as? String
            self.feeValueLabel.text = self.field!["fee_value_label"] as? String
            
            // Итого
            self.totalLabel.text = self.field!["total_label"] as? String
            self.totalValueLabel.text = self.field!["total_value_label"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemOwnerCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameValueLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var phoneValueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Статус
            self.headerLabel.text = self.field!["label"] as? String
            
            // Имя
            self.nameLabel.text = setEstateLocale(name: "NAME")
            self.nameValueLabel.text = self.field!["name"] as? String
            
            // Номер телефона
            self.phoneLabel.text = setEstateLocale(name: "PHONE_NUMBER")
            self.phoneValueLabel.text = self.field!["phone"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemWhiteButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            
            switch self.field!["type"] as! String {
            case "can_problem":
                
                if self.field!["problem_telegram"] is NSNull {
                    self.vc!.showErrorAlert(error: setEstateLocale(name: "ACTION_FAILED"))
                    return
                }
                
                let link = self.field!["problem_telegram"] as! String
                guard let url = URL(string: link) else {
                    return
                }
                UIApplication.shared.open(url)
                
                break
            case "can_cancel":
                
                ProgressHUD.show()
                let estate = Estate()
                estate.cancelToRentMyBookingItemFromServer(
                    activity: self.vc!,
                    id: String(self.vc!.item_id!),
                    params: "",
                    success: { confirm_data in
                        self.vc!.refreshItem()
                    },
                    error: { error in
                        self.vc!.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                )
                
                break
            default:
                break
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            switch self.field!["type"] as! String {
            case "can_problem":
                self.buttonLabel.text = setEstateLocale(name: "PROBLEM")
                break
            case "can_cancel":
                self.buttonLabel.text = setEstateLocale(name: "TO_CANCEL_RENT")
                break
            default:
                break
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemPurpleButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {

            switch self.field!["type"] as! String {
            case "can_call":
                let calling_number = self.field!["phone"] as! String
                guard let number = URL(string: "tel://" + calling_number) else {
                    return
                }
                UIApplication.shared.open(number)
                break
            case "can_finished":
                
                ProgressHUD.show()
                let estate = Estate()
                estate.confirmToRentMyBookingItemFromServer(
                    activity: self.vc!,
                    id: String(self.vc!.item_id!),
                    params: "",
                    success: { confirm_data in
                        self.vc!.refreshItem()
                    },
                    error: { error in
                        self.vc!.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                )
                
                break
            case "can_pay":
                
                let payment = self.field!["payment"] as! [String: Any]
                var alert_text = ""
                if payment["payment_url"] is NSNull {
                    alert_text = "payment_url is null \n"
                }
                if payment["payment_success"] is NSNull {
                    alert_text = "payment_success is null \n"
                }
                if payment["payment_failure"] is NSNull {
                    alert_text = "payment_failure is null \n"
                }
                if alert_text != "" {
                    self.vc!.showErrorAlert(error: alert_text)
                    return
                }
                
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateWebPaymentVC") as! EstateWebPaymentViewController
                    vc.payment_url = payment["payment_url"] as! String
                    vc.payment_success = payment["payment_success"] as! String
                    vc.payment_failure = payment["payment_failure"] as! String
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            
                        }
                    )
                })
                
                break
            case "can_review":
                DispatchQueue.main.async(execute: {
                    
                    GloVar.shared.current_bottom_sheet_height = 400
                    
                    let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetToRentMyBookingRatingVC") as! EstateBottomSheetToRentMyBookingRatingViewController
                    smallVC.parentVC = self.vc!
                    smallVC.transitioningDelegate = self.vc!
                    smallVC.modalPresentationStyle = .custom
                    self.vc!.present(smallVC, animated: true, completion: nil)
                })
                break
            default:
                break
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            switch self.field!["type"] as! String {
            case "can_call":
                self.buttonLabel.text = setEstateLocale(name: "CALL")
                break
            case "can_finished":
                self.buttonLabel.text = setEstateLocale(name: "CONFIRM_BOOKING")
                break
            case "can_pay":
                self.buttonLabel.text = setEstateLocale(name: "TO_PAY")
                break
            case "can_review":
                self.buttonLabel.text = setEstateLocale(name: "RATE_RENT")
                break
            default:
                break
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemPurplePlusButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    @IBOutlet weak var payLabelLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            let payment = self.field!["payment"] as! [String: Any]
            var alert_text = ""
            if payment["payment_url"] is NSNull {
                alert_text = "payment_url is null \n"
            }
            if payment["payment_success"] is NSNull {
                alert_text = "payment_success is null \n"
            }
            if payment["payment_failure"] is NSNull {
                alert_text = "payment_failure is null \n"
            }
            if alert_text != "" {
                self.vc!.showErrorAlert(error: alert_text)
                return
            }

            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateWebPaymentVC") as! EstateWebPaymentViewController
                vc.payment_url = payment["payment_url"] as! String
                vc.payment_success = payment["payment_success"] as! String
                vc.payment_failure = payment["payment_failure"] as! String
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        
                    }
                )
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentMyBookingItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "TO_PAY")
            self.payLabelLabel.text = self.field!["pay_label"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentMyBookingItemViewController?
}

class EstateToRentMyBookingItemViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentMyBookingItemVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    var current_item: [String: Any]?
    var rating = "0"
    var review_text = ""
    
    @IBOutlet weak var headerPriceLabel: UILabel!
    @IBOutlet weak var headerPropertiesLabel: UILabel!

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
        
        self.refreshItem()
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

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        //if segue.destination is BottomSheetCountryListViewController {
            segue.destination.transitioningDelegate = self
            segue.destination.modalPresentationStyle = .custom
        //}
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func refreshItem() {
        ProgressHUD.show()
        
        let estate = Estate()
        estate.getToRentMyBookingItemFromServer(
            activity: self,
            id: String(self.item_id!),
            params: "",
            success: { item_data in
                
                self.current_item = item_data
                
                self.LIST = Array<[String: Any]>()
                
                // Информация
                let info_cell = [
                    "cell": "info_cell",
                    "height": CGFloat(0),
                    "id": self.current_item!["id"],
                    "created": self.current_item!["created"]
                ] as! [String: Any]
                self.LIST.append(info_cell)
                
                // Недвижимость
                var estate_cell =
                self.current_item!["estate"] as! [String: Any]
                estate_cell["cell"] = "estate_cell"
                estate_cell["height"] = CGFloat(0)
                self.LIST.append(estate_cell)
                
                // Статус
                var status_cell =
                self.current_item!["status"] as! [String: Any]
                status_cell["cell"] = "status_cell"
                status_cell["height"] = CGFloat(0)
                self.LIST.append(status_cell)
                
                // Арендатор
                var user_cell =
                self.current_item!["user"] as! [String: Any]
                user_cell["cell"] = "user_cell"
                user_cell["height"] = CGFloat(0)
                self.LIST.append(user_cell)
                
                // Детализация цены
                var price_cell =
                self.current_item!["price"] as! [String: Any]
                price_cell["cell"] = "price_cell"
                price_cell["height"] = CGFloat(0)
                self.LIST.append(price_cell)
                
                // Собственник
                let owner = self.current_item!["owner"] as! [String: Any]
                if owner["can"] as! Bool {
                    var owner_cell = owner
                    owner_cell["cell"] = "owner_cell"
                    owner_cell["height"] = CGFloat(0)
                    self.LIST.append(owner_cell)
                }
                
                // Кнопки
                let payment = self.current_item!["payment"] as! [String: Any]
                let buttons = self.current_item!["buttons"] as! [String: Any]
                
                // Кнопка - Позвонить
                if buttons["can_call"] as! Bool {
                    let call_button = [
                        "cell": "purple_button_cell",
                        "height": CGFloat(0),
                        "type": "can_call",
                        "phone": owner["phone"]
                    ] as! [String: Any]
                    self.LIST.append(call_button)
                }
                
                // Кнопка - Подтвердить заселение
                if buttons["can_pay"] as! Bool {
                    
                    if buttons["pay_label"] is NSNull {
                        // Кнопка - Оплатить
                        let pay_button = [
                            "cell": "purple_button_cell",
                            "height": CGFloat(0),
                            "type": "can_pay",
                            "payment": payment
                        ] as! [String: Any]
                        self.LIST.append(pay_button)
                    } else {
                        // Кнопка - Оплатить до срока
                        let pay_plus_button = [
                            "cell": "purple_plus_button_cell",
                            "height": CGFloat(0),
                            "type": "can_pay",
                            "pay_label": buttons["pay_label"],
                            "payment": payment
                        ] as! [String: Any]
                        self.LIST.append(pay_plus_button)
                    }
                }
                
                // Кнопка - Оценить аренду
                if buttons["can_review"] as! Bool {
                    let review_button = [
                        "cell": "purple_button_cell",
                        "height": CGFloat(0),
                        "type": "can_review"
                    ] as! [String: Any]
                    self.LIST.append(review_button)
                }
                // Кнопка - Проблема
                if buttons["can_problem"] as! Bool {
                    let problem_button = [
                        "cell": "white_button_cell",
                        "height": CGFloat(0),
                        "type": "can_problem",
                        "problem_telegram": buttons["problem_telegram"]
                    ] as! [String: Any]
                    self.LIST.append(problem_button)
                }
                
                // Кнопка - Отменить аренду
                if buttons["can_cancel"] as! Bool {
                    let cancel_button = [
                        "cell": "white_button_cell",
                        "height": CGFloat(0),
                        "type": "can_cancel"
                    ] as! [String: Any]
                    self.LIST.append(cancel_button)
                }
                
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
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
        case "info_cell":
            (cell as! EstateToRentMyBookingItemInfoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "status_cell":
            (cell as! EstateToRentMyBookingItemStatusCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "estate_cell":
            (cell as! EstateToRentMyBookingItemEstateCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "user_cell":
            (cell as! EstateToRentMyBookingItemUserCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "price_cell":
            (cell as! EstateToRentMyBookingItemPriceCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "owner_cell":
            (cell as! EstateToRentMyBookingItemOwnerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "white_button_cell":
            (cell as! EstateToRentMyBookingItemWhiteButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "purple_button_cell":
            (cell as! EstateToRentMyBookingItemPurpleButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "purple_plus_button_cell":
            (cell as! EstateToRentMyBookingItemPurplePlusButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension EstateToRentMyBookingItemViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - GloVar.shared.current_bottom_sheet_height
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: GloVar.shared.current_bottom_sheet_height
            )
        )
    }
    
    // return a Bonsai Controller with SlideIn or Bubble transition animator
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
    
        /// With Background Color ///
    
        // Slide animation from .left, .right, .top, .bottom
        return BonsaiController(fromDirection: .bottom, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
    
    
        /// With Blur Style ///
        
        // Slide animation from .left, .right, .top, .bottom
        //return BonsaiController(fromDirection: .bottom, blurEffectStyle: .light, presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, blurEffectStyle: .dark,  presentedViewController: presented, delegate: self)
    }
}
