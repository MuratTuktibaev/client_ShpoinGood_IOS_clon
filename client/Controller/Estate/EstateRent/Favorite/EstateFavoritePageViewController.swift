//
//  EstateFavoritePageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateFavoriteCell: UITableViewCell {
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
            self.vc!.refreshPage()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateFavoritePageViewController) {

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
    weak var vc: EstateFavoritePageViewController?

}

class EstateFavoritePageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateFavoritePageVC"
    
    var IS_SHOWN = false
    
    var favoriteEmptyVC: FavoriteEmptyViewController?
    
    @IBOutlet weak var headerLabel: UILabel!
    
    var current_country = [String: Any]()
    var saved_favorite_list = Array<[String: Any]>()
    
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
        
        let country = CountryEstate()
        self.current_country = country.getCurrentCountry()
        let favorite = FavoriteEstate()
        self.saved_favorite_list = favorite.getSavedFavoriteList()
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_ESTATE_FAVORITE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_ESTATE_FAVORITE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_estate_main_from_booking = false
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.view.frame = GloVar.shared.main_frame!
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
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "FAVORITES")
        })
    }

    func refreshPage() {
        ProgressHUD.show()
        
        // Ищем все избранные заведения этого города и страны
        var ids = Array<Int>()
        let favorite = FavoriteEstate()
        self.saved_favorite_list = favorite.getSavedFavoriteList()
        if self.saved_favorite_list.count > 0 {
            for i in 0...self.saved_favorite_list.count - 1 {
                if (
                    self.current_country["id"] as! Int == self.saved_favorite_list[i]["country_id"] as! Int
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
            let estate = Estate()
            var params = [String: Any]()
            params["page_size"] = ids.count
            params["page"] = 1
            params["ids"] = ids
            estate.getToRentListFromServer(
                activity: self,
                params: params,
                success: { to_rent_data in
                    
                    let favorite_list = to_rent_data["items"] as! Array<[String: Any]>
                    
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
                            item["cell"] = "to_rent_cell"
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
        
        (cell as! EstateFavoriteCell).refreshField(field: row, index: indexPath.row, vc: self)
        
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

