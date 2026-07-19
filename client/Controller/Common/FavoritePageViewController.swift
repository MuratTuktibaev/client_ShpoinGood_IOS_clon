//
//  FavoritePageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class FavoriteCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.pointImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var pointImage: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var deliveryTimeLabel: UILabel!
    @IBOutlet weak var minCostLabel: UILabel!
    @IBOutlet weak var tagsLabel: UILabel!
    @IBOutlet weak var pointCloseView: RoundedUIView!
    @IBOutlet weak var pointCloseLabel: UILabel!
    @IBOutlet weak var pointButton: MKButton!
    @IBAction func pointButton_Click(_ sender: Any) {
        GloVar.shared.delay(pointButton.rippleDuration) {
            
            if self.field!["status"] as? String == "soon" {
                return
            }
            
            let point_id = self.field!["id"] as! Int
            if self.field!["level"] as! Int == 1 {
                if (
                    self.field!["offers_type"] as! String == "products" ||
                    self.field!["offers_type"] as! String == "events"
                ) {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as! PointOneLevelViewController
                        vc.point_id = point_id
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelCouponVC") as! PointOneLevelCouponViewController
                        vc.point_id = point_id
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            } else {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelVC") as! PointTwoLevelViewController
                    vc.point_id = point_id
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
    }
    
    @IBOutlet weak var favoriteImage: UIImageView!
    @IBOutlet weak var favoriteButton: MKButton!
    @IBAction func favoriteButton_Click(_ sender: Any) {
        GloVar.shared.delay(favoriteButton.rippleDuration) {
            let favorite = Favorite()
            let favorite_list = favorite.getSavedFavoriteList()
            
            var in_favorite = false
            var in_favorite_index = -1
            if favorite_list.count > 0 {
                for i in 0...favorite_list.count - 1 {
                    let country_block = self.field!["country"] as! [String: Any]
                    let city_block = self.field!["city"] as! [String: Any]
                    if (
                        favorite_list[i]["id"] as! Int == self.field!["id"] as! Int &&
                        (favorite_list[i]["country"] as! [String: Any])["iso"] as! String == country_block["iso"] as! String &&
                        (favorite_list[i]["city"] as! [String: Any])["id"] as! Int == city_block["id"] as! Int
                    ) {
                        in_favorite = true
                        in_favorite_index = i
                        break
                    }
                }
            }
            
            var new_favorite_list = Array<[String: Any]>()
            if in_favorite {
                self.field!["favorite"] = false
                for j in 0...favorite_list.count - 1 {
                    if j != in_favorite_index {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                DispatchQueue.main.async(execute: {
                    self.favoriteImage.image = UIImage(named: "icon_favorite_unactive.png")
                })
            } else {
                self.field!["favorite"] = true
                
                if favorite_list.count > 0 {
                    for j in 0...favorite_list.count - 1 {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                new_favorite_list.append(self.field!)
                DispatchQueue.main.async(execute: {
                    self.favoriteImage.image = UIImage(named: "icon_favorite_active.png")
                })
            }
            favorite.saveFavoriteList(favorite_list: new_favorite_list)
            self.vc!.refreshPage()
        }
    }
    
    private weak var soonContainerView: UIView!
    private weak var soonDescLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        makeSoonContainerView()
        contentView.bringSubviewToFront(favoriteButton)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.bringSubviewToFront(favoriteButton)
    }
    
    private func makeSoonContainerView() {
        let soonContainerView = UIView()
        soonContainerView.translatesAutoresizingMaskIntoConstraints = false
        soonContainerView.backgroundColor = .appColorBack.withAlphaComponent(0.8)
        soonContainerView.rounded(radius: 12)
        soonContainerView.layer.masksToBounds = true
        soonContainerView.isHidden = true
        
        pointImage.addSubview(soonContainerView)
        soonContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let middleView = UIView()
        middleView.backgroundColor = .clear
        middleView.translatesAutoresizingMaskIntoConstraints = false
        
        soonContainerView.addSubview(middleView)
        middleView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        let alarmImageView = UIImageView()
        alarmImageView.contentMode = .scaleAspectFit
        alarmImageView.image = .alarmIcon
        
        middleView.addSubview(alarmImageView)
        alarmImageView.snp.makeConstraints {
            $0.centerY.leading.equalToSuperview()
            $0.leading.equalToSuperview().inset(24)
            $0.size.equalTo(28)
        }
        
        
        let soonDescLabel = UILabel()
        soonDescLabel.font = UIFont(name: "Rubik-Regular", size: 14)
        soonDescLabel.textColor = UIColor.appColorTextDark
        soonDescLabel.textAlignment = .left
        soonDescLabel.numberOfLines = 0
        
        middleView.addSubview(soonDescLabel)
        soonDescLabel.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalTo(alarmImageView.snp.trailing).offset(8)
            $0.trailing.equalToSuperview()
        }
        
        self.soonContainerView = soonContainerView
        self.soonDescLabel = soonDescLabel
    }
    
    func refreshField(field: [String: Any], index: Int, vc: FavoritePageViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.pointImage.layer.cornerRadius = 12
            self.pointImage.layer.masksToBounds = true
            
            // Открыто/закрыто
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED_NEW")
            if self.field!["working_status"] as! String == "open" {
                self.pointCloseView.isHidden = true
                self.nameLabel.attributedText = nil
                self.nameLabel.text = self.field!["name"] as? String
            } else {
                if let from = self.field!["next_working_from"] as? String,
                   let to = self.field!["next_working_to"] as? String,
                   let nextDay = self.field!["next_working_day"] as? String {
                    let hasDelivery = self.field!["has_delivery"] as? Bool ?? true
                    let hasPickup = self.field!["has_pickup"] as? Bool ?? false
                    let section = self.field!["section"] as? [String: Any]
                    let sectionKey = section?["key"] as? String ?? ""
                    let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
                    
                    let closedPrefix: String
                    if !hasDelivery && hasPickup {
                        if isRestaurantOrShop {
                            closedPrefix = setLocale(name: "CLOSED") + ". " + setLocale(name: "PICKUP") + ": "
                        } else {
                            closedPrefix = setLocale(name: "CLOSED") + ". " + setLocale(name: "NO_DELIVERY") + ": "
                        }
                    } else {
                        closedPrefix = setLocale(name: "CLOSED") + ". " + setLocale(name: "WILL_DELIVER") + ": "
                    }
                    let nextText = closedPrefix + nextDay + " " + setLocale(name: "RENT_FROM_NEW") + " " + from + " " + setLocale(name: "RENT_TO_NEW") + " " + to
                    let attributedText = NSMutableAttributedString()
                     
                    attributedText.append(NSAttributedString(string: self.field!["name"] as? String ?? "", attributes: [.font: UIFont(name: "Rubik-Medium", size: 16)!, .foregroundColor: UIColor.appColorBlack]))
                    attributedText.append(NSAttributedString(string: "\n", attributes: [.font: UIFont(name: "Rubik-Regular", size: 12)!, .foregroundColor: UIColor.clear]))
                    attributedText.append(NSAttributedString(string: nextText, attributes: [.font: UIFont(name: "Rubik-Regular", size: 12)!, .foregroundColor: UIColor.appColorRed]))
                    self.nameLabel.attributedText = attributedText
                    self.nameLabel.numberOfLines = 0
                }
                self.pointCloseView.isHidden = true
            }
            
            // Картинка
            let image_widht = Int((UIScreen.main.bounds.width - 20))
            let image_height = Int(image_widht / 2)
            self.prepareForReuse()
            let frame = CGRect(x: 10, y: 0, width: image_widht, height: image_height)
            self.pointImage.downloadToTableView(
                at: self,
                urlStr: self.field!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_point.png",
                image_frame: frame
            )
            
//            // Наименование
//            self.nameLabel.text = self.field!["name"] as? String
            
            // Доставка / Самовывоз
            if self.field!["has_delivery"] as! Bool {
                if self.field!.keys.contains("zone_status") {
                    if self.field!["zone_status"] is NSNull {
                        self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
                    } else {
                        if self.field!["zone_status"] as! String == "out" {
                            self.deliveryTimeLabel.text = setLocale(name: "DELIVERY_OUT")
                        } else {
                            let time_min = Int(self.field!["delivery_time_min"] as! String)
                            let time_max = Int(self.field!["delivery_time_max"] as! String)
                            let delivery = Int((time_min! + time_max!) / 2)
                            let delivery_text = "~" + String(delivery) + " min"
                            self.deliveryTimeLabel.text = delivery_text
                        }
                    }
                } else {
                    self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
                }
                
                if let superview = self.deliveryTimeLabel.superview,
                   let labelIndex = superview.subviews.firstIndex(of: self.deliveryTimeLabel),
                   labelIndex > 0,
                   let clockImageView = superview.subviews[labelIndex - 1] as? UIImageView {
                    clockImageView.isHidden = false
                    for constraint in clockImageView.constraints {
                        if constraint.firstAttribute == .width {
                            constraint.constant = 14
                        }
                    }
                    for constraint in superview.constraints {
                        if let first = constraint.firstItem as? UIView, let second = constraint.secondItem as? UIView {
                            if (first == self.deliveryTimeLabel && second == clockImageView) ||
                               (first == clockImageView && second == self.deliveryTimeLabel) {
                                constraint.constant = 5
                            }
                        }
                    }
                }
            } else {
                // Нет доставки — проверяем самовывоз (как на Android)
                let section = self.field!["section"] as? [String: Any]
                let sectionKey = section?["key"] as? String ?? ""
                let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
                let hasPickup = isRestaurantOrShop
                self.deliveryTimeLabel.text = hasPickup ? setLocale(name: "PICKUP") : setLocale(name: "NO_DELIVERY")
                
                if let superview = self.deliveryTimeLabel.superview,
                   let labelIndex = superview.subviews.firstIndex(of: self.deliveryTimeLabel),
                   labelIndex > 0,
                   let clockImageView = superview.subviews[labelIndex - 1] as? UIImageView {
                    clockImageView.isHidden = hasPickup
                    for constraint in clockImageView.constraints {
                        if constraint.firstAttribute == .width {
                            constraint.constant = hasPickup ? 0 : 14
                        }
                    }
                    for constraint in superview.constraints {
                        if let first = constraint.firstItem as? UIView, let second = constraint.secondItem as? UIView {
                            if (first == self.deliveryTimeLabel && second == clockImageView) ||
                               (first == clockImageView && second == self.deliveryTimeLabel) {
                                constraint.constant = hasPickup ? 0 : 5
                            }
                        }
                    }
                }
            }
            
            // Минимальная стоимость заказа
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let min_cost = self.field!["min_cost"] as! Double
            self.minCostLabel.text = String(format: "%g", min_cost) + symbol
            
            // Оценка
            //self.ratingLabel.text = buildRatingText(str_rating: self.field!["rating"] as! String)
            self.ratingLabel.text = self.field!["rating"] as? String
            
            // Список тегов
            var tags = ""
            let tag_arr = self.field!["tags"] as! Array<[String: Any]>
            if tag_arr.count > 0 {
                for i in 0...tag_arr.count - 1 {
                    if i == 0 {
                        tags = tag_arr[i]["name"] as! String
                    } else {
                        tags = tags + ", " + (tag_arr[i]["name"] as! String)
                    }
                }
            }
            self.tagsLabel.text = tags
            
            // Избранные
            if self.field!["favorite"] as! Bool {
                self.favoriteImage!.image = UIImage(named: "icon_favorite_active.png")
            } else {
                self.favoriteImage!.image = UIImage(named: "icon_favorite_unactive.png")
            }
            
            self.soonDescLabel.text = setLocale(name: "OPEN_PREPARE")
            
            if self.field!["status"] as? String == "soon" {
                self.soonContainerView.isHidden = false
                self.pointCloseView.isHidden = true
            } else {
                self.soonContainerView.isHidden = true
            }
            
            
            self.nameLabel.setNeedsUpdateConstraints()
            self.contentView.setNeedsUpdateConstraints()
            self.nameLabel.updateConstraintsIfNeeded()
            self.contentView.updateConstraintsIfNeeded()
            self.nameLabel.setNeedsLayout()
            self.contentView.setNeedsLayout()
            self.nameLabel.layoutIfNeeded()
            self.contentView.layoutIfNeeded()

            if let table = vc.table_view {
                table.beginUpdates()
                table.endUpdates()
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: FavoritePageViewController?
}

class FavoritePageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "FavoritePageVC"
    
    var IS_SHOWN = false
    
    var favoriteEmptyVC: FavoriteEmptyViewController?
    
    @IBOutlet weak var headerLabel: UILabel!
    
    var current_default_delivery_address = [String: Any]()
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appColorWhite
        table_view.backgroundColor = .appColorWhite
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 110, right: 0)
        table_view.contentOffset = CGPoint(x: 0, y: 0)
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()
        
        // BROADCAST
        self.registerBroadcast()
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_FAVORITE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            return
        }
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
         
        // Обновление списка
        self.refreshPage()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        //APP_IMAGE_CACHE.removeAllObjects()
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
        self.headerLabel.text = setLocale(name: "FAVORITES")
    }
    
    func refreshPage() {
        ProgressHUD.show()
        
        // Текущие выбранный адрес доставки
        let geo = Geo()
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
        
        // Ищем все избранные заведения этого города и страны
        let favorite = Favorite()
        let saved_favorite_list = favorite.getSavedFavoriteList()
        var ids = Array<Int>()
        if saved_favorite_list.count > 0 {
            for i in 0...saved_favorite_list.count - 1 {
                let country_block = saved_favorite_list[i]["country"] as! [String: Any]
                let city_block = saved_favorite_list[i]["city"] as! [String: Any]
                if (
                    country_block["iso"] as! String == current_default_delivery_address["country_iso"] as! String &&
                    city_block["id"] as! Int == current_default_delivery_address["city_id"] as! Int
                ) {
                    ids.append(saved_favorite_list[i]["id"] as! Int)
                }
            }
        }
        
        
        if ids.count == 0 {
            DispatchQueue.main.async(execute: {
                /*
                 if GloVar.shared.mainVC!.favoritePageVC == nil {
                 return
                 }
                 */
                if self.favoriteEmptyVC == nil {
                    self.favoriteEmptyVC = self.storyboard?.instantiateViewController(withIdentifier: "FavoriteEmptyVC") as? FavoriteEmptyViewController
                    self.favoriteEmptyVC!.view.alpha = 0
                    self.favoriteEmptyVC!.view.frame = self.table_view.frame
                    //self.favoriteEmptyVC!.view.frame = CGRect(x: self.view.frame.minX, y: self.view.frame.minY, width: self.view.frame.width, height: self.view.frame.height - 70)
                    
                    // Показываем окно
                    UIView.transition(
                        with: self.view,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            self.view.addSubview(self.favoriteEmptyVC!.view)
                            self.favoriteEmptyVC!.view.alpha = 1
                        },
                        completion: { _ in
                            
                        }
                    )
                }
                
                self.LIST = Array<[String: Any]>()
                self.table_view.reloadData()
                ProgressHUD.dismiss()
            })
        } else {
            let point = Point()
            var params = [String: Any]()
            params["tag_id"] = ""
            params["section_id"] = ""
            params["name"] = ""
            params["sort"] = ""
            params["city_id"] = self.current_default_delivery_address["city_id"]
            params["page_size"] = ids.count
            params["page"] = 1
            params["lat"] = self.current_default_delivery_address["lat"]
            params["lng"] = self.current_default_delivery_address["lng"]
            params["ids"] = ids
            point.getPointListFromServer(
                activity: self,
                params: params,
                success: { point_data in
                    
                    let favorite_list = point_data["items"] as! Array<[String: Any]>
                    
                    DispatchQueue.main.async(execute: {
                        if self.favoriteEmptyVC != nil {
                            UIView.transition(
                                with: self.view,
                                duration: DURATION_TRANSFER,
                                options: [.curveEaseIn],
                                animations: {
                                    self.favoriteEmptyVC?.view.removeFromSuperview()
                                },
                                completion: { _ in
                                    self.favoriteEmptyVC = nil
                                }
                            )
                        }
                        
                        self.LIST = Array<[String: Any]>()
                        for i in 0...favorite_list.count - 1 {
                            var item = favorite_list[i]
                            item["cell"] = "point_cell"
                            item["favorite"] = true
                            self.LIST.append(item)
                        }
                        self.table_view.reloadData()
                        
                        ProgressHUD.dismiss()
                    })
                    
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        ProgressHUD.dismiss()
                    })
                }
            )
        }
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
        
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        (cell as! FavoriteCell).refreshField(field: row, index: indexPath.row, vc: self)
        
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
