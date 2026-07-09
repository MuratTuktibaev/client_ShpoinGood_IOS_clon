//
//  PointOneLevelCouponViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import InfiniteScrolling
import BonsaiController

class PointOneLevelCouponMinCostDeliveryCell: UITableViewCell {
    @IBOutlet weak var minCostView: RoundedUIView!
    @IBOutlet weak var minCostHeaderLabel: UILabel!
    @IBOutlet weak var minCostValueLabel: UILabel!
    @IBOutlet weak var deliveryView: RoundedUIView!
    @IBOutlet weak var deliveryHeaderLabel: UILabel!
    @IBOutlet weak var deliveryValueLabel: UILabel!
    @IBOutlet weak var timeView: RoundedUIView!
    @IBOutlet weak var timeHeaderLabel: UILabel!
    @IBOutlet weak var timeValueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.minCostHeaderLabel.text = setLocale(name: "ORDER_FROM")
            self.deliveryHeaderLabel.text = setLocale(name: "DELIVERY")
            self.timeHeaderLabel.text = setLocale(name: "TIME_LABEL")
            
            // Минимальная стоимость доставки
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let min_cost = String(format: "%g", self.vc!.current_point!["min_cost"] as! Double)
            let min_cost_text = min_cost + symbol
            self.minCostValueLabel.text = min_cost_text
            
            // Доставка
            if self.vc!.current_point!["has_delivery"] as! Bool {
                if self.vc!.current_point!["zone_status"] as! String == "out" {
                    self.deliveryValueLabel.text = setLocale(name: "DELIVERY_OUT")
                } else {
                    if let delivery_cost_label = Int(self.vc!.current_point!["delivery_cost_label"] as? String ?? "0") {
                        if delivery_cost_label == 0 {
                            self.deliveryValueLabel.text = setLocale(name: "FREE")
                        } else {
                            let delivery_cost = String(delivery_cost_label)
                            self.deliveryValueLabel.text = delivery_cost + symbol
                        }
                    } else {
                        if self.vc!.current_point!["delivery_cost"] as! Double == 0.0 {
                            self.deliveryValueLabel.text = setLocale(name: "FREE")
                        } else {
                            let delivery_cost = String(self.vc!.current_point!["delivery_cost"] as! Double)
                            self.deliveryValueLabel.text = delivery_cost + symbol
                        }
                    }
                }
            } else {
                self.deliveryValueLabel.text = setLocale(name: "NO_DELIVERY")
            }
            
            // Время доставки
            if self.vc!.current_point!["has_delivery"] as! Bool {
                let time_min = Int(self.vc!.current_point!["delivery_time_min"] as! String)
                let time_max = Int(self.vc!.current_point!["delivery_time_max"] as! String)
                let delivery = Int((time_min! + time_max!) / 2)
                let delivery_text = "~" + String(delivery) + " мин"
                self.timeValueLabel.text = delivery_text
                
                self.timeView.isHidden = false
            } else {
                self.timeView.isHidden = true
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointOneLevelCouponViewController?
}

class PointOneLevelCouponCloseCell: UITableViewCell {
    @IBOutlet weak var pointCloseLabel: UILabel!
    
    func refreshField() {
        DispatchQueue.main.async(execute: {
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED")
        })
    }
}

class PointOneLevelCouponBannerItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.bannerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var bannerImage: DownloadableImageView!
    @IBOutlet weak var bannerButton: MKButton!
    @IBAction func bannerButton_Click(_ sender: Any) {
        GloVar.shared.delay(bannerButton.rippleDuration) {
            // Заглушка
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        DispatchQueue.main.async(execute: {
            self.bannerImage.layer.cornerRadius = 12
            self.bannerImage.layer.masksToBounds = true
            
            self.index = index
            self.field = field
            self.vc = vc
            
            self.prepareForReuse()
            let frame = CGRect(x: 10, y: 0, width: 280, height: 140)
            self.bannerImage.downloadToCollectionView(
                at: self,
                urlStr: self.vc!.BANNER_LIST[self.index]["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_banner.png",
                image_frame: frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOneLevelCouponViewController?
}
class PointOneLevelCouponBannerCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        DispatchQueue.main.async(execute: {
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
            }
            
            self.field = field
            self.index = index
            self.vc = vc
            
            self.banner_page_current = 1
            
            self.banner_total_count = field["total_count"] as! Int
            self.banner_page_count = field["page_count"] as! Int
            self.banner_page_current = field["page_current"] as! Int
            self.banner_page_size = field["page_size"] as! Int
            
            self.collectionView.reloadData()
        })
    }
    
    var banner_total_count = 0
    var banner_page_count = 0
    var banner_page_current = 1
    var banner_page_size = BANNER_LIST_CNT
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointOneLevelCouponViewController?
    
    var can_refresh = true
    
    func refreshBanner() {
        self.can_refresh = false
        
        let banner = Banner()
        var params = [String: Any]()
        params["city_id"] = self.vc!.current_default_delivery_address["city_id"] as Any
        params["type"] = ""
        params["point_id"] = self.vc!.current_point!["id"] as! String
        params["page"] = self.banner_page_current
        params["page_size"] = self.banner_page_size
        banner.getBannerListFromServer(
            activity: self.vc!,
            params: params,
            success: { banner_data in
                DispatchQueue.main.async(execute: {
                    let banner_list = banner_data["items"] as! Array<[String: Any]>
                    
                    if banner_list.count > 0 {
                        for i in 0...banner_list.count - 1 {
                            
                            let item = banner_list[i]
                            self.vc!.BANNER_LIST.append(item)
                            
                            let indexPath = IndexPath(row: self.vc!.BANNER_LIST.count - 1, section: 0)
                            self.collectionView.performBatchUpdates({
                                self.collectionView.insertItems(at: [indexPath])
                            }, completion: { result in
                                self.collectionView.reloadItems(at: [indexPath])
                            }
                            )
                        }
                    }
                    self.can_refresh = true
                })
            },
            error: { error in
                self.vc?.showErrorAlert(error: error)
                self.can_refresh = true
            }
        )
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.vc!.BANNER_LIST.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 320, height: 140)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "banner_item_cell", for: indexPath) as! PointOneLevelCouponBannerItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                field: self.vc!.BANNER_LIST[indexPath.row],
                index: indexPath.row,
                vc: self.vc!
            )
        })
        
        return cell
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }
        let currentOffset = self.collectionView.contentOffset.x
        let maximumOffset = self.collectionView.contentSize.width - self.collectionView.frame.size.width
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.collectionView.contentOffset.x > 0 {
            if self.banner_page_current < self.banner_page_count {
                self.banner_page_current = self.banner_page_current + 1
                DispatchQueue.main.async(execute: {
                    self.refreshBanner()
                })
            }
        }
    }
}

class PointOneLevelCouponTitleCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        self.index = index
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOneLevelCouponViewController?
}

class PointOneLevelCouponDescCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        self.index = index
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOneLevelCouponViewController?
}

class PointOneLevelCouponViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointOneLevelCouponVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerlabel: UILabel!
    
    var current_default_delivery_address = [String: Any]()
    
    var point_id: Int!
    var current_point: [String: Any]?
    
    var current_coupon: [String: Any]?
    
    var can_refresh = true
    
    var point_in_basket = false
    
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
            
            // Обновление списка
            if #available(iOS 10.0, *) {
                self.table_view.refreshControl = self.refresh_control
            } else {
                self.table_view.addSubview(self.refresh_control)
            }
            self.refresh_control.tintColor = COLOR_APP_PURPLE
            self.refresh_control.addTarget(self, action: #selector(self.refreshTable), for: .valueChanged)
            
            self.basketButton.setTitle(setLocale(name: "BUY_COUPON"), for: .normal)
            self.basketButtonMinusImage.isHidden = true
            self.basketButtonMinus.isHidden = true
            self.basketButtonPlusImage.isHidden = true
            self.basketButtonPlus.isHidden = true
            
            self.basketButtonFloatButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.basketButtonFloatButton.layer.borderWidth = 0.5
            self.basketButtonFloatButton.setTitle(setLocale(name: "GO"), for: .normal)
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
        
        DispatchQueue.main.async(execute: {
            self.IS_SHOWN = true
            GloVar.shared.FOREGROUND_VC = self
            
            self.basketButtonLeftConstraint.constant = 20
            self.basketButtonFloatView.isHidden = true
            let order = Order()
            self.point_in_basket = order.pointInBasket(point_id: self.point_id)
            if self.point_in_basket {
                self.basketButtonLeftConstraint.constant = 170
                self.basketButtonFloatView.isHidden = false
            }
            
            self.refresh_control.beginRefreshing()
            self.refreshPoint()
        })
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
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }
        
        self.refresh_control.beginRefreshing()
        self.refreshPoint()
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
    
    @IBOutlet weak var basketButtonLeftConstraint: NSLayoutConstraint!
    @IBOutlet weak var basketButtonFloatView: UIView!
    @IBOutlet weak var basketButtonFloatButton: MKButton!
    @IBAction func basketButtonFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketButtonFloatButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "BasketPageVC") as! BasketPageViewController
                vc.is_float = true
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
    
    @IBOutlet weak var basketFloatView: UIView!
    @IBOutlet weak var basketFloatButton: MKButton!
    @IBAction func basketFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketFloatButton.rippleDuration) {
            if let currentPoint = self.current_point, let shareLink = currentPoint["share_link"] as? String {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self.present(activity, animated: true, completion: nil)
            }
        }
        //        GloVar.shared.delay(basketFloatButton.rippleDuration) {
        //            DispatchQueue.main.async(execute: {
        //                let vc = self.storyboard?.instantiateViewController(withIdentifier: "BasketPageVC") as! BasketPageViewController
        //                vc.is_float = true
        //                self.present(
        //                    vc,
        //                    animated: true,
        //                    completion: {
        //                        ProgressHUD.dismiss()
        //                    }
        //                )
        //            })
        //        }
    }
    
    @IBOutlet weak var showPointInfoButton: MKButton!
    @IBAction func showPointInfoButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.current_point == nil {
                    return
                }
                
                GloVar.shared.current_bottom_sheet_height = 420
                
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetPointInfoVC") as! BottomSheetPointInfoViewController
                smallVC.parentVC = self
                smallVC.current_point = self.current_point
                smallVC.transitioningDelegate = self
                smallVC.modalPresentationStyle = .custom
                self.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        //if segue.destination is BottomSheetCountryListViewController {
        segue.destination.transitioningDelegate = self
        segue.destination.modalPresentationStyle = .custom
        //}
    }
    
    @IBOutlet weak var basketButton: MKButton!
    @IBAction func basketButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketButton.rippleDuration) {
            if self.current_coupon == nil {
                return
            }
            
            if (
                self.current_point!["has_delivery"] as! Bool &&
                self.current_point!["zone_status"] as! String == "out"
            ) {
                self.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            
            
            let order = Order()
            let recommendations_type = self.current_coupon!["recommendations_type"] as? String ?? "add"
            let needToReplace = (recommendations_type != "add")
            

            
            if let recommendations = self.current_coupon!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                let recVC = BottomSheetRecommendationsVC(recommendations)
                recVC.addNewProduct = { [weak self] product in
                    guard let self = self else { return }
                    order.addItemToBasket(
                        activity: self,
                        point: self.current_point!,
                        offer: self.current_coupon!) { _ in
                        }
                }
                
                recVC.noThanks = { [weak self] in
                    guard let self = self else { return }
                    
                    if needToReplace {
                        order.addItemToBasket(
                            activity: self,
                            point: self.current_point!,
                            offer: self.current_coupon!) { button_text in
                                self.basketButton.setTitle(button_text, for: .normal)
                                
                                
                                
                                if button_text == setLocale(name: "BUY_COUPON") {
                                    self.basketButtonMinus.isHidden = true
                                    self.basketButtonPlus.isHidden = true
                                    self.basketButtonMinusImage.isHidden = true
                                    self.basketButtonPlusImage.isHidden = true
                                } else {
                                    self.basketButtonMinus.isHidden = false
                                    self.basketButtonPlus.isHidden = false
                                    self.basketButtonMinusImage.isHidden = false
                                    self.basketButtonPlusImage.isHidden = false
                                }
                                
                                self.basketFloatView.isHidden = true
                                self.basketButtonLeftConstraint.constant = 20
                                self.basketButtonFloatView.isHidden = true
                                self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                                if self.point_in_basket {
                                    self.basketFloatView.isHidden = false
                                    self.basketButtonLeftConstraint.constant = 170
                                    self.basketButtonFloatView.isHidden = false
                                }
                            }
                    }
                }
                
                if !needToReplace {
                    
                    order.addItemToBasket(
                        activity: self,
                        point: self.current_point!,
                        offer: self.current_coupon!) { button_text in
                            self.basketButton.setTitle(button_text, for: .normal)
                            
                            
                            
                            if button_text == setLocale(name: "BUY_COUPON") {
                                self.basketButtonMinus.isHidden = true
                                self.basketButtonPlus.isHidden = true
                                self.basketButtonMinusImage.isHidden = true
                                self.basketButtonPlusImage.isHidden = true
                            } else {
                                self.basketButtonMinus.isHidden = false
                                self.basketButtonPlus.isHidden = false
                                self.basketButtonMinusImage.isHidden = false
                                self.basketButtonPlusImage.isHidden = false
                            }
                            
                            self.basketFloatView.isHidden = true
                            self.basketButtonLeftConstraint.constant = 20
                            self.basketButtonFloatView.isHidden = true
                            self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                            if self.point_in_basket {
                                self.basketFloatView.isHidden = false
                                self.basketButtonLeftConstraint.constant = 170
                                self.basketButtonFloatView.isHidden = false
                            }
                        }
                }
                
                self.presentPanModal(recVC)
            } else {
                
                order.addItemToBasket(
                    activity: self,
                    point: self.current_point!,
                    offer: self.current_coupon!) { button_text in
                        self.basketButton.setTitle(button_text, for: .normal)
                        
                        
                        
                        if button_text == setLocale(name: "BUY_COUPON") {
                            self.basketButtonMinus.isHidden = true
                            self.basketButtonPlus.isHidden = true
                            self.basketButtonMinusImage.isHidden = true
                            self.basketButtonPlusImage.isHidden = true
                        } else {
                            self.basketButtonMinus.isHidden = false
                            self.basketButtonPlus.isHidden = false
                            self.basketButtonMinusImage.isHidden = false
                            self.basketButtonPlusImage.isHidden = false
                        }
                        
                        self.basketFloatView.isHidden = true
                        self.basketButtonLeftConstraint.constant = 20
                        self.basketButtonFloatView.isHidden = true
                        self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                        if self.point_in_basket {
                            self.basketFloatView.isHidden = false
                            self.basketButtonLeftConstraint.constant = 170
                            self.basketButtonFloatView.isHidden = false
                        }
                    }
            }
        }
    }
    @IBOutlet weak var basketButtonMinusImage: UIImageView!
    @IBOutlet weak var basketButtonMinus: MKButton!
    @IBAction func basketButtonMinus_Click(_ sender: Any) {
        GloVar.shared.delay(basketButtonMinus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.current_coupon == nil {
                    return
                }
                
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self,
                    point: self.current_point!,
                    offer: self.current_coupon!
                )
                self.basketButton.setTitle(button_text, for: .normal)
                if button_text == setLocale(name: "BUY_COUPON") {
                    self.basketButtonMinus.isHidden = true
                    self.basketButtonPlus.isHidden = true
                    self.basketButtonMinusImage.isHidden = true
                    self.basketButtonPlusImage.isHidden = true
                }
                
                self.basketFloatView.isHidden = true
                self.basketButtonLeftConstraint.constant = 20
                self.basketButtonFloatView.isHidden = true
                self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                if self.point_in_basket {
                    self.basketFloatView.isHidden = false
                    self.basketButtonLeftConstraint.constant = 170
                    self.basketButtonFloatView.isHidden = false
                }
            })
        }
    }
    @IBOutlet weak var basketButtonPlusImage: UIImageView!
    @IBOutlet weak var basketButtonPlus: MKButton!
    @IBAction func basketButtonPlus_Click(_ sender: Any) {
        GloVar.shared.delay(basketButtonPlus.rippleDuration) {
            if self.current_coupon == nil {
                return
            }
            
            let order = Order()
            order.addItemToBasket(
                activity: self,
                point: self.current_point!,
                offer: self.current_coupon!) { button_text in
                    self.basketButton.setTitle(button_text, for: .normal)
                    
                    self.basketButtonLeftConstraint.constant = 20
                    self.basketButtonFloatView.isHidden = true
                    self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                    if self.point_in_basket {
                        self.basketButtonLeftConstraint.constant = 170
                        self.basketButtonFloatView.isHidden = false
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
        
    }
    
    func refreshPoint() {
        self.can_refresh = false
        
        self.refreshAddress()
        
        let point = Point()
        var params = [String: Any]()
        params["lat"] = self.current_default_delivery_address["lat"]
        params["lng"] = self.current_default_delivery_address["lng"]
        point.getPointItemFromServer(
            activity: self,
            id: String(point_id),
            params: params as Any,
            success: {point_data in
                self.current_point = point_data
                DispatchQueue.main.async(execute: {
                    self.headerlabel.text = self.current_point!["name"] as? String
                    
                    DispatchQueue.main.async {
                        self.basketFloatView.isHidden = !((point_data["share_link"] as? String ?? "") != "")
                    }
                    
                    self.refreshAll()
                    
//                    // AppMetrica - Отправка показа заведения
//                    let point_param = self.current_point!
//                    let offer_param = [String: Any]()
//                    let order_param = [String: Any]()
//                    GloVar.shared.sendAppMetrica(
//                        activity: self,
//                        event_name: "Show point",
//                        point: point_param,
//                        offer: offer_param,
//                        order: order_param
//                    )
//                    // Facebook - Отправка показа заведения
//                    GloVar.shared.sendFacebook(
//                        activity: self,
//                        event_name: "Show point",
//                        point: point_param,
//                        offer: offer_param,
//                        order: order_param
//                    )
                    
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshAll() {
        self.LIST = Array<[String: Any]>()
        self.BANNER_LIST = Array<[String: Any]>()
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
        //APP_IMAGE_CACHE.removeAllObjects()
        
        // Минимальная стоимость заказа и доставка
        let point_min_cost_delivery_cell = [
            "cell": "point_min_cost_delivery_cell",
            "height": CGFloat(0)
        ] as! [String: Any]
        self.LIST.append(point_min_cost_delivery_cell)
        
        // Открыто/закрыто
        if self.current_point!["working_status"] as! String != "open" {
            let point_close_row = [
                "cell": "point_close_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(point_close_row)
        }
        
        self.loadBanner()
    }
    
    func refreshAddress() {
        let geo = Geo()
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
    }
    
    func loadBanner() {
        // Начальная загрузка баннеров
        let banner = Banner()
        var params = [String: Any]()
        params["city_id"] = self.current_default_delivery_address["city_id"] as Any
        params["type"] = ""
        params["point_id"] = self.current_point!["id"] as! Int
        params["page"] = 1
        params["page_size"] = BANNER_LIST_CNT
        banner.getBannerListFromServer(
            activity: self,
            params: params,
            success: { banner_data in
                let banner_list = banner_data["items"] as! Array<[String: Any]>
                
                if banner_list.count > 0 {
                    // Баннер
                    let banner_row = [
                        "cell": "banner_cell",
                        "height": CGFloat(0),
                        "total_count": banner_data["total_count"],
                        "page_count": banner_data["page_count"],
                        "page_current": banner_data["page_current"],
                        "page_size": banner_data["page_size"]
                    ] as! [String: Any]
                    self.LIST.append(banner_row)
                    
                    self.BANNER_LIST = banner_list
                }
                
                self.refreshOfferList()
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
    
    func refreshOfferList() {
        if self.can_refresh {
            return
        }
        
        self.can_refresh = false
        
        let offer = Offer()
        var params = [String: Any]()
        params["catalog_id"] = ""
        params["point_id"] = self.current_point!["id"] as! Int
        params["name"] = ""
        params["page"] = 1
        params["page_size"] = OFFER_LIST_CNT
        offer.getOfferListFromServer(
            activity: self,
            params: params,
            success: { offer_data in
                
                let offer_list = offer_data["items"] as! Array<[String: Any]>
                if offer_list.count == 0 {
                    DispatchQueue.main.async(execute: {
                        self.performSegueToReturnBack()
                        return
                    })
                }
                
                self.current_coupon = offer_list[0]
                
                // Заголовок
                //let price = String(format: "%g", self.current_coupon!["price"] as! Double) Мурат поменял формат
                let price = String(format: "%.0f", self.current_coupon!["price"] as! Double)
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                let title_cell = [
                    "cell": "coupon_title_cell",
                    "height": CGFloat(0),
                    "text": setLocale(name: "COUPON_PRICE") + " - " + price + symbol
                ] as! [String: Any]
                self.LIST.append(title_cell)
                
                // Описание
                var desc = ""
                if self.current_coupon!["description"] is NSNull {
                    desc = ""
                } else {
                    desc = self.current_coupon!["description"] as! String
                }
                let desc_cell = [
                    "cell": "coupon_desc_cell",
                    "height": CGFloat(0),
                    "text": desc
                ] as! [String: Any]
                self.LIST.append(desc_cell)
                
                DispatchQueue.main.async(execute: {
                    let order = Order()
                    let count = order.checkOfferInPoint(
                        point_id: self.current_point!["id"] as! Int, offer_id: self.current_coupon!["id"] as! Int)
                    
                    if count > 0 {
                        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                        //let button_text = String(count) + " | " + String(format: "%g", self.current_coupon!["price"] as! Double) + symbol Мурат поменял формат
                        let button_text = String(count) + " | " + String(format: "%.0f", self.current_coupon!["price"] as! Double) + symbol
                        self.basketButton.setTitle(button_text, for: .normal)
                        self.basketButtonMinus.isHidden = false
                        self.basketButtonPlus.isHidden = false
                        self.basketButtonMinusImage.isHidden = false
                        self.basketButtonPlusImage.isHidden = false
                    } else {
                        self.basketButton.setTitle(setLocale(name: "BUY_COUPON"), for: .normal)
                        self.basketButtonMinus.isHidden = true
                        self.basketButtonPlus.isHidden = true
                        self.basketButtonMinusImage.isHidden = true
                        self.basketButtonPlusImage.isHidden = true
                    }
                    
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    var BANNER_LIST = Array<[String: Any]>()
    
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
        case "point_min_cost_delivery_cell":
            (cell as! PointOneLevelCouponMinCostDeliveryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_close_cell":
            (cell as! PointOneLevelCouponCloseCell).refreshField()
            break
        case "banner_cell":
            (cell as! PointOneLevelCouponBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "coupon_title_cell":
            (cell as! PointOneLevelCouponTitleCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "coupon_desc_cell":
            (cell as! PointOneLevelCouponDescCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension PointOneLevelCouponViewController: BonsaiControllerDelegate {
    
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

