//
//  EstateRentOutItemAnketaAddPhotoViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 14.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemAnketaAddPhotoImageCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: DownloadableImageView!
    
    @IBOutlet weak var removeImageButton: MKButton!
    @IBAction func removeImageButton_Click(_ sender: Any) {
        GloVar.shared.delay(removeImageButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var anketa = Array<[String: Any]>()
                do {
                    anketa = try json_str_to_array(string: GloVar.shared.getPref(key: (self.vc!.parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, def: "[]"))
                } catch {
                    anketa = Array<[String: Any]>()
                }
                
                if anketa.count > 0 {
                    for i in 0...anketa.count - 1 {
                        if anketa[i]["type"] as! String == "images" {
                            var image_items = anketa[i]["items"] as! Array<[String: Any]>
                            if image_items.count > 0 {
                                for j in 0...image_items.count - 1 {
                                    if image_items[j]["id"] as! String == self.field!["id"] as! String {
                                        image_items.remove(at: j)
                                        break
                                    }
                                }
                            }
                            
                            anketa[i]["items"] = image_items
                            GloVar.shared.setPref(key: (self.vc!.parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                            self.vc!.refreshImageList()
                            break
                        }
                    }
                }
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAnketaAddPhotoViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем картинку
            let image_widht = Int((UIScreen.main.bounds.width - 20 - 20))
            let image_height = Int(image_widht / 2) - 5
            self.prepareForReuse()
            let frame = CGRect(x: 0, y: 0, width: image_widht, height: image_height)
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
            self.prepareForReuse()
            self.photoImageView.downloadToTableView(
                at: self,
                urlStr: self.field!["link"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_point.png",
                image_frame: frame
            )
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAnketaAddPhotoViewController?
}

class EstateRentOutItemAnketaAddPhotoPhotoHeaderCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAnketaAddPhotoViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAnketaAddPhotoViewController?
}

class EstateRentOutItemAnketaAddPhotoAddImageCell: UITableViewCell {
    
    @IBOutlet weak var addImageButton: MKButton!
    @IBAction func addImageButton_Click(_ sender: Any) {
        GloVar.shared.delay(addImageButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let intent = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PhotoCropVC") as! PhotoCropViewController
                intent.BROADCAST = GET_ESTATE_RENT_OUT_PHOTO_RESULT
                self.vc!.present(intent, animated: true, completion: nil)
                self.vc!.navigationController?.pushViewController(intent, animated: true)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAnketaAddPhotoViewController) {

        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAnketaAddPhotoViewController?
}

class EstateRentOutItemAnketaAddPhotoViewController:  UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAnketaAddPhotoVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateRentOutItemAnketaViewController?
    var secParentVC:  RealtySellOutItemAnketaViewController?
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var desc1Label: UILabel!
    @IBOutlet weak var desc2Label: UILabel!
    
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
        
        self.refreshImageList()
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

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.getPhotoResultAnswer(notification:)),
            name: Notification.Name(rawValue: GET_ESTATE_RENT_OUT_PHOTO_RESULT),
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

    @objc func getPhotoResultAnswer(notification: NSNotification) {
        
        var image: UIImage = notification.userInfo?["image"] as! UIImage
        image = imageWithImage(
            image: image,
            scaledToSize: CGSize(width: 600.0, height: 300.0)
        )
        
        let image_item = [
            "key": "file",
            "image": image,
            "name": "file.jpg"
        ] as [String: Any]
        
        var images = Array<[String: Any]>()
        images.append(image_item)
        
        if parentVC != nil {
            let estate = Estate()
            estate.getRentOutLoadImageFromServer(
                activity: self,
                image: image_item,
                success: { image_data in
                    var anketa = Array<[String: Any]>()
                    do {
                        anketa = try json_str_to_array(string: GloVar.shared.getPref(key: (self.parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, def: "[]"))
                    } catch {
                        anketa = Array<[String: Any]>()
                    }
                    
                    if anketa.count > 0 {
                        for i in 0...anketa.count - 1 {
                            if anketa[i]["type"] as! String == "images" {
                                var group_items = anketa[i]["items"] as! Array<[String: Any]>
                                if group_items.count > 0 {
                                    var new_image = [String: Any]()
                                    new_image["id"] = image_data["id"]
                                    new_image["type"] = "additional"
                                    new_image["new"] = true
                                    new_image["link"] = image_data["link"]
                                    group_items.append(new_image)
                                    anketa[i]["items"] = group_items
                                    GloVar.shared.setPref(key: (self.parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                                    self.refreshImageList()
                                } else {
                                    var new_image = [String: Any]()
                                    new_image["id"] = image_data["id"]
                                    new_image["type"] = "main"
                                    new_image["new"] = true
                                    new_image["link"] = image_data["link"]
                                    group_items.append(new_image)
                                    anketa[i]["items"] = group_items
                                    GloVar.shared.setPref(key: (self.parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                                    self.refreshImageList()
                                }
                            }
                        }
                    }
                    
                }, error: { error in
                    self.showErrorAlert(error: error)
                }
            )
        } else {
            let estate = Realty()
            estate.getSellOutLoadImageFromServer(
                activity: self,
                image: image_item,
                success: { image_data in
                    var anketa = Array<[String: Any]>()
                    do {
                        anketa = try json_str_to_array(string: GloVar.shared.getPref(key: (self.parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, def: "[]"))
                    } catch {
                        anketa = Array<[String: Any]>()
                    }
                    
                    if anketa.count > 0 {
                        for i in 0...anketa.count - 1 {
                            if anketa[i]["type"] as! String == "images" {
                                var group_items = anketa[i]["items"] as! Array<[String: Any]>
                                if group_items.count > 0 {
                                    var new_image = [String: Any]()
                                    new_image["id"] = image_data["id"]
                                    new_image["type"] = "additional"
                                    new_image["new"] = true
                                    new_image["link"] = image_data["link"]
                                    group_items.append(new_image)
                                    anketa[i]["items"] = group_items
                                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                                    self.refreshImageList()
                                } else {
                                    var new_image = [String: Any]()
                                    new_image["id"] = image_data["id"]
                                    new_image["type"] = "main"
                                    new_image["new"] = true
                                    new_image["link"] = image_data["link"]
                                    group_items.append(new_image)
                                    anketa[i]["items"] = group_items
                                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                                    self.refreshImageList()
                                }
                            }
                        }
                    }
                    
                }, error: { error in
                    self.showErrorAlert(error: error)
                }
            )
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
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "LOAD_PHOTO")
            self.desc1Label.text = setEstateLocale(name: "LOAD_PHOTO_DESC_N1")
            self.desc2Label.text = setEstateLocale(name: "LOAD_PHOTO_DESC_N2")
        })
    }
    
    func refreshImageList() {
        ProgressHUD.show()
        
        self.LIST = Array<[String: Any]>()
        
        var anketa = Array<[String: Any]>()
        do {
            anketa = try json_str_to_array(string: GloVar.shared.getPref(key: (parentVC != nil) ?  PREF_ESTATE_RENT_OUT_ANKETA : PREF_REALTY_SELL_OUT_ANKETA, def: "[]"))
        } catch {
            anketa = Array<[String: Any]>()
        }
        
        let header_cell = [
            "cell": "header_cell",
            "height": CGFloat(0),
            "name": setEstateLocale(name: "MAIN_PHOTO")
        ] as! [String: Any]
        self.LIST.append(header_cell)
        
        var group_items: Array<[String: Any]>?
        if anketa.count > 0 {
            for i in 0...anketa.count - 1 {
                if anketa[i]["type"] as! String == "images" {
                    group_items = anketa[i]["items"] as? Array<[String: Any]>
                    if group_items!.count > 0 {
                        for j in 0...group_items!.count - 1 {
                            if j == 1 {
                                let header_cell = [
                                    "cell": "header_cell",
                                    "height": CGFloat(0),
                                    "name": setEstateLocale(name: "OTHER_PHOTO")
                                ] as! [String: Any]
                                self.LIST.append(header_cell)
                                
                                let image_cell = [
                                    "cell": "image_cell",
                                    "height": CGFloat(0),
                                    "id": group_items![j]["id"],
                                    "new": group_items![j]["new"],
                                    "type": group_items![j]["type"],
                                    "link": group_items![j]["link"]
                                ] as! [String: Any]
                                self.LIST.append(image_cell)
                                
                            } else {
                                let image_cell = [
                                    "cell": "image_cell",
                                    "height": CGFloat(0),
                                    "id": group_items![j]["id"],
                                    "new": group_items![j]["new"],
                                    "type": group_items![j]["type"],
                                    "link": group_items![j]["link"]
                                ] as! [String: Any]
                                self.LIST.append(image_cell)
                            }
                        }
                    }
                }
            }
        }
        
        if group_items != nil && group_items!.count < 10 {
            let add_image_cell = [
                "cell": "add_image_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(add_image_cell)
        }
        
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
            ProgressHUD.dismiss()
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
            (cell as! EstateRentOutItemAnketaAddPhotoImageCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "header_cell":
            (cell as! EstateRentOutItemAnketaAddPhotoPhotoHeaderCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "add_image_cell":
            (cell as! EstateRentOutItemAnketaAddPhotoAddImageCell).refreshField(field: row, index: indexPath.row, vc: self)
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

