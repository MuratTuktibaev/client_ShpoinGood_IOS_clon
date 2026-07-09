//
//  SectionTagsWithPointsViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 09.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SectionTagsWithPointsTagCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var openFilterPointButton: MKButton!
    @IBAction func openFilterPointButton_Click(_ sender: Any) {
        GloVar.shared.delay(openFilterPointButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Окно списка заведений с фильтром
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                vc.current_section = self.vc!.current_section
                vc.current_tag = self.field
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
    
    func refreshField(field: [String: Any], index: Int, vc: SectionTagsWithPointsViewController) {
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = field["name"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SectionTagsWithPointsViewController?
}

class SectionTagsWithPointsTagPointItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.pointImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var pointImage: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    //@IBOutlet weak var deliveryTimeLabel: UILabel!
    @IBOutlet weak var minCostLabel: UILabel!
    @IBOutlet weak var tagsLabel: UILabel!
    @IBOutlet weak var pointCloseView: RoundedUIView!
    @IBOutlet weak var pointButton: MKButton!
    @IBOutlet weak var pointCloseLabel: UILabel!
    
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

    func refreshField(field: [String: Any], vc: SectionTagsWithPointsViewController) {
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            
            self.pointImage.layer.cornerRadius = 12
            self.pointImage.layer.masksToBounds = true
            
            // Открыто/закрыто
            if self.field!["working_status"] as! String == "open" {
                self.pointCloseView.isHidden = true
                self.pointCloseLabel.text = ""
            } else {
                if let from = self.field!["next_working_from"] as? String,
                let to = self.field!["next_working_to"] as? String,
                let nextDay = self.field!["next_working_day"] as? String {
                    self.pointCloseLabel.text = nextDay + " " + setLocale(name: "RENT_FROM") + " " + from + " " + setLocale(name: "RENT_TO") + " " + to
                }
                self.pointCloseView.isHidden = false
            }
            
            // Картинка
            self.prepareForReuse()
            let frame = CGRect(x: 0, y: 0, width: 140, height: 70)
            self.pointImage.downloadToCollectionView(
                at: self,
                urlStr: self.field!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_point.png",
                image_frame: frame
            )
            
            // Наименование
            self.nameLabel.text = self.field!["name"] as? String
            
            /*
            // Доставка
            if self.field!["has_delivery"] as! Bool {
                if self.field!.keys.contains("zone_status") {
                    if self.field!["zone_status"] is NSNull {
                        var delivery_text = setLocale(name: "DELIVERY_TIME")
                        delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: self.field!["delivery_time_min"] as! String)
                        delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: self.field!["delivery_time_max"] as! String)
                        self.deliveryTimeLabel.text = delivery_text
                    } else {
                        if self.field!["zone_status"] as! String == "out" {
                            self.deliveryTimeLabel.text = setLocale(name: "DELIVERY_OUT")
                        } else {
                            var delivery_text = setLocale(name: "DELIVERY_TIME")
                            delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: self.field!["delivery_time_min"] as! String)
                            delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: self.field!["delivery_time_max"] as! String)
                            self.deliveryTimeLabel.text = delivery_text
                        }
                    }
                } else {
                    self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
                }
            } else {
                self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
            }
            */
            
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
    
    var field: [String: Any]?
    weak var vc: SectionTagsWithPointsViewController?
}
class SectionTagsWithPointsTagPointCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var sectionNameLabel: UILabel!
    @IBOutlet weak var sectionButton: MKButton!
    @IBAction func sectionButton_Click(_ sender: Any) {
        GloVar.shared.delay(sectionButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Окно списка заведений с фильтром
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                vc.current_section = self.vc!.current_section
                vc.current_tag = self.field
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

    func refreshField(field: [String: Any], index: Int, vc: SectionTagsWithPointsViewController) {

        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
        }
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.sectionNameLabel.text = self.field!["name"] as? String
            
            self.point_page_current = 1
            
            self.POINT_LIST = field["point_list"] as! Array<[String: Any]>
            self.point_total_count = field["total_count"] as! Int
            self.point_page_count = field["page_count"] as! Int
            self.point_page_current = field["page_current"] as! Int
            self.point_page_size = field["page_size"] as! Int
            
            self.collectionView.reloadData()
        })
    }
    
    var point_total_count = 0
    var point_page_count = 0
    var point_page_current = 1
    var point_page_size = POINT_LIST_CNT
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: SectionTagsWithPointsViewController?
    
    var POINT_LIST = Array<[String: Any]>()
    var can_refresh = true

    func refreshPoint() {
        self.can_refresh = false

        let favorite = Favorite()
        let favorite_list = favorite.getSavedFavoriteList()
        
        let point = Point()
        
        var params = [String: Any]()
        params["tag_id"] = self.field!["id"]
        params["section_id"] = self.vc?.current_section!["id"]
        params["name"] = ""
        params["city_id"] = self.vc!.current_default_delivery_address["city_id"]
        params["page_size"] = self.point_page_size
        params["page"] = self.point_page_current
        params["lat"] = self.vc!.current_default_delivery_address["lat"]
        params["lng"] = self.vc!.current_default_delivery_address["lng"]
        point.getPointListFromServer(
            activity: self.vc!,
            params: params,
            success: { point_data in
                
                DispatchQueue.main.async(execute: {
                    let point_list = point_data["items"] as! Array<[String: Any]>
                    
                    if point_list.count > 0 {
                        var point_list_with_favorite = point_list
                        if favorite_list.count > 0 {
                            for i in 0...favorite_list.count - 1 {
                                for j in 0...point_list_with_favorite.count - 1 {
                                    if favorite_list[i]["id"] as! Int == point_list_with_favorite[j]["id"] as! Int {
                                        
                                        point_list_with_favorite[j]["favorite"] = true
                                    } else {
                                        point_list_with_favorite[j]["favorite"] = false
                                    }
                                }
                            }
                        } else {
                            for i in 0...point_list_with_favorite.count - 1 {
                                point_list_with_favorite[i]["favorite"] = false
                            }
                        }

                        for i in 0...point_list_with_favorite.count - 1 {
                            self.POINT_LIST.append(point_list_with_favorite[i])
                            /*
                            let indexPath = IndexPath(row: self.POINT_LIST.count, section: 0)
                            self.collectionView.performBatchUpdates({
                                    self.collectionView.insertItems(at: [indexPath])
                                }, completion: { result in
                                
                                }
                            )
                            */
                        }
                        self.collectionView.reloadData()
                        self.can_refresh = true
                    }
                })
            },
            error: { error in
                self.vc?.showErrorAlert(error: error)
                self.can_refresh = true
            }
        )
//        //Мурат добавление по недвижимости
//        if  self.vc?.current_section!["id"] as! Int == 7{
//            let estate = Estate()
//            var params2 = [String: Any]()
//            params2["page_size"] = 20
//            params2["page"] = 1
//            //params["ids"] = ids
//            estate.getToRentListFromServer(
//                activity: self.vc!,
//                params: params2,
//                success: { point_data in
//                    
//                    DispatchQueue.main.async(execute: {
//                        let point_list = point_data["items"] as! Array<[String: Any]>
//                        
//                        if point_list.count > 0 {
//                            var point_list_with_favorite = point_list
//                            if favorite_list.count > 0 {
//                                for i in 0...favorite_list.count - 1 {
//                                    for j in 0...point_list_with_favorite.count - 1 {
//                                        if favorite_list[i]["id"] as! Int == point_list_with_favorite[j]["id"] as! Int {
//                                            
//                                            point_list_with_favorite[j]["favorite"] = true
//                                        } else {
//                                            point_list_with_favorite[j]["favorite"] = false
//                                        }
//                                    }
//                                }
//                            } else {
//                                for i in 0...point_list_with_favorite.count - 1 {
//                                    point_list_with_favorite[i]["favorite"] = false
//                                }
//                            }
//                            
//                            for i in 0...point_list_with_favorite.count - 1 {
//                                self.POINT_LIST.append(point_list_with_favorite[i])
//                                /*
//                                 let indexPath = IndexPath(row: self.POINT_LIST.count, section: 0)
//                                 self.collectionView.performBatchUpdates({
//                                 self.collectionView.insertItems(at: [indexPath])
//                                 }, completion: { result in
//                                 
//                                 }
//                                 )
//                                 */
//                            }
//                            self.collectionView.reloadData()
//                            self.can_refresh = true
//                        }
//                    })
//                },
//                error: { error in
//                    self.vc?.showErrorAlert(error: error)
//                    self.can_refresh = true
//                }
//            )
//        }
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.POINT_LIST.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "point_item_cell", for: indexPath) as? SectionTagsWithPointsTagPointItemCell
        
        cell?.refreshField(
            field: self.POINT_LIST[indexPath.row],
            vc: self.vc!
        )

        return cell!

    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }

        let currentOffset = self.collectionView.contentOffset.x
        let maximumOffset = self.collectionView.contentSize.width - self.collectionView.frame.size.width
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.collectionView.contentOffset.x > 0 {
            if self.point_page_current < self.point_page_count {
                self.point_page_current = self.point_page_current + 1
                self.refreshPoint()
            }
        }
    }
}

class SectionTagsWithPointsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SectionTagsWithPointsVC"
    
    var IS_SHOWN = false
    
    var current_default_delivery_address = [String: Any]()
    var current_section: [String: Any]?
    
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
        
        // Устанавливаем надписи элементов
        DispatchQueue.main.async(execute: {
            self.setCurrentText()
            
            // Заголовок
            self.headerLabel.text = self.current_section!["name"] as? String
            
            // Получаем текущий адрес
            let geo = Geo()
            self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
            // Загружаем список тэгов в разделе
            self.getTagFromServer()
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

    }
    
    func getTagFromServer() {
        let tag = Tag()
        var params = [String: Any]()
        params["section_id"] = self.current_section!["id"] as Any
        tag.getTagListFromServer(
            activity: self,
            params: params,
            success: { data in
                self.refreshTagList(data: data)
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )
    }
    
    func refreshTagList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()

        let allTags = [
            "cell": "tag_cell" as Any,
            "height": CGFloat(0) as Any,
            "id": "" as Any,
            "section_id": self.current_section!["id"] as Any,
            "name": setLocale(name: "ALL_TAGS")
        ] as! [String: Any]
        NEW_LIST.append(allTags)
        self.LIST = NEW_LIST
        
        self.loadSectionWithPointList(tag_list: data, index: 0)
        
        /*
        DispatchQueue.main.async(execute: {
            for i in 0...data.count - 1 {
                var tag = data[i]
                tag["cell"] = "tag_cell" as Any
                tag["height"] = CGFloat(0) as Any
                NEW_LIST.append(tag)
            }
            
            self.LIST = NEW_LIST
            self.table_view.reloadData()
        })
        */
    }
    
    func loadSectionWithPointList(tag_list: Array<[String: Any]>, index: Int) {
        
        let favorite = Favorite()
        let favorite_list = favorite.getSavedFavoriteList()
        
        let point = Point()
        
        if tag_list.count > index {
            var params = [String: Any]()
            params["tag_id"] = tag_list[index]["id"]
            params["section_id"] = self.current_section!["id"]
            params["name"] = ""
            params["city_id"] = self.current_default_delivery_address["city_id"]
            params["page_size"] = POINT_LIST_CNT
            params["page"] = 1
            params["lat"] = self.current_default_delivery_address["lat"]
            params["lng"] = self.current_default_delivery_address["lng"]
            point.getPointListFromServer(
                activity: self,
                params: params,
                success: { point_data in
                    
                    let point_list = point_data["items"] as! Array<[String: Any]>
                    
                    if point_list.count > 0 {
                        var point_list_with_favorite = point_list
                        if favorite_list.count > 0 {
                            for i in 0...point_list_with_favorite.count - 1 {
                                for j in 0...favorite_list.count - 1 {
                                    point_list_with_favorite[i]["favorite"] = false
                                    if point_list_with_favorite[i]["id"] as! Int == favorite_list[j]["id"] as! Int {
                                        point_list_with_favorite[i]["favorite"] = true
                                        break
                                    }
                                }
                            }
                        } else {
                            for i in 0...point_list_with_favorite.count - 1 {
                                point_list_with_favorite[i]["favorite"] = false
                            }
                        }

                        let section_with_point_list_row = [
                            "cell": "tag_with_point_cell",
                            "height": CGFloat(0),
                            "id": tag_list[index]["id"],
                            "section_id": self.current_section!["id"],
                            "name": tag_list[index]["name"],
                            "point_list": point_list_with_favorite,
                            "total_count": point_data["total_count"],
                            "page_count": point_data["page_count"],
                            "page_current": point_data["page_current"],
                            "page_size": point_data["page_size"]
                        ] as! [String: Any]
                        self.LIST.append(section_with_point_list_row)
                    } else {
                        /*
                        let tag = [
                            "cell": "tag_cell" as Any,
                            "height": CGFloat(0) as Any,
                            "id": tag_list[index]["id"] as Any,
                            "section_id": self.current_section!["id"] as Any,
                            "name": tag_list[index]["name"] as Any
                        ] as! [String: Any]
                        self.LIST.append(tag)
                        */
                    }
                    
                    self.loadSectionWithPointList(tag_list: tag_list, index: index + 1)
                    
                }, error: { error in
                    self.showErrorAlert(error: error)
                }
            )
            
            //

        } else {

            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
//        //Мурат добавление по недвижимости
//        if  self.current_section!["id"] as! Int == 7 {
//            let estate = Estate()
//            var params2 = [String: Any]()
//            params2["page_size"] = 20
//            params2["page"] = 1
//            //params["ids"] = ids
//            estate.getToRentListFromServer(
//                activity: self,
//                params: params2,
//                success: { point_data in
//                    
//                    let point_list = point_data["items"] as! Array<[String: Any]>
//                    
//                    if point_list.count > 0 {
//                        var point_list_with_favorite = point_list
//                        if favorite_list.count > 0 {
//                            for i in 0...point_list_with_favorite.count - 1 {
//                                for j in 0...favorite_list.count - 1 {
//                                    point_list_with_favorite[i]["favorite"] = false
//                                    if point_list_with_favorite[i]["id"] as! Int == favorite_list[j]["id"] as! Int {
//                                        point_list_with_favorite[i]["favorite"] = true
//                                        break
//                                    }
//                                }
//                            }
//                        } else {
//                            for i in 0...point_list_with_favorite.count - 1 {
//                                point_list_with_favorite[i]["favorite"] = false
//                            }
//                        }
//
//                        let section_with_point_list_row = [
//                            "cell": "tag_with_point_cell",
//                            "height": CGFloat(0),
//                            "id": tag_list[index]["id"],
//                            "section_id": self.current_section!["id"],
//                            "name": tag_list[index]["name"],
//                            "point_list": point_list_with_favorite,
////                            "total_count": point_data["total_count"],
////                            "page_count": point_data["page_count"],
////                            "page_current": point_data["page_current"],
////                            "page_size": point_data["page_size"]
//                        ] as! [String: Any]
//                        self.LIST.append(section_with_point_list_row)
//                
//                    }
//                    
//                    self.loadSectionWithPointList(tag_list: tag_list, index: index + 1)
//                    
//                }, error: { error in
//                    self.showErrorAlert(error: error)
//                }
//            )
//            
//            //
//
//        } else {
//
//            DispatchQueue.main.async(execute: {
//                self.table_view.reloadData()
//            })
//        }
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
        case "tag_cell":
            (cell as! SectionTagsWithPointsTagCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "tag_with_point_cell":
            (cell as! SectionTagsWithPointsTagPointCell).refreshField(field: row, index: indexPath.row, vc: self)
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

