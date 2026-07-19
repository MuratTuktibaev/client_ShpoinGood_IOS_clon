//
//  SearchFullViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.01.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SearchFullNothingCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: SearchFullViewController) {
        
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "NOTHING_FOUND")
            self.descLabel.text = setLocale(name: "NOTHING_HERE")
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: SearchFullViewController?
}

class SearchFullPointCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.pointImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var pointImage: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var deliveryTimeLabel: UILabel!
    @IBOutlet weak var tagsLabel: UILabel!
    @IBOutlet weak var pointButton: MKButton!
    @IBAction func pointButton_Click(_ sender: Any) {
        GloVar.shared.delay(pointButton.rippleDuration) {
            
            if self.field!["status"] as? String == "soon" {
                return
            }
            
            let point = self.field!["point"] as! [String: Any]
            let point_id = point["id"] as! Int
            if point["level"] as! Int == 1 {
                if (
                    point["offers_type"] as! String == "products" ||
                    point["offers_type"] as! String == "events"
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
    
    private weak var soonContainerView: UIView!
    private weak var soonDescLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        makeSoonContainerView()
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
    
    func refreshField(field: [String: Any], index: Int, vc: SearchFullViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.pointImage.layer.cornerRadius = 12
            self.pointImage.layer.masksToBounds = true
            
            
            
            // Картинка
            //let image_widht = Int((UIScreen.main.bounds.width - 20))
            //let image_height = Int(image_widht / 2)
            let image_widht = 58
            let image_height = 58
            self.prepareForReuse()
            let frame = CGRect(x: 10, y: 0, width: image_widht, height: image_height)
            let point = self.field!["point"] as! [String: Any]
            self.pointImage.downloadToTableView(
                at: self,
                urlStr: point["image_small"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            
            // Наименование
            self.nameLabel.text = point["name"] as? String
            
            // Доставка / Самовывоз
            if point["has_delivery"] as! Bool {
                if point.keys.contains("zone_status") {
                    if point["zone_status"] is NSNull {
                        var delivery_text = setLocale(name: "DELIVERY_TIME")
                        delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: point["delivery_time_min"] as! String)
                        delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: point["delivery_time_max"] as! String)
                        self.deliveryTimeLabel.text = delivery_text
                    } else {
                        if point["zone_status"] as! String == "out" {
                            self.deliveryTimeLabel.text = setLocale(name: "DELIVERY_OUT")
                        } else {
                            var delivery_text = setLocale(name: "DELIVERY_TIME")
                            delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: point["delivery_time_min"] as! String)
                            delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: point["delivery_time_max"] as! String)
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
                let offersType = point["offers_type"] as? String ?? ""
                let isServiceOrEvent = (offersType == "services" || offersType == "events")
                let hasPickup = (point["has_pickup"] as? Bool ?? false) && !isServiceOrEvent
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
            
            // Список тегов
            var tags = ""
            let tag_arr = point["tags"] as! Array<[String: Any]>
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
            
            self.soonDescLabel.text = setLocale(name: "OPEN_PREPARE")
            
            if self.field!["status"] as? String == "soon" {
                self.soonContainerView.isHidden = false
            } else {
                self.soonContainerView.isHidden = true
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchFullViewController?
}

class SearchFullOfferCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.image.cancelLoadingImage()
    }
    
    @IBOutlet weak var back: RoundedUIView!
    @IBOutlet weak var image: DownloadableImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var quantityLabel: UILabel!
    @IBOutlet weak var offerButton: MKButton!
    @IBAction func offerButton_Click(_ sender: Any) {
        GloVar.shared.delay(self.offerButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let point = self.field!["point"] as! [String: Any]
                let point_id = point["id"] as! Int
                if point["level"] as! Int == 1 {
                    if (
                        point["offers_type"] as! String == "products" ||
                        point["offers_type"] as! String == "events"
                    ) {
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as! PointOneLevelViewController
                            vc.point_id = point_id
                            vc.offer_name = self.field!["name"] as! String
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
                        vc.offer_name = self.field!["name"] as! String
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: SearchFullViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Картинка
            self.prepareForReuse()
            let frame = CGRect(
                x: self.image.frame.minX,
                y: self.image.frame.minY,
                width: 100,
                height: 100
            )
            self.image.downloadToCollectionView(
                at: self,
                urlStr: self.field!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image.layer.cornerRadius = 12
            self.image.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.priceLabel.text = String(format: "%g", self.field!["price"] as! Double) + symbol
            // Наименование
            self.nameLabel.text = self.field!["name"] as? String
            // Вес/Объем
            if self.field!["show_quantity"] as! Bool {
                if self.field!["unit"] is NSNull {
                    self.quantityLabel.text = ""
                } else {
                    let unit = self.field!["unit"] as! String
                    self.quantityLabel.text = String(format: "%g", self.field!["quantity"] as! Double) + " " + unit
                }
            } else {
                self.quantityLabel.text = ""
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchFullViewController?
}
class SearchFullOfferMoreCell: UICollectionViewCell {
    
    @IBOutlet weak var moreLabel: UILabel!
    @IBOutlet weak var offerMoreButton: MKButton!
    @IBAction func offerMoreButton_Click(_ sender: Any) {
        GloVar.shared.delay(self.offerMoreButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let point = self.field!["point"] as! [String: Any]
                let point_id = point["id"] as! Int
                if point["level"] as! Int == 1 {
                    if (
                        point["offers_type"] as! String == "products" ||
                        point["offers_type"] as! String == "events"
                    ) {
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as! PointOneLevelViewController
                            vc.point_id = point_id
                            vc.offer_name = self.vc!.current_hint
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
                        vc.offer_name = self.vc!.current_hint
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: SearchFullViewController) {
        
        DispatchQueue.main.async(execute: {
            self.field = field
            self.index = index
            self.vc = vc
            
            self.moreLabel.text = setLocale(name: "SHOW_MORE")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchFullViewController?
}
class SearchFullOfferListCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    func refreshField(field: [String: Any], index: Int, vc: SearchFullViewController) {
        
        DispatchQueue.main.async(execute: {
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
            }
            
            self.field = field
            self.index = index
            self.vc = vc
            
            self.OFFER_LIST = Array<[String: Any]>()
            self.collectionView.reloadData()
            
            let point = self.field!["point"] as! [String: Any]
            let offer_list = self.field!["offers"] as! Array<[String: Any]>
            let cnt = Int(self.field!["count"] as! String)
            var show_more = false
            if offer_list.count != cnt {
                show_more = true
            }
            
            if offer_list.count > 0 {
                for i in 0...offer_list.count - 1 {
                    var offer = offer_list[i]
                    offer["cell"] = "offer_cell"
                    offer["point"] = point
                    self.OFFER_LIST.append(offer)
                }
            }
            
            if show_more {
                let offer_more = [
                    "cell": "offer_more_cell",
                    "point": point
                ] as! [String: Any]
                self.OFFER_LIST.append(offer_more)
            }
            self.collectionView.reloadData()
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: SearchFullViewController?
    
    var OFFER_LIST = Array<[String: Any]>()
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.OFFER_LIST.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 100, height: 190)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let row = self.OFFER_LIST[indexPath.row]
        
        let cell = self.collectionView.dequeueReusableCell(
            withReuseIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        DispatchQueue.main.async(execute: {
            
            switch row["cell"] as! String {
            case "offer_cell":
                (cell as! SearchFullOfferCell).refreshField(
                    field: self.OFFER_LIST[indexPath.row],
                    index: indexPath.row,
                    vc: self.vc!
                )
                break
            case "offer_more_cell":
                (cell as! SearchFullOfferMoreCell).refreshField(
                    field: self.OFFER_LIST[indexPath.row],
                    index: indexPath.row,
                    vc: self.vc!
                )
                break
            default:
                break
            }
        })
        
        return cell
    }
}

class SearchFullViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SearchFullVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = POINT_LIST_CNT
    
    var current_default_delivery_address = [String: Any]()
    
    var can_refresh = true
    var current_hint = ""
    
    @IBOutlet weak var hintNameLabel: UILabel!
    @IBOutlet weak var resultLabel: UILabel!
    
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
            
            self.hintNameLabel.text = self.current_hint
            
            // Обновление списка
            if #available(iOS 10.0, *) {
                self.table_view.refreshControl = self.refresh_control
            } else {
                self.table_view.addSubview(self.refresh_control)
            }
            self.refresh_control.tintColor = COLOR_APP_PURPLE
            self.refresh_control.addTarget(self, action: #selector(self.refreshTable), for: .valueChanged)
            
            
            self.refreshPointList(clear: true)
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
        //APP_IMAGE_CACHE.removeAllObjects()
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.resultLabel.text = String(self.total_count) + " " + setLocale(name: "RESULT")
    }
    
    func refreshPointList(clear: Bool) {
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
        
        let geo = Geo()
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
        
        var params = [String: Any]()
        params["query"] = self.current_hint
        params["city_id"] = self.current_default_delivery_address["city_id"]
        params["lat"] = self.current_default_delivery_address["lat"]
        params["lng"] = self.current_default_delivery_address["lng"]
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        
        let search = Search()
        search.getSearchFullListFromServer(
            activity: self,
            params: params,
            success: { point_data in
                
                let point_list = point_data["items"] as! Array<[String: Any]>
                
                self.total_count = point_data["total_count"] as! Int
                self.page_count = point_data["page_count"] as! Int
                self.page_current = point_data["page_current"] as! Int
                self.page_size = point_data["page_size"] as! Int
                
                DispatchQueue.main.async(execute: {
                    self.resultLabel.text = String(self.total_count) + " " + setLocale(name: "RESULT")
                })
                
                if self.total_count == 0 {
                    let nothing_row = [
                        "cell": "nothing_cell"
                    ] as! [String: Any]
                    self.LIST.append(nothing_row)
                    
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                    })
                    
                    return
                }
                
                if point_list.count > 0 {
                    for i in 0...point_list.count - 1 {
                        var point_row = point_list[i]
                        point_row["cell"] = "point_cell"
                        self.LIST.append(point_row)
                        
                        // Проверяем количество товаров в заведении
                        if (point_list[i]["offers"] as! Array<[String: Any]>).count > 0 {
                            
                            var offer_list_row = point_list[i]
                            offer_list_row["cell"] = "offer_list_cell"
                            self.LIST.append(offer_list_row)
                        }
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
        
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        switch row["cell"] as! String {
        case "nothing_cell":
            (cell as! SearchFullNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_cell":
            (cell as! SearchFullPointCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "offer_list_cell":
            (cell as! SearchFullOfferListCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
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
                self.refreshPointList(clear: false)
            }
        }
    }
    
    @objc private func refreshTable(_ sender: Any) {
        self.refreshPointList(clear: true)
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
