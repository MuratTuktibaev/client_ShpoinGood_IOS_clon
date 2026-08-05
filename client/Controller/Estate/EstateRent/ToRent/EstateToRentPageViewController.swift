//
//  EstateToRentPageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 29.06.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class EstateToRentPageFilterRadioCell_CollectionItemCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var collectionItemButton: MKButton!
    @IBAction func collectionItemButton_Click(_ sender: Any) {
        
        self.vc!.can_refresh = true
        GloVar.shared.delay(collectionItemButton.rippleDuration) {
            if self.disabled! {
                return
            }
            
            if self.vc!.filters_short.count > 0 {
                for i in 0...self.vc!.filters_short.count - 1 {
                    if self.vc!.filters_short[i]["key"] as? String == self.key_text {
                        self.vc!.filters_short[i]["value"] = self.field!["id"]
                        GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: array_to_json_str(from: self.vc!.filters_short)!)
                        
                        DispatchQueue.main.async(execute: {
                            self.vc!.filterIsToggled = false
                            self.vc!.refreshList(clear: true)
                        })
                        break
                    }
                }
            }
        }
    }
    
    func refreshField(
        field: [String: Any],
        key: String,
        name: String,
        disabled: Bool,
        value: Any,
        index: Int,
        vc: EstateToRentPageViewController
    ) {
        self.field = field
        self.key_text = key
        self.name_text = name
        self.disabled = disabled
        self.val = value
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            
            if self.val is Int {
                if self.val as! Int == self.field!["id"] as! Int {
                    self.backView.borderColor = COLOR_APP_PURPLE
                    self.backView.backgroundColor = COLOR_APP_PURPLE
                    self.nameLabel.textColor = COLOR_APP_WHITE
                } else {
                    self.backView.borderColor = COLOR_APP_PURPLE
                    self.backView.backgroundColor = COLOR_APP_WHITE
                    self.nameLabel.textColor = COLOR_APP_TEXT_DARK
                }
            }
            self.backView.layer.cornerRadius = 12
            self.backView.layer.masksToBounds = true
            self.nameLabel.layer.masksToBounds = true
            
            if self.disabled! {
                self.backView.borderColor = COLOR_APP_GREY
                self.backView.backgroundColor = COLOR_APP_GREY
                self.nameLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
        })
    }

    var index: Int = -1
    var field: [String: Any]?
    var key_text: String?
    var name_text: String?
    var disabled: Bool?
    var val: Any?
    weak var vc: EstateToRentPageViewController?
}
class EstateToRentPageFilterRadioCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: DynamicHeightCollectionView!
    @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentPageViewController) {
 
        self.field = field["field"] as? [String: Any]
        self.items = self.field!["items"] as? Array<[String: Any]>
        self.index = index
        self.vc = vc

        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        /*
        if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            //layout.scrollDirection = .horizontal
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
            layout.invalidateLayout()
        }
        */

        let maxRowWidth = Int(UIScreen.main.bounds.width) - Int(self.collectionViewMarginRight)
        var allCellWidth = 0
        let cellHeight = self.backViewMarginTop + self.backViewHeight + self.backViewMarginBottom
        if self.items!.count > 0 {
            for i in 0...self.items!.count - 1 {
                let text = self.items![i]["name"] as! String
                let cellWidth = self.backViewMarginLeft + self.nameLabelMarginLeft + self.backViewBorderWidth + text.size(withAttributes: [.font: UIFont(name: "Rubik-Regular", size: 14.0)!]).width + self.backViewBorderWidth + self.nameLabelMarginRight + self.backViewMarginRight
                allCellWidth = allCellWidth + Int(cellWidth)
            }
            let div = allCellWidth % maxRowWidth > 0 ? 1 : 0
            let mod = Int(allCellWidth / maxRowWidth)
            
            let h = Double(mod + div)
            self.collectionViewHeightConstraint.constant = CGFloat(h * cellHeight)
        }

        DispatchQueue.main.async(execute: {
            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        })
    }
    
    let collectionViewMarginRight = 0.0
    let backViewMarginTop = 5.0
    let backViewMarginBottom = 15.0
    let backViewHeight = 45.0
    let backViewMarginLeft = 20.0
    let backViewMarginRight = 0.0
    let backViewBorderWidth = 1.0
    let nameLabelMarginLeft = 16.0
    let nameLabelMarginRight = 16.0
    
    var field: [String: Any]?
    var items: Array<[String: Any]>?
    var index: Int = -1
    weak var vc: EstateToRentPageViewController?
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items!.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let text = self.items![indexPath.row]["name"] as! String
        // po UIFont.fontNames(forFamilyName: "Rubik")
        let cellWidth = self.backViewMarginLeft + self.nameLabelMarginLeft + self.backViewBorderWidth + text.size(withAttributes: [.font: UIFont(name: "Rubik-Regular", size: 14.0)!]).width + self.backViewBorderWidth + self.nameLabelMarginRight + self.backViewMarginRight
        
        return CGSize(width: cellWidth, height: backViewMarginTop + backViewHeight + backViewMarginBottom)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! EstateToRentPageFilterRadioCell_CollectionItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                field: self.items![indexPath.row],
                key: self.field!["key"] as! String,
                name: self.field!["name"] as! String,
                disabled: self.field!["disabled"] as! Bool,
                value: self.field!["value"] as Any,
                index: indexPath.row,
                vc: self.vc!
            )
        })

        return cell
    }
}

// *************************************

class EstateToRentPageFilterListGroupCell_CollectionItemCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var collectionItemButton: MKButton!
    @IBAction func collectionItemButton_Click(_ sender: Any) {
        self.vc!.can_refresh = true
        GloVar.shared.delay(collectionItemButton.rippleDuration) {
            if self.disabled! {
                return
            }
            
            switch self.field!["type"] as! String {
            case "list":

                self.vc!.openBottomSheetList(field: self.field!)
                
                break
            case "range":
                
                self.vc!.openBottomSheetRange(field: self.field!)
                
                break
            default:
                break
            }
        }
    }
    
    func refreshField(
        field: [String: Any],
        index: Int,
        vc: EstateToRentPageViewController
    ) {
        self.field = field
        self.key_text = self.field!["key"] as? String
        self.name_text = self.field!["name"] as? String
        self.disabled = self.field!["disabled"] as? Bool
        self.val = self.field!["value"]
        self.index = index
        self.vc = vc
        
        if self.val is NSNull {
            DispatchQueue.main.async(execute: {
                self.nameLabel.text = self.field!["name"] as? String
            })
        } else {
            
            let type = self.field!["type"] as! String
            
            switch type {
            case "list":
                
                let list_items = self.field!["items"] as! Array<[String: Any]>
                var list_name = self.field!["name"] as! String
                
                if list_items.count > 0 {
                    for k in 0...list_items.count - 1 {
                        if list_items[k]["id"] as! Int == self.val as! Int {
                            list_name = list_items[k]["name"] as! String
                        }
                    }
                }
                
                DispatchQueue.main.async(execute: {
                    self.nameLabel.text = list_name
                })
                
                break
            case "range":
                
                let range_symbol = self.field!["symbol"] as! String
                var range_name = ""
                
                if self.field!["from"] is NSNull {
                    
                } else {
                    let range_from = self.field!["from"] as! Int
                    range_name = range_name + setEstateLocale(name: "RENT_FROM") + " " + String(range_from) + " " + range_symbol
                }
                
                if self.field!["to"] is NSNull {
                    
                } else {
                    let range_to = self.field!["to"] as! Int
                    range_name = range_name + setEstateLocale(name: "RENT_TO") + " " + String(range_to) + " " + range_symbol
                }
                
                if range_name == "" {
                    range_name = self.field!["name"] as! String
                }
                
                DispatchQueue.main.async(execute: {
                    self.nameLabel.text = range_name
                })

                break
            default:
                break
            }
        }
        
        DispatchQueue.main.async(execute: {
            self.backView.borderColor = COLOR_APP_PURPLE
            self.backView.backgroundColor = COLOR_APP_WHITE
            self.nameLabel.textColor = COLOR_APP_TEXT_DARK
            
            self.backView.layer.cornerRadius = 12
            self.backView.layer.masksToBounds = true
            self.nameLabel.layer.masksToBounds = true
            
            if self.disabled! {
                self.backView.borderColor = COLOR_APP_GREY
                self.backView.backgroundColor = COLOR_APP_GREY
                self.nameLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
        })
    }

    var index: Int = -1
    var field: [String: Any]?
    var key_text: String?
    var name_text: String?
    var disabled: Bool?
    var val: Any?
    weak var vc: EstateToRentPageViewController?
}
class EstateToRentPageFilterListGroupCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: DynamicHeightCollectionView!
    @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentPageViewController) {
 
        self.field = field["field"] as? [String: Any]
        self.items = self.field!["items"] as? Array<[String: Any]>
        self.index = index
        self.vc = vc

        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        /*
        if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            //layout.scrollDirection = .horizontal
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
            layout.invalidateLayout()
        }
        */

        let maxRowWidth = Int(UIScreen.main.bounds.width) - Int(self.collectionViewMarginRight)
        var allCellWidth = 0
        let cellHeight = self.backViewMarginTop + self.backViewHeight + self.backViewMarginBottom
        if self.items!.count > 0 {
            for i in 0...self.items!.count - 1 {
                var text = self.items![i]["name"] as! String
                
                switch self.items![i]["type"] as! String {
                case "list":
                    if self.items![i]["value"] is Int {
                        let items = self.items![i]["items"] as! Array<[String: Any]>
                        if items.count > 0 {
                            for k in 0...items.count - 1 {
                                if items[k]["id"] as! Int == self.items![i]["value"] as! Int {
                                    text = items[k]["name"] as! String
                                }
                            }
                        }
                    }
                    break
                case "range":
                    let range_symbol = self.items![i]["symbol"] as! String
                    text = ""
                    
                    if self.items![i]["from"] is NSNull {
                        
                    } else {
                        let range_from = self.items![i]["from"] as! Int
                        text = text + setEstateLocale(name: "RENT_FROM") + " " + String(range_from) + " " + range_symbol + " "
                    }
                    
                    if self.items![i]["to"] is NSNull {
                        
                    } else {
                        let range_to = self.items![i]["to"] as! Int
                        text = text + setEstateLocale(name: "RENT_TO") + " " + String(range_to) + " " + range_symbol + " "
                    }
                    
                    if text == "" {
                        text = self.items![i]["name"] as! String
                    }
                    break
                default:
                    break
                }
                
                
                var cellWidth = self.backViewMarginLeft + self.nameLabelMarginLeft + self.backViewBorderWidth + text.size(withAttributes: [.font: UIFont(name: "Rubik-Regular", size: 14.0)!]).width + self.backViewBorderWidth + self.nameLabelMarginRight +
                self.iconArrowWidth + self.iconArrowRight + self.backViewMarginRight
                
                if Int(cellWidth) > maxRowWidth / 2 {
                    cellWidth = Double(maxRowWidth / 2)
                }
                
                allCellWidth = allCellWidth + Int(cellWidth)
            }
            let div = allCellWidth % maxRowWidth > 0 ? 1 : 0
            let mod = Int(allCellWidth / maxRowWidth)
            
            let h = Double(mod + div)
            self.collectionViewHeightConstraint.constant = CGFloat(h * cellHeight)
        }

        DispatchQueue.main.async(execute: {
            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        })
    }
    
    let collectionViewMarginRight = 0.0
    let backViewMarginTop = 0.0
    let backViewMarginBottom = 15.0
    let backViewHeight = 45.0
    let backViewMarginLeft = 20.0
    let backViewMarginRight = 0.0
    let backViewBorderWidth = 1.0
    let nameLabelMarginLeft = 16.0
    let nameLabelMarginRight = 4.0
    let iconArrowWidth = 16.0
    let iconArrowRight = 16.0
    
    var field: [String: Any]?
    var items: Array<[String: Any]>?
    var index: Int = -1
    weak var vc: EstateToRentPageViewController?
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items!.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        var text = self.items![indexPath.row]["name"] as! String
        
        switch self.items![indexPath.row]["type"] as! String {
        case "list":
            if self.items![indexPath.row]["value"] is Int {
                let items = self.items![indexPath.row]["items"] as! Array<[String: Any]>
                if items.count > 0 {
                    for k in 0...items.count - 1 {
                        if items[k]["id"] as! Int == self.items![indexPath.row]["value"] as! Int {
                            text = items[k]["name"] as! String
                        }
                    }
                }
            }
            break
        case "range":
            let range_symbol = self.items![indexPath.row]["symbol"] as! String
            text = ""
            
            if self.items![indexPath.row]["from"] is NSNull {
                
            } else {
                let range_from = self.items![indexPath.row]["from"] as! Int
                text = text + setEstateLocale(name: "RENT_FROM") + " " + String(range_from) + " " + range_symbol + " "
            }
            
            if self.items![indexPath.row]["to"] is NSNull {
                
            } else {
                let range_to = self.items![indexPath.row]["to"] as! Int
                text = text + setEstateLocale(name: "RENT_TO") + " " + String(range_to) + " " + range_symbol + " "
            }
            
            if text == "" {
                text = self.items![indexPath.row]["name"] as! String
            }
            break
        default:
            break
        }
        
        // po UIFont.fontNames(forFamilyName: "Rubik")
        var cellWidth = self.backViewMarginLeft + self.nameLabelMarginLeft + self.backViewBorderWidth + text.size(withAttributes: [.font: UIFont(name: "Rubik-Regular", size: 14.0)!]).width + self.backViewBorderWidth + self.nameLabelMarginRight + self.iconArrowWidth + self.iconArrowRight + self.backViewMarginRight
        
        let maxRowWidth = Int(UIScreen.main.bounds.width) - Int(self.collectionViewMarginRight)
        if Int(cellWidth) > maxRowWidth / 2 {
            cellWidth = Double(maxRowWidth / 2)
        }
        
        return CGSize(width: cellWidth, height: backViewMarginTop + backViewHeight + backViewMarginBottom)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! EstateToRentPageFilterListGroupCell_CollectionItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                field: self.items![indexPath.row],
                index: indexPath.row,
                vc: self.vc!
            )
        })

        return cell
    }
}

class EstateToRentPageItemCountCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentPageViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.titleLabel.text = self.field!["label"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentPageViewController?
}

class EstateToRentPageItemCell: UITableViewCell {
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
        self.vc!.can_refresh = true
        GloVar.shared.delay(openToRentItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentItemVC") as? EstateToRentItemViewController
                vc!.item_id = self.field!["id"] as? Int
                vc!.parentVC = self.vc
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
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentPageViewController) {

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
    weak var vc: EstateToRentPageViewController?
}

class EstateToRentPageNothingCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentPageViewController) {
        
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setEstateLocale(name: "NOTHING_FOUND")
        })

        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentPageViewController?
}

class EstateToRentPageEmptyCell: UITableViewCell {
    
    func refreshField(vc: EstateToRentPageViewController) {
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentPageViewController?
}

class EstateToRentPageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var myBookingButtonLabel: UILabel!
    @IBOutlet weak var filterIcon: UIImageView!
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var currentCountryTextLabel: UILabel!
    @IBOutlet weak var toggleFilterArrowImage: UIImageView!
    
    let refresh_control = UIRefreshControl()
    
    let ACTIVITY_NAME = "EstateToRentPageVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = TO_RENT_LIST_CNT
    
    var estate_counry_list = Array<[String: Any]>()
    var estate_current_country = [String: Any]()
    
    var map_objects = Array<[String: Any]>()
    var filters = Array<[String: Any]>()
    var filters_short = Array<[String: Any]>()
    var filter_is_visible = true
    var filterIsToggled = false
    
//    var usedFilters = Array<[String: Any]>()
    
    var can_refresh = true
    
    weak var mapVC: EstateToRentPageMapViewController?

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
        
        // Если пришло уведомление но приложение
        // было принудительно завершено
        DispatchQueue.main.async(execute: {
            if GloVar.shared.NOTIFICATION_BODY != nil {
                let profile = ProfileEstate()
                if profile.getCabinetToken() == "" {
                    GloVar.shared.NOTIFICATION_BODY = nil
                    return
                }
                switch GloVar.shared.NOTIFICATION_BODY!["category"] as! String {
                case "shop.yaberry.client.estate_open_my_booking_item":
                    let id: Int = GloVar.shared.NOTIFICATION_BODY!["id"] as! Int
                    let intent = self.storyboard?.instantiateViewController(withIdentifier: "EstateToRentMyBookingItemVC") as! EstateToRentMyBookingItemViewController
                    intent.item_id = id
                    self.present(intent, animated: false, completion: nil)
                    GloVar.shared.NOTIFICATION_BODY = nil
                    break
                case "shop.yaberry.client.estate_open_rent_out_item":
                    let id: Int = GloVar.shared.NOTIFICATION_BODY!["id"] as! Int
                    let intent = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemVC") as! EstateRentOutItemViewController
                    intent.item_id = id
                    self.present(intent, animated: false, completion: nil)
                    GloVar.shared.NOTIFICATION_BODY = nil
                    break
                default:
                    break
                }
            }
        })
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
    }
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            self.can_refresh = true
        }

        DispatchQueue.main.async(execute: {
            self.refresh_control.beginRefreshing()
            self.filterIsToggled = false
            self.refreshList(clear: true)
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
            GloVar.shared.go_to_estate_main_from_booking = false
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        //let country = CountryEstate() Мурат убрал так как нет раздела Аренды
        let country = Country()
        self.estate_counry_list = country.getSavedCountryList()
        self.estate_current_country = country.getCurrentCountry()
        self.changeFlag()
        
       
        // Отправляем FCM токен
        self.sendDevice()

        if GloVar.shared.estate_back_active == false {
            // Проверяем на обновление
            self.checkAppVersion()
        } 
        
        let is_authorized_notification = permissionNotificationIsAuthorized()
        if (!is_authorized_notification) {
            requestPermissionNotification(activity: self)
        }
        DispatchQueue.main.async(execute: {
            self.view.frame = GloVar.shared.main_frame!
        })
        
        if GloVar.shared.getPref(key: PREF_SHOW_ESTATE_WELCOME, def: "") == "" {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateWelcomeVC") as! EstateWelcomeViewController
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
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.filterIsToggled = false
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
    func backFunction() {
        if GloVar.shared.estate_back_active {
            self.performSegueToReturnBack()
        } else {
            exit(0)
        }
    }

    @IBOutlet weak var openMapView: RoundedUIView!
    @IBOutlet weak var onMapLabel: UILabel!
    @IBOutlet weak var mapButton: MKButton!
    @IBAction func mapButton_Click(_ sender: Any) {
        self.filterIsToggled = false
        GloVar.shared.delay(mapButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.mapVC == nil {
                    self.mapVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateToRentPageMapVC") as? EstateToRentPageMapViewController
                    self.mapVC?.parentVC = self
                    self.mapVC?.map_objects = self.map_objects
                    self.present(
                        self.mapVC!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        }
    }
    
    @IBOutlet weak var openToRentMyBookingButton: MKButton!
    @IBAction func openToRentMyBookingButton_Click(_ sender: Any) {
        GloVar.shared.delay(openToRentMyBookingButton.rippleDuration) {
            let profile = ProfileEstate()
            if profile.getCabinetToken() == "" {
                DispatchQueue.main.async(execute: {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateGuestVC") as? EstateGuestViewController
                    self.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            } else {
                DispatchQueue.main.async(execute: {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateToRentMyBookingVC") as? EstateToRentMyBookingViewController
                    self.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            }
        }
    }
    
    @IBOutlet weak var openToRentFilterButton: MKButton!
    @IBAction func openToRentFilterButton_Click(_ sender: Any) {
        self.filterIsToggled = false
        GloVar.shared.delay(openToRentFilterButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateToRentFilterVC") as? EstateToRentFilterViewController
                vc!.parentVC = self
                self.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    
    @IBOutlet weak var toggleFilterButton: MKButton!
    @IBAction func toggleFilterButton_Click(_ sender: Any) {
        GloVar.shared.delay(toggleFilterButton.rippleDuration) {
            self.filterIsToggled = true
            self.can_refresh = true
            if self.filter_is_visible {
                self.filter_is_visible = false
            } else {
                self.filter_is_visible = true
            }
            
            DispatchQueue.main.async(execute: {
                self.refreshList(clear: false)
            })
        }
    }

    @IBOutlet weak var showCountryListButton: MKButton!
    @IBAction func showCountryListButton_Click(_ sender: Any) {
        self.can_refresh = true
        self.filterIsToggled = false
//        GloVar.shared.delay(showCountryListButton.rippleDuration) {
//            
//            GloVar.shared.current_bottom_sheet_height = 300
//            
//            DispatchQueue.main.async(execute: {
//                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetCountryListVC") as! EstateBottomSheetCountryListViewController
//                smallVC.parentVC = self
//                smallVC.transitioningDelegate = self
//                smallVC.modalPresentationStyle = .custom
//                self.present(smallVC, animated: true, completion: nil)
//            })
//        }
    }
    
    func openBottomSheetList(field: [String: Any]) {
        self.filterIsToggled = false
        GloVar.shared.current_bottom_sheet_height = 400

        DispatchQueue.main.async(execute: {
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetFilterShortListVC") as! EstateBottomSheetFilterShortListViewController
            smallVC.parentVC = self
            smallVC.field = field
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
    }
    
    func openBottomSheetRange(field: [String: Any]) {
        self.filterIsToggled = false
        GloVar.shared.current_bottom_sheet_height = 320
        
        DispatchQueue.main.async(execute: {
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetFilterShortRangeVC") as! EstateBottomSheetFilterShortRangeViewController
            smallVC.parentVC = self
            smallVC.field = field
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
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "FIND_ACCOMMODATION")
            self.myBookingButtonLabel.text = setEstateLocale(name: "MY_BOOKINGS")
            self.onMapLabel.text = setEstateLocale(name: "ON_THE_MAP")
        })
    }
    
    func changeFlag() {
//        DispatchQueue.main.async(execute: {
//            let flag_url = self.estate_current_country["flag"] as! String
//            self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
//            
//            self.currentCountryTextLabel.text = self.estate_current_country["name"] as? String
//        })
        flagImage.isHidden = true
        currentCountryTextLabel.isHidden = true
        self.refreshList(clear: true)
    }

    func refreshList(clear: Bool) {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false
        if self.filterIsToggled {
            DispatchQueue.main.async(execute: {
                // Краткий фильтр
                if self.filter_is_visible {
                    self.toggleFilterArrowImage.image = UIImage(named: "icon_arrow_up_black")
                    
                } else {
                    self.toggleFilterArrowImage.image = UIImage(named: "icon_arrow_down_black")
                }
                
               
                for i in 0..<self.LIST.count {
                    if let cellType = self.LIST[i]["cell"] as? String {
                        if cellType == "filter_list_group_cell" || cellType == "filter_radio_cell" {
                            self.LIST[i]["height"] = self.filter_is_visible ? CGFloat(0) : CGFloat(0.001)
                        }
                    }
                }
                
                self.table_view.reloadData()
                self.can_refresh = true
            })
            
            
            return
        }
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.total_count = 0
            self.page_count = 0
            self.page_current = 1
            self.page_size = TO_RENT_LIST_CNT
            self.map_objects = Array<[String: Any]>()
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
        var json_request = [String: Any]()
        json_request["page_size"] = self.page_size
        json_request["page"] = self.page_current
        
        // Проверяем сохраненный фильтр
        do {
            self.filters = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_ESTATE_TO_RENT_FILTER, def: "[]"))
        } catch {
            self.filters = Array<[String: Any]>()
        }
        do {
            self.filters_short = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, def: "[]"))
        } catch {
            self.filters_short = Array<[String: Any]>()
        }
        
        var all_filter_is_null = true
        if self.filters.count > 0 {
            for i in 0...filters.count - 1 {
                switch filters[i]["type"] as! String {
                case "dictionary":
                    var dictionary_value: Int?
                    if filters[i]["id"] is NSNull {
                        dictionary_value = nil
                    } else {
                        dictionary_value = filters[i]["id"] as? Int
                        all_filter_is_null = false
                    }
                    if dictionary_value != nil {
                        let key = filters[i]["key"] as! String
                        json_request[key + "_id"] = dictionary_value
                    }
                    
                    break
                case "radio":
                    var radio_value: Int?
                    if filters[i]["value"] is NSNull {
                        radio_value = nil
                    } else {
                        radio_value = filters[i]["value"] as? Int
                        all_filter_is_null = false
                    }
                    if radio_value != nil {
                        json_request[filters[i]["key"] as! String] = radio_value
                    }
                    
                    break
                case "range":
                    var range_from: Int?
                    var range_to: Int?
                    if filters[i].keys.contains("from") {
                        if filters[i]["from"] is NSNull {
                            range_from = nil
                        } else {
                            range_from = filters[i]["from"] as? Int
                            all_filter_is_null = false
                        }
                    }
                    if filters[i].keys.contains("to") {
                        if filters[i]["to"] is NSNull {
                            range_to = nil
                        } else {
                            range_to = filters[i]["to"] as? Int
                            all_filter_is_null = false
                        }
                    }
                    var range_value = [String: Any]()
                    if range_from != nil {
                        range_value["from"] = range_from
                    }
                    if range_to != nil {
                        range_value["to"] = range_to
                    }
                    json_request[filters[i]["key"] as! String] = range_value
                    
                    break
                case "range_plus":
                    var range_plus_from: Int?
                    var range_plus_to: Int?
                    var range_plus_first: Bool?
                    var range_plus_last: Bool?
                    if filters[i].keys.contains("from") {
                        if filters[i]["from"] is NSNull {
                            range_plus_from = nil
                        } else {
                            range_plus_from = filters[i]["from"] as? Int
                            all_filter_is_null = false
                        }
                    }
                    if filters[i].keys.contains("to") {
                        if filters[i]["to"] is NSNull {
                            range_plus_to = nil
                        } else {
                            range_plus_to = filters[i]["to"] as? Int
                            all_filter_is_null = false
                        }
                    }
                    
                    // Дополнительно (первый и последний этаж)
                    if filters[i].keys.contains("non_first") {
                        if filters[i]["non_first"] is NSNull {
                            range_plus_first = nil
                        } else {
                            range_plus_first = filters[i]["non_first"] as? Bool
                            all_filter_is_null = false
                        }
                    }
                    if filters[i].keys.contains("non_last") {
                        if filters[i]["non_last"] is NSNull {
                            range_plus_last = nil
                        } else {
                            range_plus_last = filters[i]["non_last"] as? Bool
                            all_filter_is_null = false
                        }
                    }
                    
                    var range_plus_value = [String: Any]()
                    if range_plus_from != nil {
                        range_plus_value["from"] = range_plus_from
                    }
                    if range_plus_to != nil {
                        range_plus_value["to"] = range_plus_to
                    }
                    if range_plus_first != nil {
                        range_plus_value["non_first"] = range_plus_first
                    }
                    if range_plus_last != nil {
                        range_plus_value["non_last"] = range_plus_last
                    }
                    json_request[filters[i]["key"] as! String] = range_plus_value
                    
                    break
                case "counter":
                    var counter_value = 0
                    if (
                        filters[i]["value"] is Int &&
                        filters[i]["value"] as! Int != 0
                    ) {
                        counter_value = filters[i]["value"] as! Int
                        all_filter_is_null = false
                    }
                    if counter_value > 0 {
                        json_request[filters[i]["key"] as! String] = counter_value
                    }
                    break
                case "list_group":
                    if filters[i]["value"] is NSNull {
                        
                    } else {
                        let value = filters[i]["value"] as! Array<Int>
                        if value.count > 0 {
                            all_filter_is_null = false
                        }
                        json_request[filters[i]["key"] as! String] = value
                    }
                    break
                default:
                    break
                }
            }
        }
        if self.filters_short.count > 0 {
            for i in 0...self.filters_short.count - 1 {
                if let type = self.filters_short[i]["type"] as? String {
                    switch type {
                    case "radio":
                        var radio_value: Int = 0
                        if self.filters_short[i]["value"] is NSNull {
                            
                        } else {
                            radio_value = self.filters_short[i]["value"] as! Int
                            all_filter_is_null = false
                        }
                        if radio_value > 0 {
                            json_request[self.filters_short[i]["key"] as! String] = radio_value
                        }
                        
                        break
                    case "list_group":
                        if let items = self.filters_short[i]["items"] as? Array<[String: Any]> {
                            if items.count > 0 {
                                for j in 0...items.count - 1 {
                                    switch items[j]["type"] as! String {
                                    case "list":
                                        var list_group_value: Int = 0
                                        if items[j]["value"] is NSNull {
                                            
                                        } else {
                                            list_group_value = items[j]["value"] as! Int
                                            all_filter_is_null = false
                                        }
                                        if list_group_value > 0 {
                                            json_request[items[j]["key"] as! String] = list_group_value
                                        }
                                        
                                        break
                                    case "range":
                                        var range_from: Int?
                                        var range_to: Int?
                                        if items[j].keys.contains("from") {
                                            if items[j]["from"] is NSNull {
                                                range_from = nil
                                            } else {
                                                range_from = items[j]["from"] as? Int
                                                all_filter_is_null = false
                                            }
                                        }
                                        if items[j].keys.contains("to") {
                                            if items[j]["to"] is NSNull {
                                                range_to = nil
                                            } else {
                                                range_to = items[j]["to"] as? Int
                                                all_filter_is_null = false
                                            }
                                        }
                                        var range_value = [String: Any]()
                                        if range_from != nil {
                                            range_value["from"] = range_from
                                        }
                                        if range_to != nil {
                                            range_value["to"] = range_to
                                        }
                                        json_request[items[j]["key"] as! String] = range_value
                                        
                                        break
                                    default:
                                        break
                                    }
                                }
                            }
                        }
                        break
                    default:
                        break
                    }
                }
            }
        }
        
        // Город: если пользователь специально выбрал город в фильтре во время этой сессии — используем его.
        // Иначе (или при старте приложения) — берем city_id из основного адреса доставки (геолокации/текущего адреса).
        if let selectedCityId = GloVar.shared.estate_filter_selected_city_id {
            json_request["city_id"] = selectedCityId
        } else {
            let geo = Geo()
            let address = geo.getDefaultDeliveryAddress()
            if let defaultCityId = address["city_id"], !(defaultCityId is NSNull) {
                json_request["city_id"] = defaultCityId
            } else {
                json_request.removeValue(forKey: "city_id")
            }
        }
        
        // Иконка наличия фильтра
        DispatchQueue.main.async(execute: {
            if all_filter_is_null {
                self.filterIcon.image = UIImage(named: "icon_filter_black_unactive")
            } else {
                self.filterIcon.image = UIImage(named: "icon_filter_black_active")
            }
        })
        
        let estate = Estate()
        estate.getToRentListFromServer(
            activity: self,
            params: json_request,
            success: { estate_data in
                DispatchQueue.main.async(execute: {
                    
                    let estate_list = estate_data["items"] as! Array<[String: Any]>
                    
                    self.total_count = estate_data["total_count"] as! Int
                    self.page_count = estate_data["page_count"] as! Int
                    self.page_current = estate_data["page_current"] as! Int
                    self.page_size = estate_data["page_size"] as! Int
                    
                    let favorite = FavoriteEstate()
                    let favorite_list = favorite.getSavedFavoriteList()
                    
                    self.filters = estate_data["filters"] as! Array<[String: Any]>
                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.filters)!)
                    self.filters_short = estate_data["filters_short"] as! Array<[String: Any]>
                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: array_to_json_str(from: self.filters_short)!)
                    
                    // Краткий фильтр
                    if self.filter_is_visible {
                        self.toggleFilterArrowImage.image = UIImage(named: "icon_arrow_up_black")
                        
                        if self.filters_short.count > 0 {
                            for i in 0...self.filters_short.count - 1 {
                                switch self.filters_short[i]["type"] as! String {
                                case "radio":
                                    
                                    let filter_radio_row = [
                                        "cell": "filter_radio_cell",
                                        "height": CGFloat(0),
                                        "field": self.filters_short[i]
                                    ] as! [String: Any]
                                    self.LIST.append(filter_radio_row)
                                    
                                    break
                                case "list_group":
                                    
                                    let filter_list_group_row = [
                                        "cell": "filter_list_group_cell",
                                        "height": CGFloat(0),
                                        "field": self.filters_short[i]
                                    ] as! [String: Any]
                                    self.LIST.append(filter_list_group_row)
                                    
                                    break
                                default:
                                    break
                                }
                            }
                        }
                    } else {
                        self.toggleFilterArrowImage.image = UIImage(named: "icon_arrow_down_black")
                        
                        if self.filters_short.count > 0 {
                            for i in 0...self.filters_short.count - 1 {
                                switch self.filters_short[i]["type"] as! String {
                                case "radio":
                                    
                                    let filter_radio_row = [
                                        "cell": "filter_radio_cell",
                                        "height": CGFloat(0.001),
                                        "field": self.filters_short[i]
                                    ] as! [String: Any]
                                    self.LIST.append(filter_radio_row)
                                    
                                    break
                                case "list_group":
                                    
                                    let filter_list_group_row = [
                                        "cell": "filter_list_group_cell",
                                        "height": CGFloat(0.001),
                                        "field": self.filters_short[i]
                                    ] as! [String: Any]
                                    self.LIST.append(filter_list_group_row)
                                    
                                    break
                                default:
                                    break
                                }
                            }
                        }
                    }
                    
                    //Мурат
                    self.total_count  = estate_list.count
                    
                    // Количество записей
                    var total_count_text = setEstateLocale(name: "NUMBER_OF_ADS_FOUND")
                    total_count_text = total_count_text.replacingOccurrences(of: "{number}", with: String(self.total_count))
                    let item_count_row = [
                        "cell": "item_count_cell",
                        "height": CGFloat(0),
                        "label": total_count_text
                    ] as! [String: Any]
                    self.LIST.append(item_count_row)
                    
                    // Ничего не найдено
                    if self.total_count == 0 {
                        let nothing_row = [
                            "cell": "nothing_cell",
                            "height": CGFloat(150)
                        ] as! [String: Any]
                        self.LIST.append(nothing_row)
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            
                            ProgressHUD.dismiss()
                        })
                        
                        self.can_refresh = true
                        return
                    }
                    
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
                                self.map_objects.append(estate_list_with_favorite[i])
                            }
                        } else {
                            for i in 0...estate_list_with_favorite.count - 1 {
                                estate_list_with_favorite[i]["cell"] = "item_cell"
                                estate_list_with_favorite[i]["height"] = CGFloat(0)
                                estate_list_with_favorite[i]["favorite"] = false
                                self.LIST.append(estate_list_with_favorite[i])
                                self.map_objects.append(estate_list_with_favorite[i])
                            }
                        }
                    }
                    
                    // Пустое поле для конца списка
                    let empty_row = [
                        "cell": "empty_cell",
                        "height": CGFloat(120)
                    ] as! [String: Any]
                    self.LIST.append(empty_row)
                    
                    ProgressHUD.dismiss()
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                })
            },
            error: { error in
                DispatchQueue.main.async(execute: {
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func sendDevice() {
        /*
        var send = false
        if GloVar.shared.getPref(key: PREF_ESTATE_DEVICE_ID_IS_NEW, def: "") == "1" {
            send = true
        } else {
            if GloVar.shared.getPref(key: PREF_ESTATE_DEVICE_CABINET_ID, def: "") != GloVar.shared.getPref(key: PREF_ESTATE_CABINET_TOKEN, def: "") {
                send = true
            }
        }
        if send {
            
            let device = DeviceEstate()
            let device_id = device.getDeviceId()
            
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                device.sendDeviceToServer(
                    activity: self,
                    params: params,
                    success: { result in
                        GloVar.shared.setPref(key: PREF_ESTATE_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_ESTATE_CABINET_TOKEN, def: ""))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_ESTATE_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_ESTATE_CABINET_TOKEN, def: ""))
        }
         */
    }
    
    /*
    func correctVersion(ver: String) -> String {

        var ver_str = ver
        let separated: [String] = ver_str.components(separatedBy: ".")
        if separated.count == 1 {
            ver_str = "1.0.000"
        } else if separated.count == 2 {
            var two = ""
            if separated[1].count == 1 {
                two = "00" + separated[1]
            } else if separated[1].count == 2 {
                two = "0" + separated[1]
            } else {
                two = separated[1]
            }
            ver_str = separated[0] + "." + two + "." + "000"
        } else {
            var two = ""
            if separated[1].count == 1 {
                two = "00" + separated[1]
            } else if separated[1].count == 2 {
                two = "0" + separated[1]
            } else {
                two = separated[1]
            }
            
            var three = ""
            if separated[2].count == 1 {
                three = "00" + separated[2]
            } else if separated[2].count == 2 {
                three = "0" + separated[2]
            } else {
                three = separated[2]
            }
            
            
            ver_str = separated[0] + "." + two + "." + three
        }
        
        return ver_str
    }
         
          */
    func checkAppVersion() {
        /*
        let settings = SettingsEstate()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: { settings_data in
                
                let app_version = Int(self.correctVersion(ver: FULL_APP_VERSION).replacingOccurrences(of: ".", with: ""))!
                let server_app_version = Int(self.correctVersion(ver: (settings_data["ios_version"] as! String)).replacingOccurrences(of: ".", with: ""))!
                
                GloVar.shared.SETTINGS_ESTATE = settings_data
                DispatchQueue.main.async(execute: {
                    self.refreshList(clear: true)
                })

                if server_app_version > app_version {
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setEstateLocale(name: "WARNING"),
                            message: setEstateLocale(name: "ALERT_APP_UPDATE"),
                            preferredStyle: .alert
                        )
                        let laterAction = UIAlertAction(
                            title: setEstateLocale(name: "LATER"),
                            style: .default,
                            handler: { _ in
                                
                            }
                        )
                        let settingsAction = UIAlertAction(
                            title: setEstateLocale(name: "TO_UPDATE"),
                            style: .default,
                            handler: { _ in
                                if let url = URL(string: settings_data["ios_link"] as! String) {
                                    
                                    DispatchQueue.main.async(execute: {
                                        UIApplication.shared.open(url)
                                    })
                                }
                            }
                        )
                        alert.addAction(laterAction)
                        alert.addAction(settingsAction)
                        self.present(alert, animated: true, completion: nil)
                    })
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
         */
    }
    
    func getSettingsEstateFromServer() {
        let settings = SettingsEstate()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS_ESTATE = settings_data
                
                self.getLanguageListEstateFromServer()
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getLanguageListEstateFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                // Установка языка страны по умолчанию
                if lang_data.count > 0 {
                    for i in 0...lang_data.count - 1 {
                        if lang_data[i]["default"] as! Bool {
                                             
                            language.setCurrentLanguage(language_json: lang_data[i])
                            
                            // Устанавливаем новый язык
                            let new_lang = lang_data[i]["url"] as! String
                            LanguageManager.setAppleLanguageTo(lang: new_lang)
                            GloVar.shared.setCurrentLocale(locale: new_lang)
                            // Возвращаем событие смены языка
                            let nc = NotificationCenter.default
                            let dataToSend = [
                                "answer": new_lang
                            ]
                            nc.post(name: NSNotification.Name(BROADCAST_ESTATE_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                            
                            break
                        }
                    }
                }

            },
            error: {error in
                self.showErrorAlert(error: error)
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
        
//        if self.LIST[indexPath.row]["height"] as! CGFloat > 0 {
//            return self.LIST[indexPath.row]["height"] as! CGFloat
//        } else {
//            return UITableView.automaticDimension
//        } Мурат
        // ✅ Безопасно — используйте as?
        if let height = self.LIST[indexPath.row]["height"] as? CGFloat, height > 0 {
            return height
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
        case "filter_radio_cell":
            (cell as! EstateToRentPageFilterRadioCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "filter_list_group_cell":
            (cell as! EstateToRentPageFilterListGroupCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "item_count_cell":
            (cell as! EstateToRentPageItemCountCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "item_cell":
            (cell as! EstateToRentPageItemCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "nothing_cell":
            (cell as! EstateToRentPageNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "empty_cell":
            (cell as! EstateToRentPageEmptyCell).refreshField(vc: self)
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
                self.filterIsToggled = false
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

extension EstateToRentPageViewController: BonsaiControllerDelegate {
    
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
