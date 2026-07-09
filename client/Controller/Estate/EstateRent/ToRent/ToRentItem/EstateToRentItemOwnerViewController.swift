//
//  EstateToRentItemOwnerViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 31.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateToRentItemOwnerOwnerCell: UITableViewCell {
    @IBOutlet weak var ownerLabel: UILabel!
    @IBOutlet weak var estateCountLabel: UILabel!
    
    @IBOutlet weak var noRatingLabel: UILabel!
    @IBOutlet weak var ratingStarsView: UIView!
    @IBOutlet weak var ratingStar1: UIImageView!
    @IBOutlet weak var ratingStar2: UIImageView!
    @IBOutlet weak var ratingStar3: UIImageView!
    @IBOutlet weak var ratingStar4: UIImageView!
    @IBOutlet weak var ratingStar5: UIImageView!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemOwnerViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        let owner = self.field!
        
        DispatchQueue.main.async(execute: {
            // Владелец
            self.ownerLabel.text = owner["name"] as? String
            
            // Количество объявлений
            var ads_count = setEstateLocale(name: "ADS_COUNT")
            ads_count = ads_count.replacingOccurrences(of: "{number}", with: String(owner["estate_count"] as! Int))
            self.estateCountLabel.text = ads_count
            
            // Средняя оценка (Нет оценки)
            let rating = owner["rating"] as! Double
            self.noRatingLabel.text = ""
            self.noRatingLabel.isHidden = true
            self.ratingStar1.image = UIImage(named: "star_grey.png")
            self.ratingStar2.image = UIImage(named: "star_grey.png")
            self.ratingStar3.image = UIImage(named: "star_grey.png")
            self.ratingStar4.image = UIImage(named: "star_grey.png")
            self.ratingStar5.image = UIImage(named: "star_grey.png")
            self.ratingStarsView.isHidden = false
            if rating == 0.0 {
                self.noRatingLabel.text = setEstateLocale(name: "NO_RATING")
                self.noRatingLabel.isHidden = false
                self.ratingStarsView.isHidden = true
            } else if rating <= 1.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_grey.png")
                self.ratingStar3.image = UIImage(named: "star_grey.png")
                self.ratingStar4.image = UIImage(named: "star_grey.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 2.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_grey.png")
                self.ratingStar4.image = UIImage(named: "star_grey.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 3.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_yellow.png")
                self.ratingStar4.image = UIImage(named: "star_grey.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 4.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_yellow.png")
                self.ratingStar4.image = UIImage(named: "star_yellow.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 5.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_yellow.png")
                self.ratingStar4.image = UIImage(named: "star_yellow.png")
                self.ratingStar5.image = UIImage(named: "star_yellow.png")
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemOwnerViewController?
}

class EstateToRentItemOwnerItemCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var verifiedBackView: RoundedUIView!
    @IBOutlet weak var verifiedLabel: UILabel!
    @IBOutlet weak var premiumImageView: UIImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var propertiesLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    
    @IBOutlet weak var openToRentItemButton: MKButton!
    @IBAction func openToRentItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(openToRentItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentItemVC") as? EstateToRentItemViewController
                vc!.item_id = self.field!["id"] as? Int
                self.vc!.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    
    @IBOutlet weak var favoriteImageView: UIImageView!
    @IBOutlet weak var setFavoriteButton: MKButton!
    @IBAction func setFavoriteButton_Click(_ sender: Any) {
        GloVar.shared.delay(setFavoriteButton.rippleDuration) {
            let favorite = FavoriteEstate()
            let favorite_list = favorite.getSavedFavoriteList()
            
            var in_favorite = false
            var in_favorite_index = -1
            if favorite_list.count > 0 {
                for i in 0...favorite_list.count - 1 {
                    if (
                        favorite_list[i]["id"] as! Int == self.field!["id"] as! Int &&
                        favorite_list[i]["country_id"] as! Int == self.field!["country_id"] as! Int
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
                    self.favoriteImageView.image = UIImage(named: "icon_favorite_unactive.png")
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
                    self.favoriteImageView.image = UIImage(named: "icon_favorite_active.png")
                })
            }
            favorite.saveFavoriteList(favorite_list: new_favorite_list)
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemOwnerViewController) {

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
            
            // Проверено
            self.verifiedLabel.text = setEstateLocale(name: "CHECKED")
            if self.field!["verified"] as! Bool {
                self.verifiedBackView.isHidden = false
            } else {
                self.verifiedBackView.isHidden = true
            }
            
            // Премиум
            if self.field!["premium"] as! Bool {
                self.premiumImageView.isHidden = false
            } else {
                self.premiumImageView.isHidden = true
            }
            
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
            
            // Избранные
            if self.field!["favorite"] as! Bool {
                self.favoriteImageView.image = UIImage(named: "icon_favorite_active")
            } else {
                self.favoriteImageView.image = UIImage(named: "icon_favorite_unactive")
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemOwnerViewController?
}

class EstateToRentItemOwnerViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentItemOwnerVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = TO_RENT_LIST_CNT
    
    var item_id: Int?
    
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
        
        DispatchQueue.main.async(execute: {
            self.refreshList(clear: true)
        })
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {

    }

    func refreshList(clear: Bool) {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.total_count = 0
            self.page_count = 0
            self.page_current = 1
            self.page_size = TO_RENT_LIST_CNT
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
        var json_request = [String: Any]()
        json_request["page_size"] = self.page_size
        json_request["page"] = self.page_current
        
        let estate = Estate()
        estate.getToRentItemOwnerFromServer(
            activity: self,
            id: String(self.item_id!),
            params: json_request,
            success: { estate_data in
                DispatchQueue.main.async(execute: {
                    // Владелец
                    var owner_cell = estate_data["owner"] as! [String: Any]
                    owner_cell["cell"] = "owner_cell"
                    owner_cell["height"] = CGFloat(0)
                    self.LIST.append(owner_cell)
                    
                    // Объявления
                    let estate_list = estate_data["items"] as! Array<[String: Any]>
                    
                    self.total_count = estate_data["total_count"] as! Int
                    self.page_count = estate_data["page_count"] as! Int
                    self.page_current = estate_data["page_current"] as! Int
                    self.page_size = estate_data["page_size"] as! Int
                    
                    let favorite = FavoriteEstate()
                    let favorite_list = favorite.getSavedFavoriteList()
                    
                    if estate_list.count > 0 {
                        var estate_list_with_favorite = estate_list
                        if favorite_list.count > 0 {
                            for i in 0...estate_list_with_favorite.count - 1 {
                                for j in 0...favorite_list.count - 1 {
                                    estate_list_with_favorite[i]["cell"] = "item_cell"
                                    estate_list_with_favorite[i]["height"] = CGFloat(0)
                                    estate_list_with_favorite[i]["favorite"] = false
                                    if estate_list_with_favorite[i]["id"] as! Int == favorite_list[j]["id"] as! Int {
                                        estate_list_with_favorite[i]["favorite"] = true
                                        break
                                    }
                                }
                                self.LIST.append(estate_list_with_favorite[i])
                            }
                        } else {
                            for i in 0...estate_list_with_favorite.count - 1 {
                                estate_list_with_favorite[i]["cell"] = "item_cell"
                                estate_list_with_favorite[i]["height"] = CGFloat(0)
                                estate_list_with_favorite[i]["favorite"] = false
                                self.LIST.append(estate_list_with_favorite[i])
                            }
                        }
                    }
                    
                    ProgressHUD.dismiss()
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.can_refresh = true
                    })
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                })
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
        case "owner_cell":
            (cell as! EstateToRentItemOwnerOwnerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "item_cell":
            (cell as! EstateToRentItemOwnerItemCell).refreshField(field: row, index: indexPath.row, vc: self)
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
