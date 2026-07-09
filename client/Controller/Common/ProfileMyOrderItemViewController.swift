//
//  ProfileMyOrderItemViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class MyOrderItemCell: UITableViewCell {
    @IBOutlet weak var orderNumberLabel: UILabel!
    @IBOutlet weak var orderDateTimeLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.orderNumberLabel.text = self.field!["number"] as? String
            self.orderDateTimeLabel.text = self.field!["date"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemStatusCell: UITableViewCell {
    @IBOutlet weak var statusTitleLabel: UILabel!
    @IBOutlet weak var statusDescLabel: UILabel!
    @IBOutlet weak var statusStepsView: UIView!
    @IBOutlet weak var statusStepsHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var statusStepImage_1: UIImageView!
    @IBOutlet weak var statusStepImage_2: UIImageView!
    @IBOutlet weak var statusStepImage_3: UIImageView!
    @IBOutlet weak var statusStepImage_4: UIImageView!
    @IBOutlet weak var statusStepImage_5: UIImageView!
    
    @IBOutlet weak var openStatusMapButtlonLabel: UILabel!
    @IBOutlet weak var openStatusMapButtonHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var openStatusMapButton: MKButton!
    @IBAction func openStatusMapButton_Click(_ sender: Any) {
        GloVar.shared.delay(openStatusMapButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "MapDeliveryVC") as! MapDeliveryViewController
                vc.FROM_ACTIVITY = "ProfileMyOrderItemVC"
                vc.order_id = self.vc!.order_id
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
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.statusTitleLabel.text = self.field!["title"] as? String
            self.statusDescLabel.text = self.field!["desc"] as? String
            self.openStatusMapButtlonLabel.text = setLocale(name: "TRACK_COURIER")
            
            // Устанавливаем статус и видимость кнопки
            switch self.vc!.current_order!["status_key"] as! String {
            case "new":
                self.setStatusNew()
                break
            case "accepted":
                self.setStatusNew()
                break
            case "process":
                self.setStatusNew()
                break
            case "prepared":
                self.setStatusNew()
                break
            case "delivery_queue":
                self.setStatusNew()
                break
            case "delivery_assigned":
                self.setStatusAssigned()
                break
            case "delivery_shipping":
                self.setStatusShipping()
                break
            case "delivery_arrived":
                self.setStatusArrived()
                break
            case "delivered":
                self.setStatusDelivered()
                break
            case "canceled":
                self.setStatusCanceled()
                break
            default:
                break
            }
        })
    }
    
    func setStatusNew() {
        DispatchQueue.main.async(execute: {
            self.statusTitleLabel.text = setLocale(name: "IS_NEW")
            self.statusDescLabel.text = setLocale(name: "APPOINT_COURIER")
            self.statusStepImage_1.image = UIImage(named: "status_delivery_active.png")
            self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")
            
            self.openStatusMapButton.isHidden = true
            self.openStatusMapButtonHeightConstraint.constant = 0
            
            self.statusStepsView.isHidden = false
            self.statusStepsHeightConstraint.constant = 20
        })
    }
    
    func setStatusAssigned() {
        DispatchQueue.main.async(execute: {
            let logist = self.vc!.current_order!["logist"] as! [String: Any]
            self.statusTitleLabel.text = setLocale(name: "ACCEPTED")
            self.statusDescLabel.text = setLocale(name: "ASSIGNED_COURIER")
            self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_2.image = UIImage(named: "status_delivery_active.png")
            self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")
            
            var show_map_button = false
            if logist["show"] as! Bool {
                if logist.keys.contains("data") {
                    let data = logist["data"] as! [String: Any]
                    if data.keys.contains("courier_exists") {
                        if data["courier_exists"] as! Bool {
                            if data.keys.contains("location") {
                                let location = data["location"] as! [String: Any]
                                if location["show"] as! Bool {
                                    show_map_button = true
                                }
                            }
                        }
                    }
                }
            }
            if show_map_button {
                self.openStatusMapButton.isHidden = false
                self.openStatusMapButtonHeightConstraint.constant = 44
            } else {
                self.openStatusMapButton.isHidden = true
                self.openStatusMapButtonHeightConstraint.constant = 0
            }
            
            self.statusStepsView.isHidden = false
            self.statusStepsHeightConstraint.constant = 20
        })
    }
    
    func setStatusShipping() {
        DispatchQueue.main.async(execute: {
            let logist = self.vc!.current_order!["logist"] as! [String: Any]
            self.statusTitleLabel.text = setLocale(name: "ON_WAY")
            self.statusDescLabel.text = setLocale(name: "ON_WAY_COURIER")
            self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_3.image = UIImage(named: "status_delivery_active.png")
            self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")
            
            var show_map_button = false
            if logist["show"] as! Bool {
                if logist.keys.contains("data") {
                    let data = logist["data"] as! [String: Any]
                    if data.keys.contains("courier_exists") {
                        if data["courier_exists"] as! Bool {
                            if data.keys.contains("location") {
                                let location = data["location"] as! [String: Any]
                                if location["show"] as! Bool {
                                    show_map_button = true
                                }
                            }
                        }
                    }
                }
            }
            if show_map_button {
                self.openStatusMapButton.isHidden = false
                self.openStatusMapButtonHeightConstraint.constant = 44
            } else {
                self.openStatusMapButton.isHidden = true
                self.openStatusMapButtonHeightConstraint.constant = 0
            }
            
            self.statusStepsView.isHidden = false
            self.statusStepsHeightConstraint.constant = 20
        })
    }
    
    func setStatusArrived() {
        DispatchQueue.main.async(execute: {
            let logist = self.vc!.current_order!["logist"] as! [String: Any]
            self.statusTitleLabel.text = setLocale(name: "ARRIVED")
            self.statusDescLabel.text = setLocale(name: "COURIER_ARRIVED")
            self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_4.image = UIImage(named: "status_delivery_active.png")
            self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")
            
            var show_map_button = false
            if logist["show"] as! Bool {
                if logist.keys.contains("data") {
                    let data = logist["data"] as! [String: Any]
                    if data.keys.contains("courier_exists") {
                        if data["courier_exists"] as! Bool {
                            if data.keys.contains("location") {
                                let location = data["location"] as! [String: Any]
                                if location["show"] as! Bool {
                                    show_map_button = true
                                }
                            }
                        }
                    }
                }
            }
            if show_map_button {
                self.openStatusMapButton.isHidden = false
                self.openStatusMapButtonHeightConstraint.constant = 44
            } else {
                self.openStatusMapButton.isHidden = true
                self.openStatusMapButtonHeightConstraint.constant = 0
            }
            
            self.statusStepsView.isHidden = false
            self.statusStepsHeightConstraint.constant = 20
        })
    }

    func setStatusDelivered() {
        DispatchQueue.main.async(execute: {
            self.statusTitleLabel.text = setLocale(name: "DELIVERED")
            self.statusDescLabel.text = setLocale(name: "ORDER_DELIVERED")
            self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_5.image = UIImage(named: "status_delivery_active.png")
            
            self.openStatusMapButton.isHidden = true
            self.openStatusMapButtonHeightConstraint.constant = 0
            
            self.statusStepsView.isHidden = false
            self.statusStepsHeightConstraint.constant = 20
        })
    }
    
    func setStatusCanceled() {
        DispatchQueue.main.async(execute: {
            self.statusTitleLabel.text = setLocale(name: "CANCELED")
            self.statusDescLabel.text = setLocale(name: "DELIVERY_CANCELED")
            self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
            self.statusStepImage_5.image = UIImage(named: "status_delivery_active.png")
            
            self.openStatusMapButton.isHidden = true
            self.openStatusMapButtonHeightConstraint.constant = 0
            
            self.statusStepsView.isHidden = true
            self.statusStepsHeightConstraint.constant = 0
        })
    }

    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemPointCell: UITableViewCell {
    @IBOutlet weak var pointNameLabel: UILabel!
    @IBOutlet weak var fromLabel: UILabel!
    @IBOutlet weak var goLabel: UILabel!

    @IBOutlet weak var openPointButton: MKButton!
    @IBAction func openPointButton_Click(_ sender: Any) {
        GloVar.shared.delay(openPointButton.rippleDuration) {
            let point = self.field!["point"] as! [String: Any]
            let point_id = point["id"] as! Int
            if point["level"] as! Int == 1 {
                if (
                    point["offers_type"] as! String == "products" ||
                    point["offers_type"] as! String == "events"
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

    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let point = self.field!["point"] as! [String: Any]
            self.fromLabel.text = setLocale(name: "FROM")
            self.goLabel.text = setLocale(name: "GO")
            self.pointNameLabel.text = point["name"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemListHeaderCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemDeliveryPaymentCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemTwoTextCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemItogoCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemProductCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
        self.layoutIfNeeded()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    @IBOutlet weak var offerComboView: UIView!
    @IBOutlet weak var offerComboPropertiesLabel: UILabel!
    @IBOutlet weak var comboLabelHeight: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as? [String: Any]
            let quantity = detail?["quantity"] as? String
            var unit = ""
            if detail?["unit"] is NSNull {
                unit = ""
            } else {
                unit = detail?["unit"] as? String ?? ""
            }
            let price = self.field!["price"] as? Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as? String
            if price ?? 0 > 0 {
                price_str = String(format: "%.0f", (price ?? "")) + (symbol ?? "")
            }
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            if unit == "" {
                self.offerQuantityLabel.text = ""
            } else {
                self.offerQuantityLabel.text = (quantity ?? "1") + " " + unit
            }
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String((self.field!["count"] as? Int ?? 0)) + " " + setLocale(name: "UNIT")
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            if let propertyNames = self.field!["property_names"] as? [String], propertyNames.count > 0 {
                self.offerComboView.isHidden = false
                self.offerComboPropertiesLabel.isHidden = false
                self.comboLabelHeight.constant = 50
                self.offerComboPropertiesLabel.text = propertyNames.joined(separator: ", ")
            } else {
                self.offerComboView.isHidden = true
                self.comboLabelHeight.constant = 0
                self.offerComboPropertiesLabel.isHidden = true
            }
            
            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail?["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemProductGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as! [String: Any]
            let quantity = detail["quantity"] as! String
            let unit = detail["unit"] as! String
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%.0f", price) + symbol
            }
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            self.offerQuantityLabel.text = quantity + " " + unit
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemServiceCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as! [String: Any]
            let quantity = detail["quantity"] is NSNull ? "1" : detail["quantity"] as! String
            var unit = ""
            if detail["unit"] is NSNull {
                unit = ""
            } else {
                unit = detail["unit"] as! String
            }
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%.0f", price) + symbol
            }
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            if unit == "" {
                self.offerQuantityLabel.text = ""
            } else {
                self.offerQuantityLabel.text = quantity + " " + unit
            }
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemServiceGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
        let detail = self.field!["detail"] as! [String: Any]
        let quantity = detail["quantity"] is NSNull ? "1" : detail["quantity"] as! String
        let unit = detail["unit"] as! String
        let price = self.field!["price"] as! Double
        var price_str = setLocale(name: "FREE")
        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
        if price > 0 {
            price_str = String(format: "%.0f", price) + symbol
        }
        self.offerNameLabel.text = self.field!["offer_name"] as? String
        self.offerQuantityLabel.text = quantity + " " + unit
        self.offerPriceLabel.text = price_str
        self.offerCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemEventCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerDateLabel: UILabel!
    @IBOutlet weak var offerTimeLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as! [String: Any]
            let image = detail["image"] as! String
            let date = getDateFromFormatString(
                date_str: self.vc!.current_order!["event_date"] as! String,
                format_string: "yyyy-MM-dd"
            )
            let date_str = getFormatStringFromDate(
                date: date!,
                format_string: "dd.MM.yyyy"
            )
            
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            self.offerDateLabel.text = setLocale(name: "DATE_LABEL") + ": " + date_str
            self.offerTimeLabel.text = self.vc!.current_order!["event_time"] as? String
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: image,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemEventVariantCell: UITableViewCell {
    @IBOutlet weak var offerVariantNameLabel: UILabel!
    @IBOutlet weak var offerVariantPriceLabel: UILabel!
    @IBOutlet weak var offerVariantCountLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%.0f", price) + symbol
            }
            self.offerVariantNameLabel.text = self.field!["variant_name"] as? String
            self.offerVariantPriceLabel.text = price_str
            self.offerVariantCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemEventVariantGiftCell: UITableViewCell {
    @IBOutlet weak var offerVariantNameLabel: UILabel!
    @IBOutlet weak var offerVariantPriceLabel: UILabel!
    @IBOutlet weak var offerVariantCountLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%.0f", price) + symbol
            }
            self.offerVariantNameLabel.text = self.field!["variant_name"] as? String
            self.offerVariantPriceLabel.text = price_str
            self.offerVariantCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemButtonCell: UITableViewCell {
    @IBOutlet weak var actionButton: MKButton!
    @IBAction func actionButton_Click(_ sender: Any) {
        GloVar.shared.delay(actionButton.rippleDuration) {
            
            switch self.field!["name"] as! String {
            case "payment_button":
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "WebPaymentVC") as! WebPaymentViewController
                    self.vc!.view.addSubview(vc.view)
                    vc.parentVC = self.vc!
                    vc.payment_url = self.vc!.current_order!["payment_url"] as! String
                    vc.payment_success = self.vc!.current_order!["payment_success"] as! String
                    vc.payment_failure = self.vc!.current_order!["payment_failure"] as! String
                    vc.view.alpha = 0
                    
                    // Устанавливаем контейнер анимации
                    let animationContainerView = UIView(frame: self.vc!.view.bounds)
                    animationContainerView.frame = self.vc!.view.bounds
                    self.vc!.view.addSubview(animationContainerView)
                    UIView.transition(
                        with: animationContainerView,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            animationContainerView.addSubview(vc.view)
                            vc.view.alpha = 1
                        },
                        completion: { _ in
                            ProgressHUD.dismiss()
                        }
                    )
                })
                break
            case "download_button":
                DispatchQueue.main.async(execute: {
                    var file_url = ""
                    let order_number = String(self.vc!.current_order!["number"] as! Int)
                    let documentDirectory = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                    let format_datetime = DateFormatter()
                    format_datetime.dateFormat = "ddMMyyyyHHmmss"
                    let dt: Date? = Date()
                    let dt_str = format_datetime.string(from: dt!)
                    var file_name = "N" + order_number + "_" + dt_str + ".pdf"
                    
                    if self.vc!.current_order!["ticket_url"] as! String != "" {
                        file_url = self.vc!.current_order!["ticket_url"] as! String
                        file_name = "yaberry_ticket_" + file_name
                    } else {
                        file_url = self.vc!.current_order!["coupon_url"] as! String
                        file_name = "yaberry_coupon_" + file_name
                    }
                    let server = Server()
                    server.getFileFromServer(
                        url_string: file_url,
                        req_type: "GET",
                        req: "",
                        file_name: file_name,
                        file_directory: documentDirectory,
                        result: {file_data in
                            let answer = file_data!["answer"] as! String
                            let folder = file_data!["folder"] as! String
                            let file = file_data!["file"] as! String
                            let error = file_data!["error"] as! String
                            
                            DispatchQueue.main.async(execute: {
                                if (answer == "ok") {
                                    
                                    let dc = UIDocumentInteractionController(url: URL(fileURLWithPath: folder + "/" + file))
                                    dc.delegate = self.vc!
                                    dc.presentPreview(animated: true)
                                    
                                } else {
                                    self.vc!.showErrorAlert(error: error)
                                }
                            })
                        })
                })
                break
            case "rate_button":
                DispatchQueue.main.async(execute: {
                    self.vc!.showRateBottomSheet()
                })
                break
            default:
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            switch self.field!["name"] as! String {
            case "payment_button":
                self.actionButton.setTitle(setLocale(name: "GO_TO_PAYMENT"), for: .normal)
                break
            case "download_button":
                if self.vc!.current_order!["ticket_url"] as! String != "" {
                    self.actionButton.setTitle(setLocale(name: "DOWNLOAD_TICKET"), for: .normal)
                } else {
                    self.actionButton.setTitle(setLocale(name: "GET_COUPON"), for: .normal)
                }
                break
            case "rate_button":
                self.actionButton.setTitle(setLocale(name: "RATE_ORDER"), for: .normal)
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemDeliveryCodeCell: UITableViewCell {
    @IBOutlet weak var orderCodeTitleLabel: UILabel!
    
    @IBOutlet weak var code1Label: UILabel!
    @IBOutlet weak var code2Label: UILabel!
    @IBOutlet weak var code3Label: UILabel!
    @IBOutlet weak var code4Label: UILabel!
    
    @IBOutlet weak var orderDescTitleLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.orderCodeTitleLabel.text = setLocale(name: "COURIER_CODE")
            self.orderDescTitleLabel.text = setLocale(name: "DESC_COURIER_CODE")
            
            let codeString = String(field["code"] as! Int)

            self.code1Label.text = codeString.count >= 1 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 0)]) : ""
            self.code2Label.text = codeString.count >= 2 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 1)]) : ""
            self.code3Label.text = codeString.count >= 3 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 2)]) : ""
            self.code4Label.text = codeString.count >= 4 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 3)]) : ""

        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class ProfileMyOrderItemViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate, UIDocumentInteractionControllerDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileMyOrderItemVC"
    
    var IS_SHOWN = false
    
    var order_id: Int = 0
    var current_order: [String: Any]?
    var rating = "0"
    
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.getMyOrderItem()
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

    func showRateBottomSheet() {
        DispatchQueue.main.async(execute: {
            let point = self.current_order!["point"] as! [String: Any]
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetRatingVC") as! BottomSheetRatingViewController
            smallVC.parentVC = self
            smallVC.order_id = String(self.order_id)
            smallVC.point_name = point["name"] as! String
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
        
    }
    
    func getMyOrderItem() {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
        })
        
        let profile = Profile()
        profile.getProfileOrderItemFromServer(
            activity: self,
            order_id: String(self.order_id),
            params: "",
            success: {order_data in
                DispatchQueue.main.async(execute: {
                    self.current_order = order_data
                    let point = self.current_order!["point"] as! [String: Any]
                    self.headerLabel.text = point["name"] as? String
                    self.refreshMyOrderItem()
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshMyOrderItem() {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()

            let point = self.current_order!["point"] as! [String: Any]
            let payment = self.current_order!["payment"] as! [String: Any]
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            
            // Заказ
            let number = String(self.current_order!["number"] as! Int)
            let order_field = [
                "cell": "my_order_item_order_cell",
                "height": CGFloat(96),
                "name": "order_field",
                "number": setLocale(name: "ORDER") + " #" + number,
                "date": self.current_order!["date"] as! String
            ] as [String : Any]
            self.LIST.append(order_field)
            
            
            if let code = self.current_order?["delivery_code"] as? Int {
                let delivery_code = [
                    "cell": "my_order_item_delivery_code_cell",
                    "height": CGFloat(0),
                    "code": code
                ] as [String : Any]
                
                self.LIST.append(delivery_code)
            }
            
            // Статус доставки курьером
            if point["has_delivery"] as! Bool {
                let delivery_status_field = [
                    "cell": "my_order_item_status_cell",
                    "height": CGFloat(0),
                    "name": "order_field"
                ] as [String : Any]
                self.LIST.append(delivery_status_field)
            }
            
            // Заведение
            var point_field = self.current_order!
            point_field["cell"] = "my_order_item_point_cell"
            point_field["height"] = CGFloat(0)
            point_field["name"] = "point_field"
            self.LIST.append(point_field)
            
            // Состав заказа - заголовок
            let list_header_field = [
                "cell": "my_order_item_list_header_cell",
                "height": CGFloat(20),
                "name": "list_header_field",
                "value": setLocale(name: "ORDER_LIST")
            ] as [String : Any]
            self.LIST.append(list_header_field)

            // Состав заказа
            var items_cost = 0.0
            switch point["offers_type"] as! String {
            case "products":
                items_cost = self.refreshOrderProductItems()
                break
            case "services":
                items_cost = self.refreshOrderServiceItems()
                break
            case "events":
                items_cost = self.refreshOrderEventItems()
                break
            default:
                break
            }
            
            // Заголовок - Доставка и оплата
            var delivery_payment_label = setLocale(name: "DELIVERY_AND_PAYMENT")
            if point["has_delivery"] as! Bool {
                delivery_payment_label = setLocale(name: "PAYMENT")
            }
            let delivery_payment_field = [
                "cell": "my_order_item_delivery_payment_cell",
                "height": CGFloat(20),
                "name": "delivery_payment_field",
                "label": delivery_payment_label
            ] as [String : Any]
            self.LIST.append(delivery_payment_field)
            
            // Тип оплаты
            let payment_method_field = [
                "cell": "my_order_item_two_text_cell",
                "height": CGFloat(44),
                "name": "payment_method_field",
                "label": setLocale(name: "PAYMENT_METHOD"),
                "value": payment["name"] as! String
            ] as [String : Any]
            self.LIST.append(payment_method_field)
            
            // Стоимость товаров
            let cost_field = [
                "cell": "my_order_item_two_text_cell",
                "height": CGFloat(44),
                "name": "cost_field",
                "label": setLocale(name: "COST"),
                "value": String(format: "%g", items_cost) + symbol
            ] as [String : Any]
            self.LIST.append(cost_field)
            
            // Скидка
            let discount_field = [
                "cell": "my_order_item_two_text_cell",
                "height": CGFloat(44),
                "name": "discount_field",
                "label": setLocale(name: "DISCOUNT"),
                "value": String(format: "%g", self.current_order!["cost_discount"] as! Double) + symbol
            ] as [String : Any]
            self.LIST.append(discount_field)
            
            // Доставка
            if point["has_delivery"] as! Bool {
                var delivery_cost = String(format: "%g", self.current_order!["delivery_cost"] as! Double) + symbol
                if self.current_order!["delivery_cost"] as! Double == 0.0 {
                    delivery_cost = setLocale(name: "FREE")
                }
                let delivery_field = [
                    "cell": "my_order_item_two_text_cell",
                    "height": CGFloat(44),
                    "name": "delivery_field",
                    "label": setLocale(name: "DELIVERY"),
                    "value": delivery_cost
                ] as [String : Any]
                self.LIST.append(delivery_field)
            }
            
            // Итого
            let itogo_field = [
                "cell": "my_order_item_itogo_cell",
                "height": CGFloat(50),
                "name": "itogo_field",
                "label": setLocale(name: "TOTAL"),
                "value": String(format: "%g", self.current_order!["cost"] as! Double) + symbol
            ] as [String : Any]
            self.LIST.append(itogo_field)
            
            // Кнопка - перейти к оплате
            if (
                self.current_order!["status_key"] as! String != "canceled" &&
                self.current_order!["status_key"] as! String != "delivered"
            ) {
                if self.current_order!["payment_online"] as! Bool && self.current_order!["payment_paid"] as! Bool == false {
                    let payment_button = [
                        "cell": "my_order_item_button_cell",
                        "height": CGFloat(0),
                        "name": "payment_button"
                    ] as [String : Any]
                    self.LIST.append(payment_button)
                }
            }
            
            // Кнопка - скачать (купон/билет)
            if (
                self.current_order!["ticket_url"] as! String != "" ||
                self.current_order!["coupon_url"] as! String != ""
            ) {
                let download_button = [
                    "cell": "my_order_item_button_cell",
                    "height": CGFloat(0),
                    "name": "download_button"
                ] as [String : Any]
                self.LIST.append(download_button)
            }
            
            // Кнопка - оценить заказ
            if self.current_order!["rate_enabled"] as! Bool {
                let payment_button = [
                    "cell": "my_order_item_button_cell",
                    "height": CGFloat(0),
                    "name": "rate_button"
                ] as [String : Any]
                self.LIST.append(payment_button)
            }
            
            self.table_view.reloadData()
        })
    }
    
    func refreshOrderProductItems() -> Double {
        var items_cost = 0.0
        
        let items_group = self.current_order!["items_group"] as! [String: Any]
        let items_created = items_group["created"] as! Array<[String: Any]>
        if items_created.count > 0 {
            for i in 0...items_created.count - 1 {
                var item = items_created[i]
                if item["is_gift"] as! Bool {
                    item["cell"] = "my_order_item_product_gift_cell"
                } else {
                    item["cell"] = "my_order_item_product_cell"
                }
                item["height"] = CGFloat(0)
                let cost = item["cost"] as! Double
                items_cost = items_cost + cost
                self.LIST.append(item)
            }
        }
        
        if items_group["removed"] != nil {
            let items_remover = items_group["removed"] as! Array<[String: Any]>
            if items_remover.count > 0 {
                
                // Удаленные - заголовок
                let list_header_field = [
                    "cell": "my_order_item_list_header_cell",
                    "height": CGFloat(20),
                    "name": "list_header_field",
                    "value": setLocale(name: "DELETED")
                ] as [String : Any]
                self.LIST.append(list_header_field)
                
                for i in 0...items_remover.count - 1 {
                    var item = items_remover[i]
                    if item["is_gift"] as! Bool {
                        item["cell"] = "my_order_item_product_gift_cell"
                    } else {
                        item["cell"] = "my_order_item_product_cell"
                    }
                    item["height"] = CGFloat(0)
                    self.LIST.append(item)
                }
            }
        }
        
        if items_group["added"] != nil {
            let items_added = items_group["added"] as! Array<[String: Any]>
            if items_added.count > 0 {
                
                // Добавленные - заголовок
                let list_header_field = [
                    "cell": "my_order_item_list_header_cell",
                    "height": CGFloat(20),
                    "name": "list_header_field",
                    "value": setLocale(name: "ADDED")
                ] as [String : Any]
                self.LIST.append(list_header_field)
                
                for i in 0...items_added.count - 1 {
                    var item = items_added[i]
                    if item["is_gift"] as! Bool {
                        item["cell"] = "my_order_item_product_gift_cell"
                    } else {
                        item["cell"] = "my_order_item_product_cell"
                    }
                    item["height"] = CGFloat(0)
                    let cost = item["cost"] as! Double
                    items_cost = items_cost + cost
                    self.LIST.append(item)
                }
            }
        }

        return items_cost
    }
    
    func refreshOrderServiceItems() -> Double {
        var items_cost = 0.0
                
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                var item = items[i]
                if item["is_gift"] as! Bool {
                    item["cell"] = "my_order_item_service_gift_cell"
                } else {
                    item["cell"] = "my_order_item_service_cell"
                }
                item["height"] = CGFloat(0)
                let cost = item["cost"] as! Double
                items_cost = items_cost + cost
                self.LIST.append(item)
            }
        }
        
        return items_cost
    }
    
    func refreshOrderEventItems() -> Double {
        var items_cost = 0.0
        
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                
                if i == 0 {
                    var event_item = items[i]
                    event_item["cell"] = "my_order_item_event_cell"
                    event_item["height"] = CGFloat(0)
                    
                    self.LIST.append(event_item)
                }
                
                var item = items[i]
                if item["is_gift"] as! Bool {
                    item["cell"] = "my_order_item_event_variant_gift_cell"
                } else {
                    item["cell"] = "my_order_item_event_variant_cell"
                }
                item["height"] = CGFloat(0)
                let cost = item["cost"] as! Double
                items_cost = items_cost + cost
                self.LIST.append(item)
            }
        }
        
        return items_cost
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
        case "my_order_item_order_cell":
            (cell as! MyOrderItemCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_point_cell":
            (cell as! MyOrderItemPointCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_list_header_cell":
            (cell as! MyOrderItemListHeaderCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_delivery_payment_cell":
            (cell as! MyOrderItemDeliveryPaymentCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_two_text_cell":
            (cell as! MyOrderItemTwoTextCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_itogo_cell":
            (cell as! MyOrderItemItogoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_product_cell":
            (cell as! MyOrderItemProductCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_product_gift_cell":
            (cell as! MyOrderItemProductGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_service_cell":
            (cell as! MyOrderItemServiceCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_service_gift_cell":
            (cell as! MyOrderItemServiceGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_event_cell":
            (cell as! MyOrderItemEventCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_event_variant_cell":
            (cell as! MyOrderItemEventVariantCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_event_variant_gift_cell":
            (cell as! MyOrderItemEventVariantGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_button_cell":
            (cell as! MyOrderItemButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_status_cell":
            (cell as! MyOrderItemStatusCell).refreshField(field: row, index: indexPath.row, vc: self)
        case "my_order_item_delivery_code_cell":
            (cell as! MyOrderItemDeliveryCodeCell).refreshField(field: row, index: indexPath.row, vc: self)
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
    // PDF (НАЧАЛО)
    // ******************************************
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        //return self
        if let navigationController = self.navigationController {
            return navigationController
        } else {
            return self
        }
        
    }

    func documentInteractionControllerViewForPreview(_ controller: UIDocumentInteractionController) -> UIView? {
        return self.view
    }

    func documentInteractionControllerRectForPreview(_ controller: UIDocumentInteractionController) -> CGRect {
        return self.view.frame
    }
    // ******************************************
    // PDF (КОНЕЦ)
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

extension ProfileMyOrderItemViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 350 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 350 /* containerViewFrame.height / (4/3) */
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

