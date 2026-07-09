//
//  RealtySellOutPageModerationViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 09.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtySellOutPageModerationNothingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutPageModerationViewController) {
        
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
    weak var vc: RealtySellOutPageModerationViewController?
}

class RealtySellOutPageModerationCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }
    
    var bookingFlag: Bool = false
    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var verifiedBackView: RoundedUIView!
    @IBOutlet weak var verifiedLabel: UILabel!
    @IBOutlet weak var premiumImageView: UIImageView!
    @IBOutlet weak var bookingImageView: UIImageView!
    @IBOutlet weak var noPaidBackView: RoundedUIView!
    @IBOutlet weak var noPaidLabel: UILabel!
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var propertiesLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    
    @IBOutlet weak var openRentOutItemButton: MKButton!
    @IBAction func openRentOutItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(openRentOutItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemVC") as! RealtySellOutItemViewController // MARK: NEED FIX
                vc.item_id = self.field!["id"] as? Int
                vc.price_label = self.priceLabel.text!
                vc.bookingFlag = self.bookingFlag
                vc.properties_label = self.propertiesLabel.text!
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
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutPageModerationViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем картинку
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
            let images = self.field!["images"] as! Array<String>
            if images.count > 0 {
                let image_widht = Int((UIScreen.main.bounds.width - 20))
                let image_height = Int(image_widht / 2)
                self.prepareForReuse()
                let frame = CGRect(x: 0, y: 0, width: image_widht, height: image_height)
                self.photoImageView.downloadToTableView(
                    at: self,
                    urlStr: images[0],
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_point.png",
                    image_frame: frame
                )
            } else {
                self.photoImageView.image = UIImage(named: "no_photo_point")
            }
            
            // Проверено
            self.verifiedLabel.text = setEstateLocale(name: "CHECKED")
            if self.field!["verified"] as! Bool {
                self.verifiedBackView.isHidden = false
            } else {
                self.verifiedBackView.isHidden = true
            }
            
            // Есть Заказы
            if self.field!["orders"] as! Bool {
                self.bookingFlag = true
                self.bookingImageView.isHidden = false
            } else {
                self.bookingImageView.isHidden = true
            }
            
            // Премиум
            if self.field!["premium"] as! Bool {
                self.premiumImageView.isHidden = false
            } else {
                self.premiumImageView.isHidden = true
            }
            
            // Не оплачено
            self.noPaidLabel.text = setEstateLocale(name: "NOT_PAID")
            if self.field!["paid"] as! Bool {
                self.noPaidBackView.isHidden = true
            } else {
                self.noPaidBackView.isHidden = false
            }
            
            
            // ID
            self.idLabel.text = "ID: " + String(self.field!["id"] as! Int)
            
            // Цена
            self.priceLabel.text = self.field!["price_label"] as? String
            
            // Свойства
            let dot = " \u{25CF} "
            var properties = ""
            let properties_array = self.field!["properties"] as! Array<String>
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
            
            // Адрес
            self.addressLabel.text = self.field!["address"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutPageModerationViewController?
}

class RealtySellOutPageModerationViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutPageModerationVC"
    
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

        DispatchQueue.main.async(execute: {
            self.refresh_control.beginRefreshing()
            self.refreshList(clear: true)
        })
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshList(clear: true)
        
        if GloVar.shared.rent_out_item_after_complete != nil {
            let item_id = GloVar.shared.rent_out_item_after_complete
            GloVar.shared.rent_out_item_after_complete = nil
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemVC") as! EstateRentOutItemViewController // MARK: NEED FIX
                vc.item_id = item_id
                self.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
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
        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.page_current = 1
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        // MARK: NEED FIX
        let estate = Realty()
        
        var params = [String: Any]()
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        params["status"] = "moderation"
        estate.getMySellOutListFromServer(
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
                        
                        item["cell"] = "sell_out_cell"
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
            (cell as! RealtySellOutPageModerationNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
        } else {
            (cell as! RealtySellOutPageModerationCell).refreshField(field: row, index: indexPath.row, vc: self)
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
