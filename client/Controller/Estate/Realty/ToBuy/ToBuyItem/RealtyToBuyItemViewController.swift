//
//  RealtyToBuyItemViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 04.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtyToBuyItemPhotoGalleryCell_CollectionItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var collectionItemButton: MKButton!
    @IBAction func collectionItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(collectionItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.vc!.can_refresh == false {
                    return
                }
                self.vc!.can_refresh = false
                
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "FullPhotoGalleryVC") as? FullPhotoGalleryViewController
                vc!.PHOTO_INDEX = self.index
                vc!.LARGE_PHOTO = self.images![self.index]
                vc!.PHOTO_COUNT = self.images!.count
                self.vc!.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                        self.vc!.can_refresh = true
                    }
                )
            })
        }
    }
    
    func refreshField(
        images: Array<String>,
        index: Int,
        vc: RealtyToBuyItemViewController
    ) {
        self.images = images
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            if self.images!.count > 0 {
                let width = Int(UIScreen.main.bounds.width)
                let height = Int(width / 2)
                let frame = CGRect(x: 0, y: 0, width: width, height: height)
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
        })
    }

    var index: Int = -1
    var images: Array<String>?
    weak var vc: RealtyToBuyItemViewController?
}
class RealtyToBuyItemPhotoGalleryCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {

    @IBOutlet weak var defaultImageView: UIImageView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var photoCountLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
 
        DispatchQueue.main.async(execute: {
            self.field = field
            self.items = self.field!["images"] as? Array<String>
            self.index = index
            self.vc = vc
            
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            
            self.defaultImageView.isHidden = true
            if self.items!.count == 0 {
                self.defaultImageView.isHidden = false
            }
            var current_page = 0
            if self.collectionView.contentOffset.x >= self.collectionView.frame.size.width {
                current_page = Int(self.collectionView.contentOffset.x / self.collectionView.frame.size.width)
            }
            if self.items!.count == 0 {
                self.photoCountLabel.text = String(current_page) + "/" + String(self.items!.count)
            } else {
                self.photoCountLabel.text = String(current_page + 1) + "/" + String(self.items!.count)
            }
            
            self.collectionView.remembersLastFocusedIndexPath = true

            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        })
    }
    
    var field: [String: Any]?
    var items: Array<String>?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items!.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let width = Int(UIScreen.main.bounds.width)
        let height = Int(width / 2)
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! RealtyToBuyItemPhotoGalleryCell_CollectionItemCell
        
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
        if scrollView == self.collectionView {
            var current_page = 0
            if scrollView.contentOffset.x >= scrollView.frame.size.width {
                current_page = Int(scrollView.contentOffset.x / scrollView.frame.size.width)
            }
            self.photoCountLabel.text = String(current_page + 1) + "/" + String(self.items!.count)
        }
    }
}

class RealtyToBuyItemInfoTimeCell: UITableViewCell {
    @IBOutlet weak var fullNameArrivalLabel: UILabel!
    @IBOutlet weak var fullValueArrivalLabel: UILabel!
    @IBOutlet weak var fullNameDepartureLabel: UILabel!
    @IBOutlet weak var fullValueDepartureLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заезд/Отъезд
            self.fullNameArrivalLabel.text = setEstateLocale(name: "CHECK_IN")
            self.fullValueArrivalLabel.text = self.vc!.current_item!["guest_time_from"] is NSNull ? setEstateLocale(name: "ANY") : self.vc!.current_item!["guest_time_from"] as? String
            self.fullNameDepartureLabel.text = setEstateLocale(name: "DEPARTURE")
            self.fullValueDepartureLabel.text = self.vc!.current_item!["guest_time_to"] is NSNull ? setEstateLocale(name: "ANY") : self.vc!.current_item!["guest_time_to"] as? String

        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemInfoCell: UITableViewCell {
    @IBOutlet weak var createdLabel: UILabel!
    @IBOutlet weak var idLabel: UILabel!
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

    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Дата создания
            let created_text = self.vc!.current_item!["created"] as! String
            self.createdLabel.text = setEstateLocale(name: "ADDED") + " " + created_text
            
            // ID
            let id = self.vc!.current_item!["id"] as! Int
            self.idLabel.text = "ID: " + String(id)
            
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
            let symbol = GloVar.shared.SETTINGS_ESTATE["currency_symbol"] as! String
            if let fee = self.vc!.current_item!["fee"] as? Double {
                self.feeLabel.text = setEstateLocale(name: "FEE") + " " + String(format: "%g", fee) + " " + symbol
                self.feeLabel.isHidden = false
            } else {
                self.feeLabel.text = nil
                self.feeLabel.isHidden = true
            }
            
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
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemMapCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var mapButton: MKButton!
    @IBAction func mapButton_Click(_ sender: Any) {
        GloVar.shared.delay(mapButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemMapVC") as? RealtyToBuyItemMapViewController
                vc!.lat = Double(self.vc!.current_item!["lat"] as! String)
                vc!.lng = Double(self.vc!.current_item!["lng"] as! String)
                vc!.title_text = self.vc!.current_item!["price_label"] as? String
                vc!.snippet_text = self.vc!.current_item!["address"] as? String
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
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = setEstateLocale(name: "LOCATION")
            
            // Местоположение
            self.valueLabel.text = self.vc!.current_item!["address"] as? String
            
            // Надпись кнопки
            self.buttonLabel.text = setEstateLocale(name: "SHOW_ON_MAP")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemOwnerCell: UITableViewCell {
    @IBOutlet weak var ownerLabel: UILabel!
    @IBOutlet weak var estateCountLabel: UILabel!
    
    @IBOutlet weak var noRatingLabel: UILabel!
    @IBOutlet weak var ratingStarsView: UIView!
    @IBOutlet weak var ratingStar1: UIImageView!
    @IBOutlet weak var ratingStar2: UIImageView!
    @IBOutlet weak var ratingStar3: UIImageView!
    @IBOutlet weak var ratingStar4: UIImageView!
    @IBOutlet weak var ratingStar5: UIImageView!
    
    @IBOutlet weak var openOwnerButton: MKButton!
    @IBAction func openOwnerButton_Click(_ sender: Any) {
        GloVar.shared.delay(openOwnerButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemOwnerVC") as? RealtyToBuyItemOwnerViewController
                vc!.item_id = self.vc!.item_id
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
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        let owner = self.vc!.current_item!["owner"] as! [String: Any]
        
        DispatchQueue.main.async(execute: {
            // Владелец
            self.ownerLabel.text = owner["name"] as? String
            
            // Количество объявлений
            var ads_count = setEstateLocale(name: "ADS_COUNT")
            ads_count = ads_count.replacingOccurrences(of: "{number}", with: String(owner["count"] as! Int))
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
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemPropertyNameCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemPropertyCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.iconImageView.cancelLoadingImage()
    }

    @IBOutlet weak var iconImageView: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {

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
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemDescCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var headerBedroomLabel: UILabel!
    @IBOutlet weak var bedroomCountLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            if let withHeader = field["withHeader"] as? Bool, withHeader {
                self.headerLabel.text = setEstateLocale(name: "DESCRIPTION")
                self.headerLabel.isHidden = false
            } else {
                self.headerLabel.isHidden = true
            }
            

            self.headerBedroomLabel.text = field["name"] as? String
            
            self.bedroomCountLabel.text = field["value"] as? String
            if let withDesc = field["withDesc"] as? Bool, withDesc {
                self.descLabel.text = self.vc!.current_item!["desc"] is NSNull ? "" : self.vc!.current_item!["desc"] as? String
                self.descLabel.isHidden = false
            } else {
                self.descLabel.isHidden = true
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemReviewCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var openReviewButton: MKButton!
    @IBAction func openReviewButton_Click(_ sender: Any) {
        GloVar.shared.delay(openReviewButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemReviewVC") as? RealtyToBuyItemReviewViewController
                vc!.item_id = self.vc!.item_id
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

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingStar1: UIImageView!
    @IBOutlet weak var ratingStar2: UIImageView!
    @IBOutlet weak var ratingStar3: UIImageView!
    @IBOutlet weak var ratingStar4: UIImageView!
    @IBOutlet weak var ratingStar5: UIImageView!
    @IBOutlet weak var createdLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "REVIEWS")
            
            // Имя
            self.nameLabel.text = self.field!["name"] as? String
            
            // Оценка
            let rating = self.field!["rating"] as! Double
            self.ratingStar1.image = UIImage(named: "star_grey.png")
            self.ratingStar2.image = UIImage(named: "star_grey.png")
            self.ratingStar3.image = UIImage(named: "star_grey.png")
            self.ratingStar4.image = UIImage(named: "star_grey.png")
            self.ratingStar5.image = UIImage(named: "star_grey.png")
            if rating <= 1.0 {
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
            
            // Когда сделан отзыв
            self.createdLabel.text = self.field!["created"] as? String
            
            // Oтзыв
            self.reviewLabel.text = self.field!["text"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemBookingButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var openBookingButton: MKButton!
    @IBAction func openBookingButton_Click(_ sender: Any) {
        GloVar.shared.delay(openBookingButton.rippleDuration) {
            if GloVar.shared.getPref(key: PREF_ESTATE_CABINET_TOKEN, def: "") == "" {
               
                DispatchQueue.main.async(execute: {
                    let alert = UIAlertController(
                        title: setEstateLocale(name: "WARNING"),
                        message: setEstateLocale(name: "ALERT_BOOKING_ACCOUNT"),
                        preferredStyle: .alert
                    )
                    let signAction = UIAlertAction(
                        title: setEstateLocale(name: "SIGN_IN"),
                        style: .default,
                        handler: { _ in
                            DispatchQueue.main.async(execute: {
                                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as! EstateGuestViewController
                                self.vc!.present(
                                    vc,
                                    animated: true,
                                    completion: {
                                        ProgressHUD.dismiss()
                                    }
                                )
                            })
                        }
                    )
                    let cancelAction = UIAlertAction(
                        title: setEstateLocale(name: "CANCEL"),
                        style: .cancel,
                        handler: nil
                    )
                    alert.addAction(cancelAction)
                    alert.addAction(signAction)
                    self.vc!.present(alert, animated: true, completion: nil)
                })
                
                return
            }
            
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemBookingAnketaVC") as? RealtyToBuyItemBookingAnketaViewController
                vc!.item_id = self.vc!.item_id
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
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "SUBMIT_ORDER")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}

class RealtyToBuyItemComplaintButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    
    @IBOutlet weak var openComplaintButton: MKButton!
    @IBAction func openComplaintButton_Click(_ sender: Any) {
        GloVar.shared.delay(openComplaintButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if GloVar.shared.getPref(key: PREF_ESTATE_CABINET_TOKEN, def: "") == "" {
                   
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setEstateLocale(name: "WARNING"),
                            message: setEstateLocale(name: "ALERT_COMPLAINT_ACCOUNT"),
                            preferredStyle: .alert
                        )
                        let signAction = UIAlertAction(
                            title: setEstateLocale(name: "SIGN_IN"),
                            style: .default,
                            handler: { _ in
                                DispatchQueue.main.async(execute: {
                                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as! EstateGuestViewController
                                    self.vc!.present(
                                        vc,
                                        animated: true,
                                        completion: {
                                            ProgressHUD.dismiss()
                                        }
                                    )
                                })
                            }
                        )
                        let cancelAction = UIAlertAction(
                            title: setEstateLocale(name: "CANCEL"),
                            style: .cancel,
                            handler: nil
                        )
                        alert.addAction(cancelAction)
                        alert.addAction(signAction)
                        self.vc!.present(alert, animated: true, completion: nil)
                    })
                    
                    return
                }
                
                self.vc!.complaintTextView.text = ""
                self.vc!.complaintView.isHidden = false
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setEstateLocale(name: "COMPLAINT")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyToBuyItemViewController?
}


class RealtyToBuyItemViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyToBuyItemVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    var current_item: [String: Any]?
    
    weak var parentVC: RealtyToBuyPageViewController?
    weak var secParentVC: RealtyMainPageViewController?
    var can_refresh = true
    
    @IBOutlet weak var headerPriceLabel: UILabel!
    @IBOutlet weak var headerPropertiesLabel: UILabel!
    
    @IBOutlet weak var complaintView: UIView!
    @IBOutlet weak var headerComplaintLabel: UILabel!
    @IBOutlet weak var complaintTextView: UITextView!
    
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
        
        self.refreshItem()
        
        DispatchQueue.main.async(execute: {
            self.complaintView.isHidden = true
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
        
        if GloVar.shared.go_to_estate_main_from_booking {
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
        self.parentVC?.can_refresh = false
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var cancelComplaintButton: UIButton!
    @IBAction func cancelComplaintButton_Click(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            self.complaintView.isHidden = true
        })
    }
    
    @IBOutlet weak var sendComplaintButton: UIButton!
    @IBAction func sendComplaintButton_Click(_ sender: Any) {
        if self.complaintTextView.text == "" {
            return
        }
        
        var params = [String: Any]()
        params["text"] = self.complaintTextView.text
        let realty = Realty()
        realty.sendToBuyItemComplaintToServer(
            activity: self,
            id: String(self.item_id!),
            params: params,
            success: { complaint_data in
                DispatchQueue.main.async(execute: {
                    self.complaintView.isHidden = true
                })
                self.showErrorAlert(error: setEstateLocale(name: "ALERT_COMPLAINT_SUCESS"))
            },
            error: { error in
                DispatchQueue.main.async(execute: {
                    self.complaintView.isHidden = true
                })
                self.showErrorAlert(error: error)
            }
        )
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerComplaintLabel.text = setEstateLocale(name: "COMPLAINT")
            
            self.cancelComplaintButton.setTitle(setEstateLocale(name: "CANCEL"), for: .normal)
            self.sendComplaintButton.setTitle(setEstateLocale(name: "RENT_SEND"), for: .normal)
        })
    }
    
    func refreshItem() {
        ProgressHUD.show()
        
        let estate = Realty()
        estate.getToBuyItemFromServer(
            activity: self,
            id: String(self.item_id!),
            params: "",
            success: { item_data in
                self.current_item = item_data
                
                DispatchQueue.main.async(execute: {
                    // Цена в заголовке
                    self.headerPriceLabel.text = self.current_item!["price_label"] as? String
                    
                    // Свойства (сокращенный) в заголовке
                    let dot = " \u{25CF} "
                    var properties = ""
                    let properties_object = self.current_item!["properties"] as! [String: Any]
                    let properties_array = properties_object["short"] as! Array<String>
                    if properties_array.count > 0 {
                        for j in 0...properties_array.count - 1 {
                            if j == 0 {
                                properties = properties_array[j]
                            } else {
                                properties = properties + dot +  properties_array[j]
                            }
                        }
                    }
                    self.headerPropertiesLabel.text = properties
                })
                
                // ********************************
                
                // Галерея
                let gallery_cell = [
                    "cell": "photo_gallery_cell",
                    "height": CGFloat(0),
                    "images": self.current_item!["images"] as! Array<String>
                ] as! [String: Any]
                self.LIST.append(gallery_cell)
                
                // Дата создания, ID, Цена, проверено, Комиссия, Свойства (полный)
                let info_cell = [
                    "cell": "info_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(info_cell)
                
                // Расположение, Кнопка показать на карте
                let map_cell = [
                    "cell": "map_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(map_cell)
                
                // Владелец, количество объявлений, средняя оценка
                let owner_cell = [
                    "cell": "owner_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(owner_cell)
                
                /*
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
                */
                let params = self.current_item!["params"] as! Array<[String: Any]>
                if params.count > 0 {
                    for i in 0...params.count - 1 {
                        let withDesc = i == params.count - 1 // true, если элемент последний
                        let withHeader = i == 0 // true, если элемент первый
                        
                        // Описание
                        let desc_cell = [
                            "cell": "desc_cell",
                            "height": CGFloat(0),
                            "name": params[i]["name"] as! String,
                            "value": params[i]["value"] as! String,
                            "withDesc": withDesc,
                            "withHeader": withHeader
                        ] as! [String: Any]
                        self.LIST.append(desc_cell)
                        
                    }
                }
                
                /*
                // Отзывы, Последний отзыв
                let reviews = self.current_item!["reviews"] as! Array<[String: Any]>
                if reviews.count > 0 {
                    var review_cell = reviews[0]
                    review_cell["cell"] = "review_cell"
                    review_cell["height"] = CGFloat(0)
                    self.LIST.append(review_cell)
                }
                
                // Заезд/Отъезд
                let time_info_cell = [
                    "cell": "time_info_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(time_info_cell)co
                */
                
                // Кнопка забронировать
                let booking_cell = [
                    "cell": "booking_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(booking_cell)
                
                // Кнопка пожаловаться
                let complaint_cell = [
                    "cell": "complaint_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(complaint_cell)
                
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
        case "photo_gallery_cell":
            (cell as! RealtyToBuyItemPhotoGalleryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "info_cell":
            (cell as! RealtyToBuyItemInfoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "map_cell":
            (cell as! RealtyToBuyItemMapCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "owner_cell":
            (cell as! RealtyToBuyItemOwnerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "property_name_cell":
            (cell as! RealtyToBuyItemPropertyNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "property_cell":
            (cell as! RealtyToBuyItemPropertyCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "desc_cell":
            (cell as! RealtyToBuyItemDescCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "review_cell":
            (cell as! RealtyToBuyItemReviewCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "booking_cell":
            (cell as! RealtyToBuyItemBookingButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "complaint_cell":
            (cell as! RealtyToBuyItemComplaintButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_info_cell":
            (cell as! RealtyToBuyItemInfoTimeCell).refreshField(field: row, index: indexPath.row, vc: self)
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
