//
//  PointListSmallViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 12.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class PointListFilterNothingCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var partnerButton: MKButton!
    @IBAction func partnerButton_Click(_ sender: Any) {
        GloVar.shared.delay(partnerButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Анкета стать партнером (город)
                let vc = BecomePartnerVC()
                vc.modalPresentationStyle = .overFullScreen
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

    func refreshField(field: [String: Any], index: Int, vc: PointListFilterViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "NOTHING_FOUND")
            self.descLabel.text = setLocale(name: "NOTHING_HERE")
            self.partnerButton.setTitle(setLocale(name: "BECOME_PARTNER"), for: .normal)
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointListFilterViewController?
}

class PointListFilterCell: UITableViewCell {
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
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: PointListFilterViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            
            self.pointImage.layer.cornerRadius = 12
            self.pointImage.layer.masksToBounds = true
            
            // Открыто/закрыто
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED")
            if self.field!["working_status"] as! String == "open" {
                self.pointCloseView.isHidden = true
            } else {
                if let from = self.field!["next_working_from"] as? String,
                let to = self.field!["next_working_to"] as? String,
                let nextDay = self.field!["next_working_day"] as? String {
                    self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED") + "\n" + nextDay + " " + setLocale(name: "RENT_FROM") + " " + from + " " + setLocale(name: "RENT_TO") + " " + to
                }
                self.pointCloseView.isHidden = false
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
            
            // Наименование
            self.nameLabel.text = self.field!["name"] as? String
            
            // Доставка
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
                            let delivery_text = "~" + String(delivery) + " мин"
                            self.deliveryTimeLabel.text = delivery_text
                            
                            /*
                            var delivery_text = setLocale(name: "DELIVERY_TIME")
                            delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: self.field!["delivery_time_min"] as! String)
                            delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: self.field!["delivery_time_max"] as! String)
                            self.deliveryTimeLabel.text = delivery_text
                            */
                        }
                    }
                } else {
                    self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
                }
            } else {
                self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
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
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointListFilterViewController?
}

class PointListFilterViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointListFilterVC"
    
    var IS_SHOWN = false
    
    var current_tag: [String: Any]?
    var current_section: [String: Any]?
    
    var sort_list: Array<[String: Any]>?
    var current_sort: [String: Any]?
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = POINT_LIST_CNT
    
    var current_default_delivery_address = [String: Any]()

    @IBOutlet weak var tagNameLabel: UILabel!
    @IBOutlet weak var sectionNameLabel: UILabel!
    @IBOutlet weak var sortLabel: UILabel!
    @IBOutlet weak var resultLabel: UILabel!
    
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
            
            if self.current_tag == nil {
                self.tagNameLabel.text = setLocale(name: "ALL_TAGS")
            } else {
                self.tagNameLabel.text = self.current_tag!["name"] as? String
            }
            self.sectionNameLabel.text = self.current_section!["name"] as? String
            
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

    @IBOutlet weak var sortButton: MKButton!
    @IBAction func sortButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.showSortBottomSheet()
        }
    }
    
    func showSortBottomSheet() {
        DispatchQueue.main.async(execute: {
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetSortListVC") as! BottomSheetSortListViewController
            smallVC.parentVC = self
            smallVC.sort_list = self.sort_list
            smallVC.current_sort = self.current_sort
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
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
        self.sort_list = Array<[String: Any]>()

        let sort_popular = [
            "id": "popular",
            "name": setLocale(name: "SORT_POPULAR")
        ] as! [String: Any]
        self.sort_list?.append(sort_popular)
        let sort_new = [
            "id": "new",
            "name": setLocale(name: "SORT_NEW")
        ] as! [String: Any]
        self.sort_list?.append(sort_new)
        let sort_rating = [
            "id": "rating",
            "name": setLocale(name: "SORT_RATING")
        ] as! [String: Any]
        self.sort_list?.append(sort_rating)
        
        if self.current_sort == nil {
            self.current_sort = sort_popular
        } else {
            for i in 0...sort_list!.count - 1 {
                if self.current_sort!["id"] as! String == self.sort_list![i]["id"] as! String {
                   
                    self.current_sort = self.sort_list![i]
                }
            }
        }

        self.sortLabel.text = self.current_sort!["name"] as? String
        
        self.resultLabel.text = setLocale(name: "RESULT") + ": " + String(self.total_count)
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
        var tag_id: Any?
        if self.current_tag != nil {
            tag_id = self.current_tag!["id"]
        } else {
            tag_id = ""
        }
        params["tag_id"] = tag_id
        params["section_id"] = self.current_section!["id"]
        params["name"] = ""
        params["sort"] = self.current_sort!["id"]
        params["city_id"] = self.current_default_delivery_address["city_id"]
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        params["lat"] = self.current_default_delivery_address["lat"]
        params["lng"] = self.current_default_delivery_address["lng"]

        let favorite = Favorite()
        let favorite_list = favorite.getSavedFavoriteList()

        let point = Point()
        point.getPointListFromServer(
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
                    var point_list_with_favorite = point_list
                    if favorite_list.count > 0 {
                        for i in 0...point_list_with_favorite.count - 1 {
                            for j in 0...favorite_list.count - 1 {
                                point_list_with_favorite[i]["cell"] = "point_cell"
                                point_list_with_favorite[i]["favorite"] = false
                                if point_list_with_favorite[i]["id"] as! Int == favorite_list[j]["id"] as! Int {
                                    point_list_with_favorite[i]["favorite"] = true
                                    break
                                }
                            }
                            self.LIST.append(point_list_with_favorite[i])
                        }
                    } else {
                        for i in 0...point_list_with_favorite.count - 1 {
                            point_list_with_favorite[i]["cell"] = "point_cell"
                            point_list_with_favorite[i]["favorite"] = false
                            self.LIST.append(point_list_with_favorite[i])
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
            (cell as! PointListFilterNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_cell":
            (cell as! PointListFilterCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension PointListFilterViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 246 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 246 /* containerViewFrame.height / (4/3) */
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
