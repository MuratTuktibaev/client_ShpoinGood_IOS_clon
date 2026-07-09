//
//  EstateRentOutItemAdsViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 04.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemAdsStatusCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Статус
            self.headerLabel.text = setEstateLocale(name: "STATUS")
            
            // Описание статуса
            self.descLabel.text = self.vc!.current_item!["status_label"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsStatusDescCell: UITableViewCell {
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Описание статуса
            self.descLabel.text = self.vc!.current_item!["status_desc"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsDetailsCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemDetailsVC") as! EstateRentOutItemDetailsViewController
                vc.item_id = self.vc!.item_id
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "ADS_DETAILS")
            self.descLabel.text = setEstateLocale(name: "ADS_DETAILS_DESC")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsCalendarCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemCalendarVC") as! EstateRentOutItemCalendarViewController
                vc.item_id = self.vc!.item_id
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "CALENDAR")
            self.descLabel.text = setEstateLocale(name: "BOOKING_DATE_CONTROL")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsPhotoGalleryCell_CollectionItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageView: DownloadableImageView!
    
    func refreshField(
        images: Array<String>,
        index: Int,
        vc: EstateRentOutItemAdsViewController
    ) {
        self.images = images
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let frame = CGRect(x: 0, y: 0, width: 200, height: 100)
            if self.images!.count > 0 {
                self.prepareForReuse()
                self.photoImageView.downloadToCollectionView(
                    at: self,
                    urlStr: self.images![self.index],
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_point.png",
                    image_frame: frame
                )
            } else {
                self.photoImageView.image = UIImage(named: "no_photo_point")
            }
            
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
        })
    }

    var index: Int = -1
    var images: Array<String>?
    weak var vc: EstateRentOutItemAdsViewController?
}
class EstateRentOutItemAdsPhotoGalleryCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var headerLabel: UILabel!

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
 
        self.field = field
        self.index = index
        self.vc = vc
        self.items = self.vc!.current_item!["images"] as? Array<String>

        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        
        self.collectionView.remembersLastFocusedIndexPath = true

        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "PHOTOS")
            
            if self.items!.count > 0 {
                self.collectionViewHeightConstraint.constant = 100
            } else {
                self.collectionViewHeightConstraint.constant = 0
            }
            
            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        })
    }
    
    var field: [String: Any]?
    var items: Array<String>?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items!.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        return CGSize(width: 210, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! EstateRentOutItemAdsPhotoGalleryCell_CollectionItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                images: self.items!,
                index: indexPath.row,
                vc: self.vc!
            )
        })

        return cell
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {

    }
}

class EstateRentOutItemAdsInfoCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var verifiedView: UIView!
    @IBOutlet weak var verifiedLabel: UILabel!
    @IBOutlet weak var feeLabel: UILabel!
    @IBOutlet weak var fullName0Label: UILabel!
    @IBOutlet weak var fullValue0Label: UILabel!
    @IBOutlet weak var fullName1Label: UILabel!
    @IBOutlet weak var fullValue1Label: UILabel!
    @IBOutlet weak var fullName2Label: UILabel!
    @IBOutlet weak var fullValue2Label: UILabel!
    @IBOutlet weak var fullName3Label: UILabel!
    @IBOutlet weak var fullValue3Label: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = setEstateLocale(name: "ANKETA")
            
            // Цена
            let price_text = self.vc!.current_item!["price_label"] as! String
            self.priceLabel.text = price_text
            
            // Проверено
            self.verifiedLabel.text = setEstateLocale(name: "CHECKED")
            if self.vc!.current_item!["verified"] as! Bool {
                self.verifiedView.isHidden = false
            } else {
                self.verifiedView.isHidden = true
            }
            
            // Комиссия
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let fee = self.vc!.current_item!["fee"] as! Double
            self.feeLabel.text = setEstateLocale(name: "FEE") + " " + String(format: "%g", fee) + " " + symbol
            
            // Свойства (полный)
            self.fullName0Label.text = ""
            self.fullValue0Label.text = ""
            self.fullName1Label.text = ""
            self.fullValue1Label.text = ""
            self.fullName2Label.text = ""
            self.fullValue2Label.text = ""
            self.fullName3Label.text = ""
            self.fullValue3Label.text = ""
            let properties_object = self.vc!.current_item!["properties"] as! [String: Any]
            let full_properties = properties_object["full"] as! Array<[String: Any]>
            if full_properties.count > 0 {
                for i in 0...full_properties.count - 1 {
                    let value = full_properties[i]["value"]
                    switch i {
                    case 0:
                        self.fullName0Label.text = full_properties[i]["name"] as? String
                        if value is NSNull {
                            self.fullValue0Label.text = ""
                        } else if value is Int {
                            self.fullValue0Label.text = String(value as! Int)
                        } else {
                            self.fullValue0Label.text = value as? String
                        }
                        break
                    case 1:
                        self.fullName1Label.text = full_properties[i]["name"] as? String
                        if value is NSNull {
                            self.fullValue1Label.text = ""
                        } else if value is Int {
                            self.fullValue1Label.text = String(value as! Int)
                        } else {
                            self.fullValue1Label.text = value as? String
                        }
                        break
                    case 2:
                        self.fullName2Label.text = full_properties[i]["name"] as? String
                        if value is NSNull {
                            self.fullValue2Label.text = ""
                        } else if value is Int {
                            self.fullValue2Label.text = String(value as! Int)
                        } else {
                            self.fullValue2Label.text = value as? String
                        }
                        break
                    case 3:
                        self.fullName3Label.text = full_properties[i]["name"] as? String
                        if value is NSNull {
                            self.fullValue3Label.text = ""
                        } else if value is Int {
                            self.fullValue3Label.text = String(value as! Int)
                        } else {
                            self.fullValue3Label.text = value as? String
                        }
                        break
                    default:
                        break
                    }
                }
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsLocationCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "LOCATION")
            self.descLabel.text = self.vc!.current_item!["address"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsPropertyNameCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsPropertyCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.iconImageView.cancelLoadingImage()
    }

    @IBOutlet weak var iconImageView: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Иконка
            self.iconImageView.layer.cornerRadius = 12
            self.iconImageView.layer.masksToBounds = true
            self.prepareForReuse()
            self.iconImageView.downloadToTableView(
                at: self,
                urlStr: self.field!["icon"] as! String,
                contentMode: .scaleAspectFit,
                no_photo: "no_photo_offer.png",
                image_frame: self.iconImageView.frame
            )
            
            // Наименование
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsDescCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var headerBedroomLabel: UILabel!
    @IBOutlet weak var bedroomCountLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "DESCRIPTION")
            self.headerBedroomLabel.text = setEstateLocale(name: "BEDROOM_COUNT")
            self.bedroomCountLabel.text = self.vc!.current_item!["bedroom_count"] is NSNull ? "" : self.vc!.current_item!["bedroom_count"] as? String
            self.descLabel.text = self.vc!.current_item!["desc"] is NSNull ? "" : self.vc!.current_item!["desc"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsEditButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaVC") as! EstateRentOutItemAnketaViewController
                vc.item_id = self.vc!.item_id
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "TO_EDIT_ADS")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsArchiveButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let alert_text = setEstateLocale(name: "ALERT_SEND_TO_ARCHIVE")
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let yesAction = UIAlertAction(
                    title: setEstateLocale(name: "YES"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        ProgressHUD.show()
                        let estate = Estate()
                        estate.sendRentOutItemToArchiveOnServer(
                            activity: self.vc!,
                            id: String(self.vc!.item_id!),
                            params: "",
                            success: { item_data in
                                DispatchQueue.main.async(execute: {
                                    ProgressHUD.dismiss()
                                    let nc = NotificationCenter.default
                                    let dataToSend = [
                                        "answer": "EstateRentOutItemVC"
                                    ]
                                    nc.post(
                                        name: NSNotification.Name(BROADCAST_CLOSE_ACTIVITY),
                                        object: nil,
                                        userInfo: dataToSend
                                    )
                                })
                            },
                            error: { error in
                                ProgressHUD.dismiss()
                                self.vc!.showErrorAlert(error: error)
                            }
                        )
                    }
                )
                let noAction = UIAlertAction(
                    title: setEstateLocale(name: "NO"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(yesAction)
                alert.addAction(noAction)
                self.vc!.present(alert, animated: true, completion: nil)
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "SEND_TO_ARCHIVE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsPublishButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let alert_text = setEstateLocale(name: "ALERT_PUBLISH")
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let yesAction = UIAlertAction(
                    title: setEstateLocale(name: "YES"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        ProgressHUD.show()
                        let estate = Estate()
                        estate.sendRentOutItemToActiveOnServer(
                            activity: self.vc!,
                            id: String(self.vc!.item_id!),
                            params: "",
                            success: { item_data in
                                DispatchQueue.main.async(execute: {
                                    ProgressHUD.dismiss()
                                    let nc = NotificationCenter.default
                                    let dataToSend = [
                                        "answer": "EstateRentOutItemVC"
                                    ]
                                    nc.post(
                                        name: NSNotification.Name(BROADCAST_CLOSE_ACTIVITY),
                                        object: nil,
                                        userInfo: dataToSend
                                    )
                                })
                            },
                            error: { error in
                                ProgressHUD.dismiss()
                                self.vc!.showErrorAlert(error: error)
                            }
                        )
                    }
                )
                let noAction = UIAlertAction(
                    title: setEstateLocale(name: "NO"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(yesAction)
                alert.addAction(noAction)
                self.vc!.present(alert, animated: true, completion: nil)
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAdsViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "TO_PUBLISH")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemAdsViewController?
}

class EstateRentOutItemAdsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAdsVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    
    var can_refresh = true
    
    var current_item: [String: Any]?
    
    weak var parentVC: EstateRentOutItemViewController?
    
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshItem()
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
    
    func refreshItem() {
        ProgressHUD.show()
        
        self.LIST = Array<[String: Any]>()
        
        let estate = Estate()
        estate.getRentOutItemFromServer(
            activity: self,
            id: String(self.item_id!),
            params: "",
            success: { item_data in
                self.current_item = item_data
                DispatchQueue.main.async(execute: {
                    self.parentVC?.bookingFlag = (item_data["booking"] as? Bool) ?? false
                    self.parentVC?.setCurrentText()
                })
                
                // Статус
                let status_cell = [
                    "cell": "status_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(status_cell)
                
                // Статус (пояснение отказа)
                if self.current_item!["status_desc"] is NSNull {
                    
                } else {
                    let status_desc_cell = [
                        "cell": "status_desc_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(status_desc_cell)
                }
                
                // Детали объявления
                let details_cell = [
                    "cell": "details_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(details_cell)
                
                // Календарь
                let calendar_cell = [
                    "cell": "calendar_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(calendar_cell)
                
                // Галерея
                let images = self.current_item!["images"] as! Array<String>
                if images.count > 0 {
                    let gallery_cell = [
                        "cell": "photo_gallery_cell",
                        "height": CGFloat(0),
                        "images": images
                    ] as! [String: Any]
                    self.LIST.append(gallery_cell)
                }
                
                // Дата создания, ID, Цена, проверено, Комиссия, Свойства (полный)
                let info_cell = [
                    "cell": "info_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(info_cell)
                
                // Расположение
                let location_cell = [
                    "cell": "location_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(location_cell)
                
                // Атрибуты
                let attrs = self.current_item!["attrs"] as! Array<[String: Any]>
                if attrs.count > 0 {
                    for i in 0...attrs.count - 1 {
                        let property_name_cell = [
                            "cell": "property_name_cell",
                            "height": CGFloat(0),
                            "name": attrs[i]["name"] as! String
                        ] as! [String: Any]
                        self.LIST.append(property_name_cell)
                        
                        let sub_attrs = attrs[i]["attrs"] as! Array<[String: Any]>
                        if sub_attrs.count > 0 {
                            for j in 0...sub_attrs.count - 1 {
                                var property_cell = sub_attrs[j]
                                property_cell["cell"] = "property_cell"
                                property_cell["height"] = CGFloat(0)
                                self.LIST.append(property_cell)
                            }
                        }
                    }
                }
                
                // Описание, количество спальных мест
                let desc_cell = [
                    "cell": "desc_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(desc_cell)
                
                // Кнопка "Редактировать объявление"
                let edit_button_cell = [
                    "cell": "edit_button_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(edit_button_cell)
                
                if (
                    self.current_item!["status"] as! String == "active" ||
                    self.current_item!["status"] as! String == "moderation"
                ) {
                    // Кнопка "Поместить в архив"
                    let archive_button_cell = [
                        "cell": "archive_button_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(archive_button_cell)
                }
                
                if self.current_item!["status"] as! String == "archive" {
                    // Кнопка опубликовать
                    let publish_button_cell = [
                        "cell": "publish_button_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(publish_button_cell)
                }
                
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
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
        case "status_cell":
            (cell as! EstateRentOutItemAdsStatusCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "status_desc_cell":
            (cell as! EstateRentOutItemAdsStatusDescCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "details_cell":
            (cell as! EstateRentOutItemAdsDetailsCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "calendar_cell":
            (cell as! EstateRentOutItemAdsCalendarCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "photo_gallery_cell":
            (cell as! EstateRentOutItemAdsPhotoGalleryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "info_cell":
            (cell as! EstateRentOutItemAdsInfoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "location_cell":
            (cell as! EstateRentOutItemAdsLocationCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "property_name_cell":
            (cell as! EstateRentOutItemAdsPropertyNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "property_cell":
            (cell as! EstateRentOutItemAdsPropertyCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "desc_cell":
            (cell as! EstateRentOutItemAdsDescCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "edit_button_cell":
            (cell as! EstateRentOutItemAdsEditButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "archive_button_cell":
            (cell as! EstateRentOutItemAdsArchiveButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "publish_button_cell":
            (cell as! EstateRentOutItemAdsPublishButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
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



