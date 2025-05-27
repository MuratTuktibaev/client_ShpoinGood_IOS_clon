//
//  PointTwoLevel.swift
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

class PointTwoLevelMinCostDeliveryCell: UITableViewCell {
    @IBOutlet weak var minCostView: RoundedUIView!
    @IBOutlet weak var minCostHeaderLabel: UILabel!
    @IBOutlet weak var minCostValueLabel: UILabel!
    @IBOutlet weak var deliveryView: RoundedUIView!
    @IBOutlet weak var deliveryHeaderLabel: UILabel!
    @IBOutlet weak var deliveryValueLabel: UILabel!
    @IBOutlet weak var timeView: RoundedUIView!
    @IBOutlet weak var timeHeaderLabel: UILabel!
    @IBOutlet weak var timeValueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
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
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelCloseCell: UITableViewCell {
    @IBOutlet weak var pointCloseLabel: UILabel!
    
    func refreshField() {
        DispatchQueue.main.async(execute: {
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED_NEW")
        })
    }
}

class PointTwoLevelSearchOfferCell: UITableViewCell, UITextFieldDelegate {
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.vc?.offer_name = self.textField.text!
    }
    @IBOutlet weak var clearTextFieldButton: MKButton!
    @IBAction func clearTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(clearTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.textField.text = ""
                self.vc?.offer_name = ""
                self.vc!.refreshPoint()
            })
        }
    }
    @IBOutlet weak var searchTextFieldButton: MKButton!
    @IBAction func searchTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.refreshPoint()
            })
        }
    }
    
    @IBAction func tfdidEndediting(_ sender: Any) {
//        if !(textField.text?.isEmpty ?? true) {
//            DispatchQueue.main.async(execute: {
//                self.vc!.refreshPoint()
//            })
//        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if !(textField.text?.isEmpty ?? true) {
            DispatchQueue.main.async {
                self.vc!.refreshPoint()
            }
        }
        textField.resignFirstResponder() // Скрыть клавиатуру после нажатия
        return true
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.textField.text = field["text"] as? String
            self.textField.attributedPlaceholder = NSAttributedString(string: field["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 80, height: self.textField.frame.height))
            self.textField.rightView = paddingRightView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingLeftView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
            self.textField.returnKeyType = .search
            self.textField.delegate = self
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelBannerItemCell: UICollectionViewCell {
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
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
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
    weak var vc: PointTwoLevelViewController?
}
class PointTwoLevelBannerCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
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
    weak var vc: PointTwoLevelViewController?
    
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
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "banner_item_cell", for: indexPath) as! PointTwoLevelBannerItemCell
        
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

struct PointTwoLevelInfiniteCatalog {
    var field: [String: Any]?
    weak var vc: PointTwoLevelViewController?
}
extension PointTwoLevelInfiniteCatalog: InfiniteScollingData {}
class PointTwoLevelInfinityCatalogItemCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var catalogNameLabel: UILabel!
    @IBOutlet weak var catalogButton: MKButton!
    @IBAction func catalogButton_Click(_ sender: Any) {
        GloVar.shared.delay(catalogButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.current_catalog_id = self.field!["id"] as! Int
                if self.field!["name"] as! String == setLocale(name: "ALL") {
                    self.vc!.current_catalog_name = setLocale(name: "SECTIONS")
                    self.vc!.current_catalog_id = 0
                } else {
                    self.vc!.current_catalog_name = self.field!["name"] as! String
                    self.vc!.current_catalog_id = self.field!["id"] as! Int
                }
                // Очищаем строку поиска
                //self.vc?.offer_name = ""
                self.vc!.refreshPoint()
            })
        }
    }
    
    func refreshField(field: [String: Any], vc: PointTwoLevelViewController) {
        
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.catalogNameLabel.text = self.field!["name"] as? String
            
            if self.field!["id"] as! Int == self.vc!.current_catalog_id {
                
                self.backView.backgroundColor = COLOR_APP_PURPLE
                self.catalogNameLabel.textColor = COLOR_APP_WHITE
            } else {
                self.backView.backgroundColor = COLOR_APP_WHITE
                self.catalogNameLabel.textColor = COLOR_APP_TEXT_DARK
            }
        })
    }
    
    var field: [String: Any]?
    weak var vc: PointTwoLevelViewController?
}
class PointTwoLevelInfinityCatalogCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate, InfiniteScrollingBehaviourDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    var infiniteScrollingBehaviour: InfiniteScrollingBehaviour!
    var CATALOG_LIST: Array<PointTwoLevelInfiniteCatalog> = Array<PointTwoLevelInfiniteCatalog>()
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.collectionView.delegate = self
            self.initInfinityCatalog()
            
            //let configuration = CollectionViewConfiguration(layoutType: .fixedSize(sizeValue: 44, lineSpacing: 10), scrollingDirection: .horizontal)
            let configuration = CollectionViewConfiguration(layoutType: .numberOfCellOnScreen(5), scrollingDirection: .horizontal)
            self.infiniteScrollingBehaviour = InfiniteScrollingBehaviour(withCollectionView: self.collectionView, andData: self.CATALOG_LIST, delegate: self, configuration: configuration)
            
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                //layout.scrollDirection = .horizontal
                layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
                layout.invalidateLayout()
            }
            
            self.infiniteScrollingBehaviour.reload(withData: self.CATALOG_LIST)
            //self.infiniteScrollingBehaviour.scroll(toElementAtIndex: 0)
        })
        
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointTwoLevelViewController?
    
    func initInfinityCatalog() {
        self.CATALOG_LIST = Array<PointTwoLevelInfiniteCatalog>()
        
        let data = self.field!["catalog_list"] as! Array<[String: Any]>
        if data.count > 0 {
            var catalog_all: PointTwoLevelInfiniteCatalog = PointTwoLevelInfiniteCatalog()
            catalog_all.field = [
                "id": 0,
                "name": setLocale(name: "ALL"),
                "image": ""
            ]
            self.CATALOG_LIST.append(catalog_all)
            
            for i in 0...data.count - 1 {
                var catalog: PointTwoLevelInfiniteCatalog = PointTwoLevelInfiniteCatalog()
                catalog.field = data[i]
                self.CATALOG_LIST.append(catalog)
            }
            
            self.collectionView.isHidden = false
        } else {
            var catalog_all: PointTwoLevelInfiniteCatalog = PointTwoLevelInfiniteCatalog()
            catalog_all.field = [
                "id": 0,
                "name": setLocale(name: "ALL"),
                "image": ""
            ]
            self.CATALOG_LIST.append(catalog_all)
            self.collectionView.isHidden = true
        }
    }
    
    func configuredCell(forItemAtIndexPath indexPath: IndexPath, originalIndex: Int, andData data: InfiniteScollingData, forInfiniteScrollingBehaviour behaviour: InfiniteScrollingBehaviour) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "catalog_item_cell", for: indexPath) as? PointTwoLevelInfinityCatalogItemCell
        
        cell?.refreshField(
            field: (data as! PointTwoLevelInfiniteCatalog).field!,
            vc: self.vc!
        )
        
        return cell!
    }
    
    /*
     func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
     
     var index = indexPath.row
     while index >= self.CATALOG_LIST.count {
     index = index - self.CATALOG_LIST.count
     }
     let lb = UILabel()
     lb.text = self.CATALOG_LIST[index].field!["name"] as? String
     lb.font = UIFont.init(name: "Rubik", size: 14)
     lb.sizeToFit()
     let width = lb.frame.size.width + 16
     return CGSize(width: width, height: 44)
     }
     */
}

class PointTwoLevelCatalogNameCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.vc!.current_catalog_name
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelTwoCatalogCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.image_1.cancelLoadingImage()
        self.image_2.cancelLoadingImage()
    }
    
    @IBOutlet weak var back_1: RoundedUIView!
    @IBOutlet weak var image_1: DownloadableImageView!
    @IBOutlet weak var name_1: UILabel!
    @IBOutlet weak var button_1: MKButton!
    @IBAction func button_1_Click(_ sender: Any) {
        GloVar.shared.delay(button_1.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.vc!.current_catalog_id == 0 {
                    self.vc!.current_catalog_id = self.field_1!["id"] as! Int
                    self.vc!.current_catalog_name = self.field_1!["name"] as! String
                    self.vc!.refreshPoint()
                } else {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelChildrenVC") as! PointTwoLevelChildrenViewController
                    vc.current_point_id = self.vc!.point_id
                    vc.current_catalog_id = self.field_1!["id"] as? Int
                    vc.current_catalog_name = self.field_1!["name"] as! String
                    vc.offer_name = self.vc!.offer_name
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        }
    }
    func refreshField_1(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field_1 = field
        self.index_1 = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Картинка
            self.prepareForReuse()
            let frame = self.image_1.frame
            self.image_1.downloadToTableView(
                at: self,
                urlStr: self.field_1!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_1.layer.cornerRadius = 12
            self.image_1.layer.masksToBounds = true
            
            // Наименование
            self.name_1.text = self.field_1!["name"] as? String
            
            self.back_2.isHidden = true
        })
    }
    var field_1: [String: Any]?
    var index_1: Int = -1
    
    @IBOutlet weak var back_2: RoundedUIView!
    @IBOutlet weak var image_2: DownloadableImageView!
    @IBOutlet weak var name_2: UILabel!
    @IBOutlet weak var button_2: MKButton!
    @IBAction func button_2_Click(_ sender: Any) {
        GloVar.shared.delay(button_2.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.vc!.current_catalog_id == 0 {
                    self.vc!.current_catalog_id = self.field_2!["id"] as! Int
                    self.vc!.current_catalog_name = self.field_2!["name"] as! String
                    self.vc!.refreshPoint()
                } else {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelChildrenVC") as! PointTwoLevelChildrenViewController
                    vc.current_point_id = self.vc!.point_id
                    vc.current_catalog_id = self.field_2!["id"] as? Int
                    vc.current_catalog_name = self.field_2!["name"] as! String
                    vc.offer_name = self.vc!.offer_name
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        }
    }
    func refreshField_2(field: [String: Any], index: Int) {
        
        self.field_2 = field
        self.index_2 = index
        
        DispatchQueue.main.async(execute: {
            let frame = self.image_2.frame
            self.image_2.downloadToTableView(
                at: self,
                urlStr: self.field_2!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_2.layer.cornerRadius = 12
            self.image_2.layer.masksToBounds = true
            
            // Наименование
            self.name_2.text = self.field_2!["name"] as? String
            
            self.back_2.isHidden = false
        })
    }
    var field_2: [String: Any]?
    var index_2: Int = -1
    
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelTwoOfferCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.image_1.cancelLoadingImage()
        self.image_2.cancelLoadingImage()
    }
    
    @IBOutlet weak var back_1: RoundedUIView!
    @IBOutlet weak var image_1: DownloadableImageView!
    @IBOutlet weak var price_1: UILabel!
    @IBOutlet weak var name_1: UILabel!
    @IBOutlet weak var quantity_1: UILabel!
    @IBOutlet weak var offer_button_1: MKButton!
    @IBAction func offer_button_1_Click(_ sender: Any) {
        GloVar.shared.delay(self.offer_button_1.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.field_1!["has_variants"] as! Bool {
                    let indexPath = IndexPath(row: self.index_1, section: 0)
                    self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                    vc.current_point = self.vc!.current_point
                    vc.current_offer = self.field_1
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                } else {
                    GloVar.shared.delay(self.offer_button_1.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_1!, index: self.index_1)
                    }
                }
            })
        }
    }
    @IBOutlet weak var button_1_Label: UILabel!
    @IBOutlet weak var button_1: MKButton!
    @IBAction func button_1_Click(_ sender: UIButton) {
        GloVar.shared.delay(self.button_1.rippleDuration) {
            if (
                self.vc!.current_point!["has_delivery"] as! Bool &&
                self.vc!.current_point!["zone_status"] as! String == "out"
            ) {
                self.vc!.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            
            DispatchQueue.main.async(execute: {
                if sender.tag == 999 {
                    if self.field_1!["has_variants"] as! Bool {
                        let indexPath = IndexPath(row: self.index_1, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                        self.vc!.openBasketVC()
                    } else {
                        GloVar.shared.delay(self.offer_button_1.rippleDuration) {
                            self.vc!.openOfferBottomSheet(field: self.field_1!, index: self.index_1)
                        }
                    }
                    
                    return
                }
                
                if self.field_1!["has_variants"] as! Bool {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                    vc.current_point = self.vc!.current_point
                    vc.current_offer = self.field_1
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                    
                    // Очищаем строку поиска
                    //self.vc?.offer_name = ""
                    //self.vc!.refreshPoint()
                    
                } else {
                    var fl = self.field_1!
                    fl.removeValue(forKey: "cell")
                    fl.removeValue(forKey: "height")
                    let order = Order()
                    if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                        let randomIdentityForCombo = Int.random(in: 1...9999999999)
                        fl["randomIdentityForCombo"] = randomIdentityForCombo
                    }
                    
                    let recommendations_type = self.field_1!["recommendations_type"] as? String ?? "add"
                    let needToReplace = (recommendations_type != "add")
                    

                    
                    if let recommendations = self.field_1!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                        let recVC = BottomSheetRecommendationsVC(recommendations)
                        recVC.addNewProduct = { [weak self] product in
                            guard let self = self else { return }
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: product.toDictionary()) { _ in
                                    self.vc!.refreshBasketLine()
                                }
                        }
                        
                        recVC.noThanks = { [weak self] in
                            guard let self = self else { return }
                            
                            if needToReplace {
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: fl, completion: { button_text in
                                        self.button_1_Label.text = button_text
                                        
                                        
                                        
                                        if self.field_1!["variants_type"] as! String == "combo" {
                                            self.button_1_Minus.isHidden = true
                                            self.button_1_Plus.isHidden = true
                                            self.button_1_MinusImage.isHidden = true
                                            self.button_1_PlusImage.isHidden = true
                                            
                                            self.button_1.tag = 999
                                            
                                            self.vc!.refreshBasketLine()
                                            
                                            return
                                        }
                                        
                                        self.button_1.tag = 111
                                        if button_text == setLocale(name: "INTO_BASKET") {
                                            self.button_1_Minus.isHidden = true
                                            self.button_1_Plus.isHidden = true
                                            self.button_1_MinusImage.isHidden = true
                                            self.button_1_PlusImage.isHidden = true
                                        } else {
                                            self.button_1_Minus.isHidden = false
                                            self.button_1_Plus.isHidden = false
                                            self.button_1_MinusImage.isHidden = false
                                            self.button_1_PlusImage.isHidden = false
                                        }
                                        
                                        self.vc!.refreshBasketLine()
                                    })
                                
                            }
                            
                        }
                        
                        if !needToReplace {
                            
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: fl, completion: { button_text in
                                    self.button_1_Label.text = button_text
                                    
                                    
                                    
                                    if self.field_1!["variants_type"] as! String == "combo" {
                                        self.button_1_Minus.isHidden = true
                                        self.button_1_Plus.isHidden = true
                                        self.button_1_MinusImage.isHidden = true
                                        self.button_1_PlusImage.isHidden = true
                                        
                                        self.button_1.tag = 999
                                        
                                        self.vc!.refreshBasketLine()
                                        
                                        return
                                    }
                                    
                                    self.button_1.tag = 111
                                    if button_text == setLocale(name: "INTO_BASKET") {
                                        self.button_1_Minus.isHidden = true
                                        self.button_1_Plus.isHidden = true
                                        self.button_1_MinusImage.isHidden = true
                                        self.button_1_PlusImage.isHidden = true
                                    } else {
                                        self.button_1_Minus.isHidden = false
                                        self.button_1_Plus.isHidden = false
                                        self.button_1_MinusImage.isHidden = false
                                        self.button_1_PlusImage.isHidden = false
                                    }
                                    
                                    self.vc!.refreshBasketLine()
                                })
                        }
                        
                        self.vc!.presentPanModal(recVC)
                    } else {
                        
                        
                        order.addItemToBasket(
                            activity: self.vc!,
                            point: self.vc!.current_point!,
                            offer: fl, completion: { button_text in
                                self.button_1_Label.text = button_text
                                
                                
                                
                                if self.field_1!["variants_type"] as! String == "combo" {
                                    self.button_1_Minus.isHidden = true
                                    self.button_1_Plus.isHidden = true
                                    self.button_1_MinusImage.isHidden = true
                                    self.button_1_PlusImage.isHidden = true
                                    
                                    self.button_1.tag = 999
                                    
                                    self.vc!.refreshBasketLine()
                                    
                                    return
                                }
                                
                                self.button_1.tag = 111
                                if button_text == setLocale(name: "INTO_BASKET") {
                                    self.button_1_Minus.isHidden = true
                                    self.button_1_Plus.isHidden = true
                                    self.button_1_MinusImage.isHidden = true
                                    self.button_1_PlusImage.isHidden = true
                                } else {
                                    self.button_1_Minus.isHidden = false
                                    self.button_1_Plus.isHidden = false
                                    self.button_1_MinusImage.isHidden = false
                                    self.button_1_PlusImage.isHidden = false
                                }
                                
                                self.vc!.refreshBasketLine()
                            })
                    }
                    
                }
            })
            
        }
    }
    @IBOutlet weak var button_1_MinusImage: UIImageView!
    @IBOutlet weak var button_1_Minus: MKButton!
    @IBAction func button_1_Minus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_1_Minus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_1!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl
                )
                self.button_1_Label.text = button_text
                if button_text == setLocale(name: "INTO_BASKET") {
                    self.button_1_Minus.isHidden = true
                    self.button_1_Plus.isHidden = true
                    self.button_1_MinusImage.isHidden = true
                    self.button_1_PlusImage.isHidden = true
                }
                
                self.vc!.refreshBasketLine()
            })
        }
    }
    @IBOutlet weak var button_1_PlusImage: UIImageView!
    @IBOutlet weak var button_1_Plus: MKButton!
    @IBAction func button_1_Plus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_1_Plus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_1!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                    let randomIdentityForCombo = Int.random(in: 1...9999999999)
                    fl["randomIdentityForCombo"] = randomIdentityForCombo
                }
                
                order.addItemToBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl, completion: { button_text in
                        self.button_1_Label.text = button_text
                        
                        self.vc!.refreshBasketLine()
                    })
                
            })
        }
    }
    func refreshField_1(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field_1 = field
        self.index_1 = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Картинка
            self.prepareForReuse()
            let frame = CGRect(
                x: self.image_1.frame.minX,
                y: self.image_1.frame.minY,
                width: self.back_1.frame.width,
                height: self.back_1.frame.width
            )
            self.image_1.downloadToTableView(
                at: self,
                urlStr: self.field_1!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_1.layer.cornerRadius = 12
            self.image_1.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            //self.price_1.text = String(format: "%g", self.field_1!["price"] as! Double) + symbol Мурат заменил так как меняет формат цифр
            self.price_1.text  = String(format: "%.0f", self.field_1!["price"] as! Double) + symbol
            // Наименование
            self.name_1.text = self.field_1!["name"] as? String
            // Вес/Объем
            if self.field_1!["show_quantity"] as! Bool {
                if self.field_1!["unit"] is NSNull {
                    self.quantity_1.text = ""
                } else {
                    let unit = self.field_1!["unit"] as! String
                    self.quantity_1.text = String(format: "%g", self.field_1!["quantity"] as! Double) + " " + unit
                }
            } else {
                self.quantity_1.text = ""
            }
            
            
            // Кнопка
            if self.field_1!["has_variants"] as! Bool {
                self.button_1_Label.text = setLocale(name: "DETAILS")
                self.button_1_Minus.isHidden = true
                self.button_1_Plus.isHidden = true
                self.button_1_MinusImage.isHidden = true
                self.button_1_PlusImage.isHidden = true
            } else {
                let order = Order()
                
                var count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_1!["id"] as! Int)
                if self.field_1!["variants_type"] as! String == "combo" {
                    
                    count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_1!["id"] as! Int)
                }
                
                //let price = String(format: "%g", self.field_1!["price"] as! Double) Мурат заменил так как меняет формат цифр
                let price  = String(format: "%.0f", self.field_1!["price"] as! Double) + symbol
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                var txt = String(count) + " | " + price + " " + symbol
                
                if count > 0 {
                    if self.field_1!["variants_type"] as! String == "combo" {
                        txt = String(count) + " | " + setLocale(name: "INTO_BASKET")
                        self.button_1_Label.text = txt
                        self.button_1.tag = 999
                        self.button_1_Minus.isHidden = true
                        self.button_1_Plus.isHidden = true
                        self.button_1_MinusImage.isHidden = true
                        self.button_1_PlusImage.isHidden = true
                    } else {
                        self.button_1_Label.text = txt
                        self.button_1.tag = 111
                        self.button_1_Minus.isHidden = false
                        self.button_1_Plus.isHidden = false
                        self.button_1_MinusImage.isHidden = false
                        self.button_1_PlusImage.isHidden = false
                    }
                } else {
                    self.button_1.tag = 111
                    self.button_1_Label.text = setLocale(name: "INTO_BASKET")
                    self.button_1_Minus.isHidden = true
                    self.button_1_Plus.isHidden = true
                    self.button_1_MinusImage.isHidden = true
                    self.button_1_PlusImage.isHidden = true
                }
            }
            
            self.back_2.isHidden = true
        })
    }
    var field_1: [String: Any]?
    var index_1: Int = -1
    
    @IBOutlet weak var back_2: RoundedUIView!
    @IBOutlet weak var image_2: DownloadableImageView!
    @IBOutlet weak var price_2: UILabel!
    @IBOutlet weak var name_2: UILabel!
    @IBOutlet weak var quantity_2: UILabel!
    @IBOutlet weak var offer_button_2: MKButton!
    @IBAction func offer_button_2_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_2.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.field_2!["has_variants"] as! Bool {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                    vc.current_point = self.vc!.current_point
                    vc.current_offer = self.field_2
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                } else {
                    let indexPath = IndexPath(row: self.index_2, section: 0)
                    self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    GloVar.shared.delay(self.button_2.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_2!, index: self.index_2)
                    }
                }
            })
        }
    }
    @IBOutlet weak var button_2_Label: UILabel!
    @IBOutlet weak var button_2: MKButton!
    @IBAction func button_2_Click(_ sender: UIButton) {
        GloVar.shared.delay(self.button_2.rippleDuration) {
            if (
                self.vc!.current_point!["has_delivery"] as! Bool &&
                self.vc!.current_point!["zone_status"] as! String == "out"
            ) {
                self.vc!.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            DispatchQueue.main.async(execute: {
                if sender.tag == 999 {
                    if self.field_2!["has_variants"] as! Bool {
                        let indexPath = IndexPath(row: self.index_2, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                        self.vc!.openBasketVC()
                    } else {
                        GloVar.shared.delay(self.offer_button_2.rippleDuration) {
                            self.vc!.openOfferBottomSheet(field: self.field_2!, index: self.index_2)
                        }
                    }
                    
                    return
                }
                
                if self.field_2!["has_variants"] as! Bool {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                    vc.current_point = self.vc!.current_point
                    vc.current_offer = self.field_2
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                    
                    // Очищаем строку поиска
                    //self.vc?.offer_name = ""
                    //self.vc!.refreshPoint()
                    
                } else {
                    var fl = self.field_2!
                    fl.removeValue(forKey: "cell")
                    fl.removeValue(forKey: "height")
                    let order = Order()
                    if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                        let randomIdentityForCombo = Int.random(in: 1...9999999999)
                        fl["randomIdentityForCombo"] = randomIdentityForCombo
                    }
                    let recommendations_type = self.field_2!["recommendations_type"] as? String ?? "add"
                    let needToReplace = (recommendations_type != "add")
                    

                    
                    
                    if let recommendations = self.field_2!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                        let recVC = BottomSheetRecommendationsVC(recommendations)
                        recVC.addNewProduct = { [weak self] product in
                            guard let self = self else { return }
                            
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: product.toDictionary()) { _ in
                                    self.vc!.refreshBasketLine()
                                }
                        }
                        
                        
                        recVC.noThanks = { [weak self] in
                            guard let self = self else { return }
                            if needToReplace {
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: fl, completion: { button_text in
                                        self.button_2_Label.text = button_text
                                        
                                        
                                        
                                        
                                        if self.field_2!["variants_type"] as! String == "combo" {
                                            self.button_2_Minus.isHidden = true
                                            self.button_2_Plus.isHidden = true
                                            self.button_2_MinusImage.isHidden = true
                                            self.button_2_PlusImage.isHidden = true
                                            
                                            self.button_2.tag = 999
                                            
                                            self.vc!.refreshBasketLine()
                                            
                                            return
                                        }
                                        
                                        self.button_2.tag = 111
                                        if button_text == setLocale(name: "INTO_BASKET") {
                                            self.button_2_Minus.isHidden = true
                                            self.button_2_Plus.isHidden = true
                                            self.button_2_MinusImage.isHidden = true
                                            self.button_2_PlusImage.isHidden = true
                                        } else {
                                            self.button_2_Minus.isHidden = false
                                            self.button_2_Plus.isHidden = false
                                            self.button_2_MinusImage.isHidden = false
                                            self.button_2_PlusImage.isHidden = false
                                        }
                                        
                                        self.vc!.refreshBasketLine()
                                    })
                                
                            }
                        }

                        if !needToReplace {
                            
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: fl, completion: { button_text in
                                    self.button_2_Label.text = button_text
                                    
                                    
                                    
                                    
                                    if self.field_2!["variants_type"] as! String == "combo" {
                                        self.button_2_Minus.isHidden = true
                                        self.button_2_Plus.isHidden = true
                                        self.button_2_MinusImage.isHidden = true
                                        self.button_2_PlusImage.isHidden = true
                                        
                                        self.button_2.tag = 999
                                        
                                        self.vc!.refreshBasketLine()
                                        
                                        return
                                    }
                                    
                                    self.button_2.tag = 111
                                    if button_text == setLocale(name: "INTO_BASKET") {
                                        self.button_2_Minus.isHidden = true
                                        self.button_2_Plus.isHidden = true
                                        self.button_2_MinusImage.isHidden = true
                                        self.button_2_PlusImage.isHidden = true
                                    } else {
                                        self.button_2_Minus.isHidden = false
                                        self.button_2_Plus.isHidden = false
                                        self.button_2_MinusImage.isHidden = false
                                        self.button_2_PlusImage.isHidden = false
                                    }
                                    
                                    self.vc!.refreshBasketLine()
                                })
                            
                        }
                        
                        self.vc!.presentPanModal(recVC)
                    } else {
                        
                        order.addItemToBasket(
                            activity: self.vc!,
                            point: self.vc!.current_point!,
                            offer: fl, completion: { button_text in
                                self.button_2_Label.text = button_text
                                
                                
                                
                                
                                if self.field_2!["variants_type"] as! String == "combo" {
                                    self.button_2_Minus.isHidden = true
                                    self.button_2_Plus.isHidden = true
                                    self.button_2_MinusImage.isHidden = true
                                    self.button_2_PlusImage.isHidden = true
                                    
                                    self.button_2.tag = 999
                                    
                                    self.vc!.refreshBasketLine()
                                    
                                    return
                                }
                                
                                self.button_2.tag = 111
                                if button_text == setLocale(name: "INTO_BASKET") {
                                    self.button_2_Minus.isHidden = true
                                    self.button_2_Plus.isHidden = true
                                    self.button_2_MinusImage.isHidden = true
                                    self.button_2_PlusImage.isHidden = true
                                } else {
                                    self.button_2_Minus.isHidden = false
                                    self.button_2_Plus.isHidden = false
                                    self.button_2_MinusImage.isHidden = false
                                    self.button_2_PlusImage.isHidden = false
                                }
                                
                                self.vc!.refreshBasketLine()
                            })
                        
                    }
                    
                    
                }
            })
            
        }
    }
    @IBOutlet weak var button_2_MinusImage: UIImageView!
    @IBOutlet weak var button_2_Minus: MKButton!
    @IBAction func button_2_Minus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_2_Minus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_2!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl
                )
                self.button_2_Label.text = button_text
                if button_text == setLocale(name: "INTO_BASKET") {
                    self.button_2_Minus.isHidden = true
                    self.button_2_Plus.isHidden = true
                    self.button_2_MinusImage.isHidden = true
                    self.button_2_PlusImage.isHidden = true
                }
                
                self.vc!.refreshBasketLine()
            })
        }
    }
    @IBOutlet weak var button_2_PlusImage: UIImageView!
    @IBOutlet weak var button_2_Plus: MKButton!
    @IBAction func button_2_Plus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_2_Plus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_2!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                    let randomIdentityForCombo = Int.random(in: 1...9999999999)
                    fl["randomIdentityForCombo"] = randomIdentityForCombo
                }
                
                order.addItemToBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl) { button_text in
                        self.button_2_Label.text = button_text
                        self.vc!.refreshBasketLine()
                    }
                
            })
        }
    }
    func refreshField_2(field: [String: Any], index: Int) {
        
        self.field_2 = field
        self.index_2 = index
        
        DispatchQueue.main.async(execute: {
            let frame = CGRect(
                x: self.image_2.frame.minX,
                y: self.image_2.frame.minY,
                width: self.back_2.frame.width,
                height: self.back_2.frame.width
            )
            self.image_2.downloadToTableView(
                at: self,
                urlStr: self.field_2!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_2.layer.cornerRadius = 12
            self.image_2.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            //self.price_2.text = String(format: "%g", self.field_2!["price"] as! Double) + " " + symbol Мурат заменил так как меняет формат цифр
            self.price_2.text = String(format: "%.0f", self.field_2!["price"] as! Double) + " " + symbol
            // Наименование
            self.name_2.text = self.field_2!["name"] as? String
            // Вес/Объем
            if self.field_2!["show_quantity"] as! Bool {
                if self.field_2!["unit"] is NSNull {
                    self.quantity_2.text = ""
                } else {
                    let unit = self.field_2!["unit"] as! String
                    self.quantity_2.text = String(format: "%g", self.field_2!["quantity"] as! Double) + " " + unit
                }
            } else {
                self.quantity_2.text = ""
            }
            
            // Кнопка
            if self.field_2!["has_variants"] as! Bool {
                self.button_2_Label.text = setLocale(name: "DETAILS")
                self.button_2_Minus.isHidden = true
                self.button_2_Plus.isHidden = true
                self.button_2_MinusImage.isHidden = true
                self.button_2_PlusImage.isHidden = true
            } else {
                let order = Order()
                var count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_2!["id"] as! Int)
                if self.field_2!["variants_type"] as! String == "combo" {
                    
                    count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_2!["id"] as! Int)
                }
                //let price = String(format: "%g", self.field_2!["price"] as! Double) Мурат заменил так как меняет формат цифр
                let price = String(format: "%.0f", self.field_2!["price"] as! Double)
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                var txt = String(count) + " | " + price + " " + symbol
                
                if count > 0 {
                    if self.field_2!["variants_type"] as! String == "combo" {
                        txt = String(count) + " | " + setLocale(name: "INTO_BASKET")
                        self.button_2_Label.text = txt
                        self.button_2.tag = 999
                        self.button_2_Minus.isHidden = true
                        self.button_2_Plus.isHidden = true
                        self.button_2_MinusImage.isHidden = true
                        self.button_2_PlusImage.isHidden = true
                    } else {
                        self.button_2_Label.text = txt
                        self.button_2.tag = 111
                        self.button_2_Minus.isHidden = false
                        self.button_2_Plus.isHidden = false
                        self.button_2_MinusImage.isHidden = false
                        self.button_2_PlusImage.isHidden = false
                        
                    }
                    
                } else {
                    self.button_2.tag = 111
                    self.button_2_Label.text = setLocale(name: "INTO_BASKET")
                    self.button_2_Minus.isHidden = true
                    self.button_2_Plus.isHidden = true
                    self.button_2_MinusImage.isHidden = true
                    self.button_2_PlusImage.isHidden = true
                }
            }
            
            self.back_2.isHidden = false
        })
    }
    var field_2: [String: Any]?
    var index_2: Int = -1
    
    weak var vc: PointTwoLevelViewController?
}


class PointTwoLevelViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointTwoLevelVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerlabel: UILabel!
    
    var current_default_delivery_address = [String: Any]()
    var current_catalog_id = 0
    var current_catalog_name = setLocale(name: "SECTIONS")
    
    var point_id: Int!
    var current_point: [String: Any]?
    var property_ids = [Int]()
    
    var offer_total_count = 0
    var offer_page_count = 0
    var offer_page_current = 1
    var offer_page_size = OFFER_LIST_CNT
    
    var offer_name = ""
    var sort = ""
    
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
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
        self.table_view.register(PointSortCell.self, forCellReuseIdentifier: "sort_cell")
        // Поиск по наименованию
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: .default, capitalize: false)
            
            self.textField.text = self.offer_name
            self.textField.attributedPlaceholder = NSAttributedString(string: setLocale(name: "WHAT_YOU_LOOKING_FOR"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 80, height: self.textField.frame.height))
            self.textField.rightView = paddingRightView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingLeftView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            self.performSegueToReturnBack()
            return
        }
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshBasketLine()
        
        if self.point_in_basket && self.LIST.count > 0 {
            self.refreshOffreListFromBasket()
        } else {
            self.refresh_control.beginRefreshing()
            self.refreshPoint()
        }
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
        if self.current_catalog_id == 0 {
            self.performSegueToReturnBack()
        } else {
            self.current_catalog_id = 0
            self.refreshPoint()
        }
    }
    
    @IBOutlet weak var tableViewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var basketLineView: UIView!
    @IBOutlet weak var basketLineLabel: UILabel!
    @IBOutlet weak var basketLineTextLabel: UILabel!
    func refreshBasketLine() {
        DispatchQueue.main.async(execute: {
            self.basketLineLabel.text = setLocale(name: "BASKET")
            let order = Order()
            self.point_in_basket = order.pointInBasket(point_id: self.point_id)
            if self.point_in_basket {
                if self.current_point == nil {
                    return
                }
                self.basketLineView.isHidden = false
                self.tableViewBottomConstraint.constant = 90
                self.basketLineTextLabel.text = order.getBasketLineText(point_id: self.point_id)
            } else {
                self.basketLineView.isHidden = true
                self.tableViewBottomConstraint.constant = 0
                self.basketLineTextLabel.text = ""
            }
        })
    }
    @IBOutlet weak var basketLineButton: MKButton!
    @IBAction func basketLineButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketLineButton.rippleDuration) {
            self.openBasketVC()
        }
    }
    
    @IBOutlet weak var shareLinkFloatView: UIView!
    @IBOutlet weak var shareLinkFloatButton: MKButton!
    @IBAction func sharLinkFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(shareLinkFloatButton.rippleDuration) {
            if let currentPoint = self.current_point, let shareLink = currentPoint["share_link"] as? String {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self.present(activity, animated: true, completion: nil)
            }
        }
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
    
    func openOfferBottomSheet(field: [String: Any], index: Int) {
        DispatchQueue.main.async(execute: {
            if self.current_point == nil {
                return
            }
            
            GloVar.shared.current_bottom_sheet_height = self.view.frame.height - 70
            
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetOfferInfoVC") as! BottomSheetOfferInfoViewController
            smallVC.parentVC = self
            smallVC.current_point = self.current_point
            smallVC.current_offer = field
            smallVC.sender_offer_index = index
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
    
    // ***********************
    // Поиск по наименованию
    // ***********************
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.offer_name = self.textField.text!
    }
    @IBAction func tfdidEndediting(_ sender: Any) {
//        if !(textField.text?.isEmpty ?? true) {
//            DispatchQueue.main.async(execute: {
//                self.refreshPoint()
//            })
//        }
    }
    @IBOutlet weak var clearTextFieldButton: MKButton!
    @IBAction func clearTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(clearTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.textField.text = ""
                self.offer_name = ""
                self.refreshPoint()
            })
        }
    }
    @IBOutlet weak var searchTextFieldButton: MKButton!
    @IBAction func searchTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.refreshPoint()
            })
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
                self.refreshBasketLine()
                DispatchQueue.main.async(execute: {
                    self.headerlabel.text = self.current_point!["name"] as? String
                    
                    DispatchQueue.main.async {
                        self.shareLinkFloatView.isHidden = !((point_data["share_link"] as? String ?? "") != "")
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
        self.SUB_CATALOG_LIST = Array<[String: Any]>()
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
        
        /*
         let search_offer_row = [
         "cell": "search_offer_cell",
         "height": CGFloat(50),
         "text": self.offer_name,
         "hint": setLocale(name: "WHAT_YOU_LOOKING_FOR"),
         "keyboard": UIKeyboardType.default,
         "capitalize": false
         ] as! [String: Any]
         self.LIST.append(search_offer_row)
         */
        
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
                
                self.loadCatalog()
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
    
    func loadCatalog() {
        let catalog = Catalog()
        var params = [String: Any]()
        params["point_id"] = self.current_point!["id"] as! Int
        params["name"] = ""
        catalog.getCatalogListFromServer(
            activity: self,
            params: params,
            success: { catalog_data in
                
                if catalog_data.count > 0 {
                    // Разделы (бесконечный скролл)
                    let infinity_catalog_row = [
                        "cell": "catalog_cell",
                        "height": CGFloat(0),
                        "catalog_list": catalog_data
                    ] as! [String: Any]
                    self.LIST.append(infinity_catalog_row)
                    
                    let catalog_name_row = [
                        "cell": "catalog_name_cell",
                        "height": CGFloat(50)
                    ] as! [String: Any]
                    self.LIST.append(catalog_name_row)
                    
                    
                    var sortItem = [String: Any]()
                    sortItem["cell"] = "sort_cell"
                    sortItem["height"] = CGFloat(0)
                    self.LIST.append(sortItem)
                    
                    if self.offer_name == "" {
                        // Список подкаталогов
                        self.SUB_CATALOG_LIST = Array<[String: Any]>()
                        self.refreshChildrenList()
                    } else {
                        // Список товаров
                        self.OFFER_LIST = Array<[String: Any]>()
                        self.refreshOfferList(clear: true)
                    }
                    
                } else {
                    
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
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
    
    func refreshChildrenList() {
        if self.current_catalog_id != 0 {
            self.can_refresh = false
            
            let catalog = Catalog()
            var params = [String: Any]()
            params["point_id"] = self.current_point!["id"] as! Int
            params["name"] = self.offer_name
            catalog.getCatalogChildrenListFromServer(
                activity: self,
                catalog_id: self.current_catalog_id,
                params: params,
                success: { catalog_data in
                    
                    if catalog_data.count > 0 {
                        for i in 0...catalog_data.count - 1 {
                            var catalog_two_row = catalog_data[i]
                            catalog_two_row["cell"] = "catalog_two_cell"
                            catalog_two_row["height"] = CGFloat(0)
                            self.LIST.append(catalog_two_row)
                            self.SUB_CATALOG_LIST.append(catalog_two_row)
                        }
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                        
                    } else {
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                    }
                },
                error: { error in
                    self.LIST = Array<[String: Any]>()
                    self.SUB_CATALOG_LIST = Array<[String: Any]>()
                    DispatchQueue.main.async(execute: {
                        self.showErrorAlert(error: error)
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
            )
        } else {
            let catalog = Catalog()
            var params = [String: Any]()
            params["point_id"] = self.current_point!["id"] as! Int
            params["name"] = ""
            catalog.getCatalogListFromServer(
                activity: self,
                params: params,
                success: { catalog_data in
                    
                    if catalog_data.count > 0 {
                        for i in 0...catalog_data.count - 1 {
                            var catalog_two_row = catalog_data[i]
                            catalog_two_row["cell"] = "catalog_two_cell"
                            catalog_two_row["height"] = CGFloat(0)
                            self.LIST.append(catalog_two_row)
                            self.SUB_CATALOG_LIST.append(catalog_two_row)
                        }
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                        
                    } else {
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                    }
                },
                error: { error in
                    self.LIST = Array<[String: Any]>()
                    self.SUB_CATALOG_LIST = Array<[String: Any]>()
                    DispatchQueue.main.async(execute: {
                        self.showErrorAlert(error: error)
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
            )
        }
    }
    
    func refreshOffreListFromBasket() {
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
            self.table_view.setContentOffset(CGPoint(x: self.table_view.frame.minY, y: self.currentOffset), animated: false)
            self.refresh_control.endRefreshing()
            self.can_refresh = true
        })
    }
    
    func refreshOfferList(clear: Bool) {
        self.can_refresh = false
        
        if clear {
            offer_total_count = 0
            offer_page_count = 0
            offer_page_current = 0
            offer_page_size = OFFER_LIST_CNT
        }
        
        let offer = Offer()
        var params = [String: Any]()
        if self.current_catalog_id != 0 {
            params["catalog_id"] = self.current_catalog_id
        } else {
            params["catalog_id"] = ""
        }
        params["point_id"] = self.current_point!["id"] as! Int
        params["name"] = self.offer_name
        params["page"] = self.offer_page_current
        params["page_size"] = self.offer_page_size
        params["sort"] = self.sort
        offer.getOfferListFromServer(
            activity: self,
            params: params,
            success: { offer_data in
                
                self.offer_total_count = offer_data["total_count"] as! Int
                self.offer_page_count = offer_data["page_count"] as! Int
                self.offer_page_current = offer_data["page_current"] as! Int
                self.offer_page_size = offer_data["page_size"] as! Int
                
                let offer_list = offer_data["items"] as! Array<[String: Any]>
                
                if offer_list.count > 0 {
                    for i in 0...offer_list.count - 1 {
                        var item = offer_list[i]
                        item["cell"] = "two_offer_cell"
                        item["height"] = CGFloat(0)
                        self.LIST.append(item)
                        self.OFFER_LIST.append(item)
                    }
                }
                
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                self.OFFER_LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func getOfferItemPrice(property_ids: [Int], offer_id: Int, completion: @escaping (String) -> Void) {
        let offer = Offer()
        var params = [String: Any]()
        params["property_ids"] = property_ids
        
        offer.getOfferItemPriceFromServer(activity: self,
                                          offer_id: offer_id,
                                          params: params) { results in
            let priceString = String(results["price"] as! Int)
            completion(priceString)
        } error: { err in
            completion("0")
        }
        
    }
    
    func openBasketVC() {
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
    
    var BANNER_LIST = Array<[String: Any]>()
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    var SUB_CATALOG_LIST = Array<[String: Any]>()
    var OFFER_LIST = Array<[String: Any]>()
    
    let refresh_control = UIRefreshControl()
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        var before_rows = 0
        var div = 0
        var mod = 0
        
        if self.offer_name == "" {
            before_rows = self.LIST.count - self.SUB_CATALOG_LIST.count
            div = self.SUB_CATALOG_LIST.count % 2 > 0 ? 1 : 0
            mod = Int(self.SUB_CATALOG_LIST.count / 2)
        } else {
            before_rows = self.LIST.count - self.OFFER_LIST.count
            div = self.OFFER_LIST.count % 2 > 0 ? 1 : 0
            mod = Int(self.OFFER_LIST.count / 2)
        }
        return mod + div + before_rows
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
            (cell as! PointTwoLevelMinCostDeliveryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_close_cell":
            (cell as! PointTwoLevelCloseCell).refreshField()
            break
            //case "search_offer_cell":
            //    (cell as! PointTwoLevelSearchOfferCell).refreshField(field: row, index: indexPath.row, vc: self)
            //    break
        case "banner_cell":
            (cell as! PointTwoLevelBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "catalog_cell":
            (cell as! PointTwoLevelInfinityCatalogCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "catalog_name_cell":
            (cell as! PointTwoLevelCatalogNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "catalog_two_cell":
            let before_rows = self.LIST.count - self.SUB_CATALOG_LIST.count
            let index_1 = (indexPath.row - before_rows) * 2
            var index_2 = (indexPath.row - before_rows) * 2 + 1
            if index_2 >= self.SUB_CATALOG_LIST.count {
                index_2 = -1
            }
            
            (cell as! PointTwoLevelTwoCatalogCell).refreshField_1(
                field: self.SUB_CATALOG_LIST[index_1], index: indexPath.row, vc: self)
            
            if index_2 > -1 {
                (cell as! PointTwoLevelTwoCatalogCell).refreshField_2(field: self.SUB_CATALOG_LIST[index_2], index: indexPath.row)
            }
            break
        case "two_offer_cell":
            let before_rows = self.LIST.count - self.OFFER_LIST.count
            let index_1 = (indexPath.row - before_rows) * 2
            var index_2 = (indexPath.row - before_rows) * 2 + 1
            if index_2 >= self.OFFER_LIST.count {
                index_2 = -1
            }
            
            (cell as! PointTwoLevelTwoOfferCell).refreshField_1(
                field: self.OFFER_LIST[index_1], index: indexPath.row, vc: self)
            
            if index_2 > -1 {
                (cell as! PointTwoLevelTwoOfferCell).refreshField_2(field: self.OFFER_LIST[index_2], index: indexPath.row)
            }
            
        case "sort_cell":
            (cell as! PointSortCell).configure(vc: self)
            break
        default:
            break
        }
        
        return cell
    }
    
    var currentOffset = 0.0
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.currentOffset = self.table_view.contentOffset.y
        if self.offer_name == "" {
            if self.can_refresh == false {
                return
            }
            
            let currentOffset = self.table_view.contentOffset.y
            let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
            let deltaOffset = maximumOffset - currentOffset
            
            if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
                if self.offer_page_current < self.offer_page_count {
                    self.offer_page_current = self.offer_page_current + 1
                    self.refreshOfferList(clear: false)
                }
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

extension PointTwoLevelViewController: BonsaiControllerDelegate {
    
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
