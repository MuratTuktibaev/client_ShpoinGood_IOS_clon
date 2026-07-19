//
//  PointOfferInfoViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class PointOfferInfoImageCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerImage: DownloadableImageView!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOfferInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.prepareForReuse()
            let frame = self.offerImage.frame
            let imageUrl = (self.vc!.current_offer!["image_small"] as? String) ?? (self.vc!.current_offer!["image"] as? String) ?? ""
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: imageUrl,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOfferInfoViewController?
}

class PointOfferInfoNameCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: PointOfferInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
            self.descLabel.text = self.field!["desc"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOfferInfoViewController?
}

class PointOfferInfoDescCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: PointOfferInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
            self.descLabel.text = self.field!["desc"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOfferInfoViewController?
}

class PointOfferInfoViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointOfferInfoVC"
    
    var IS_SHOWN = false
    
    var current_point: [String: Any]?
    var current_offer: [String: Any]?
    
    @IBOutlet weak var headerLabel: UILabel!
    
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
            
            self.headerLabel.text = self.current_offer!["name"] as? String
            
            self.showOfferInfo()
            
//            // AppMetrica - Отправка показа товара
//            let point_param = self.current_point!
//            let offer_param = self.current_offer!
//            let order_param = [String: Any]()
//            GloVar.shared.sendAppMetrica(
//                activity: self,
//                event_name: "Show offer",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
//            // Facebook - Отправка показа товара
//            GloVar.shared.sendFacebook(
//                activity: self,
//                event_name: "Show offer",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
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

    @IBOutlet weak var shareLinkFloatView: UIView!
    @IBOutlet weak var shareLinkFloatButton: MKButton!
    @IBAction func sharLinkFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(shareLinkFloatButton.rippleDuration) {
            if let current_offer = self.current_offer, let shareLink = current_offer["share_link"] as? String {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self.present(activity, animated: true, completion: nil)
            }
        }
    }
    
    @IBOutlet weak var bookNowButton: MKButton!
    @IBAction func bookNowButton_Click(_ sender: Any) {
        GloVar.shared.delay(bookNowButton.rippleDuration) {
            // Проверка наличия заказа при вариантах
            if self.current_point!["offers_type"] as! String == "events" {
                if self.current_offer!["has_variants"] as! Bool {
                    let order = Order()
                    let basket_order_list = order.getBasketOrderList()
                    if basket_order_list.count > 0 {
                        
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: setLocale(name: "ALERT_HAVE_NOT_COMPLETE_ORDER"),
                            preferredStyle: .alert
                        )
                        let clearBasketAction = UIAlertAction(
                            title: setLocale(name: "CLEAR_BASKET"),
                            style: .default,
                            handler: {_ in
                                let order = Order()
                                order.clearBasket()
                            }
                        )
                        let okAction = UIAlertAction(
                            title: "OK",
                            style: .default,
                            handler: nil
                        )
                        alert.addAction(clearBasketAction)
                        alert.addAction(okAction)
                        self.present(
                            alert,
                            animated: true,
                            completion: {
                                
                            }
                        )
                        return
                    }
                    
                    DispatchQueue.main.async(execute: {
                        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PointOfferVariantEventVC") as! PointOfferVariantEventViewController
                        vc.current_point = self.current_point
                        vc.current_offer_id = self.current_offer!["id"] as? Int
                        self.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    // TODO Когда у туров есть товар без вариантов
                }
            }
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.bookNowButton.setTitle(setLocale(name: "BOOK_NOW"), for: .normal)
    }
    
    func showOfferInfo() {
        self.LIST = Array<[String: Any]>()
        
        // Картинка
        let image_item = [
            "cell": "image_cell",
            "height": CGFloat(0),
        ] as [String : Any]
        self.LIST.append(image_item)

        // Наименование
        var txt = ""
        if self.current_offer!["unit"] is NSNull {
            txt = ""
        } else {
            let quantity = String(format: "%g", self.current_offer!["quantity"] as! Double)
            if quantity != "0" || quantity != "0.0" {
                let unit = self.current_offer!["unit"] as! String
                txt = quantity + " " + unit
            }
        }
        let name_item = [
            "cell": "name_cell",
            "height": CGFloat(0),
            "text": self.current_offer!["name"] as! String,
            "desc": txt
        ] as [String : Any]
        self.LIST.append(name_item)

        // Описание
        let desc_cell = [
            "cell": "desc_cell",
            "height": CGFloat(0),
            "text": setLocale(name: "DESCRIPTION"),
            "desc": self.current_offer!["description"] as! String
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
        case "image_cell":
            (cell as! PointOfferInfoImageCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "name_cell":
            (cell as! PointOfferInfoNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "desc_cell":
            (cell as! PointOfferInfoDescCell).refreshField(field: row, index: indexPath.row, vc: self)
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
