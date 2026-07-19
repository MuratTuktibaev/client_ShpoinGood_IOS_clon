//
//  PointTwoLevelChildrenViewController.swift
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

class PointDeliveryPickupTitleCell: UITableViewCell {
    let titleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        self.backgroundColor = .clear
        self.selectionStyle = .none
        
        titleLabel.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
}

class PointTwoLevelChildrenTwoOfferCell: UITableViewCell {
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
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
                    if self.index_1 < self.vc!.LIST.count {
                        let indexPath = IndexPath(row: self.index_1, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    }
                    GloVar.shared.delay(self.offer_button_1.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_1!, index: self.index_1)
                    }
                })
            }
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
            
            if sender.tag == 999 {
                if self.field_1!["has_variants"] as! Bool {
                    if self.index_1 < self.vc!.LIST.count {
                        let indexPath = IndexPath(row: self.index_1, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    }
                    self.vc!.openBasketVC()
                } else {
                    GloVar.shared.delay(self.offer_button_1.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_1!, index: self.index_1)
                    }
                }
                
                return
            }
            
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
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
                                    offer: product.toDictionary(), delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { _ in
                                        self.vc!.refreshBasketLine()
                                    }
                            }
                            recVC.noThanks = { [weak self] in
                                guard let self = self else { return }
                                
                                if needToReplace {
                                    order.addItemToBasket(
                                        activity: self.vc!,
                                        point: self.vc!.current_point!,
                                        offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
                                        }
                                }
                                
                            }
                            
                            if !needToReplace {
                                
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
                                    }
                            }
                            
                            self.vc!.presentPanModal(recVC)
                        } else {
                            
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
                                }
                        }
                    }
                })
            }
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
                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
                        self.button_1_Label.text = button_text
                        
                        self.vc!.refreshBasketLine()
                    }
                
            })
        }
    }
    func refreshField_1(field: [String: Any], index: Int, vc: PointTwoLevelChildrenViewController) {
        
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
            let imageUrl = (self.field_1!["image_small"] as? String) ?? (self.field_1!["image"] as? String) ?? ""
            self.image_1.downloadToTableView(
                at: self,
                urlStr: imageUrl,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_1.layer.cornerRadius = 12
            self.image_1.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.price_1.text = String(format: "%g", self.field_1!["price"] as! Double) + symbol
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
                let count = order.checkOfferInPoint(point_id: self.vc!.current_point_id!, offer_id: self.field_1!["id"] as! Int)
                let price = String(format: "%g", self.field_1!["price"] as! Double)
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
                    self.button_1.isEnabled = true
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
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
                    if self.index_2 < self.vc!.LIST.count {
                        let indexPath = IndexPath(row: self.index_2, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    }
                    GloVar.shared.delay(self.button_2.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_2!, index: self.index_2)
                    }
                })
            }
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
            
            if sender.tag == 999 {
                if self.field_2!["has_variants"] as! Bool {
                    if self.index_2 < self.vc!.LIST.count {
                        let indexPath = IndexPath(row: self.index_2, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    }
                    self.vc!.openBasketVC()
                } else {
                    GloVar.shared.delay(self.offer_button_2.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_2!, index: self.index_2)
                    }
                }
                
                return
            }
            
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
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
                                    offer: product.toDictionary(), delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { _ in
                                        self.vc!.refreshBasketLine()
                                    }
                            }
                            
                            recVC.noThanks = { [weak self] in
                                guard let self = self else { return }
                                
                                if needToReplace {
                                    order.addItemToBasket(
                                        activity: self.vc!,
                                        point: self.vc!.current_point!,
                                        offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
                                        }
                                }
                            }
                            
                            if !needToReplace {
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
                                    }
                            }
                            
                            self.vc!.presentPanModal(recVC)
                        } else {
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
                                }
                        }
                    }
                })
            }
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
                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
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
            let imageUrl = (self.field_2!["image_small"] as? String) ?? (self.field_2!["image"] as? String) ?? ""
            self.image_2.downloadToTableView(
                at: self,
                urlStr: imageUrl,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_2.layer.cornerRadius = 12
            self.image_2.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.price_2.text = String(format: "%g", self.field_2!["price"] as! Double) + " " + symbol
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
                let count = order.checkOfferInPoint(point_id: self.vc!.current_point_id!, offer_id: self.field_2!["id"] as! Int)
                let price = String(format: "%g", self.field_2!["price"] as! Double)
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
    
    weak var vc: PointTwoLevelChildrenViewController?
}

class PointTwoLevelChildrenViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointTwoLevelChildrenVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerlabel: UILabel!
    
    private weak var pickupOnlyLabel: UILabel?
    private weak var pickupView: UIView?
    private weak var pickupHeaderLabel: UILabel?
    private weak var pickupValueLabel: UILabel?
    
    var current_point_id: Int?
    var current_point: [String: Any]?
    var current_catalog_id: Int?
    var current_catalog_name = ""
    var offer_name = ""
    var sort = ""
    var property_ids = [Int]()
    
    var current_default_delivery_address = [String: Any]()
    
    var offer_total_count = 0
    var offer_page_count = 0
    var offer_page_current = 1
    var offer_page_size = OFFER_LIST_CNT
    
    var can_refresh = true
    
    var point_in_basket = false
    
    var DELIVERY_PICKUP_METHOD: String = "delivery"
    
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
        
        self.table_view.register(PointSortCell.self, forCellReuseIdentifier: "sort_cell")
        self.table_view.register(PointDeliveryPickupTitleCell.self, forCellReuseIdentifier: "delivery_pickup_title_cell")
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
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
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var tableViewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var basketLineView: UIView!
    @IBOutlet weak var basketLineLabel: UILabel!
    @IBOutlet weak var basketLineTextLabel: UILabel!
    func refreshBasketLine() {
        DispatchQueue.main.async(execute: {
            self.basketLineLabel.text = setLocale(name: "BASKET")
            let order = Order()
            self.point_in_basket = order.pointInBasket(point_id: self.current_point_id!)
            if self.point_in_basket {
                if self.current_point == nil {
                    return
                }
                self.basketLineView.isHidden = false
                self.tableViewBottomConstraint.constant = 90
                self.basketLineTextLabel.text = order.getBasketLineText(point_id: self.current_point_id!)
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
    
    func openOfferBottomSheet(field: [String: Any], index: Int) {
        let order = Order()
        order.checkBasketDeliveryMethod(activity: self, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async(execute: {
                if self.current_point == nil {
                    return
                }
                
                GloVar.shared.current_bottom_sheet_height = self.view.frame.height - 70
                
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetOfferInfoVC") as! BottomSheetOfferInfoViewController
                smallVC.parentVC = self
                smallVC.DELIVERY_PICKUP_METHOD = self.DELIVERY_PICKUP_METHOD
                smallVC.current_point = self.current_point
                smallVC.current_offer = field
                smallVC.sender_offer_index = index
                smallVC.transitioningDelegate = self
                smallVC.modalPresentationStyle = .fullScreen
                self.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    func openBasketVC() {
        DispatchQueue.main.async(execute: {
            let order = Order()
            var basket_list = order.getBasketOrderList()
            if basket_list.count > 0 {
                for i in 0...basket_list.count - 1 {
                    basket_list[i]["method"] = self.DELIVERY_PICKUP_METHOD
                }
                order.saveBasketOrderList(basket_list: basket_list)
            }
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
    
    func refreshPoint() {
        self.can_refresh = false
        
        self.refreshAddress()
        
        let point = Point()
        var params = [String: Any]()
        params["lat"] = self.current_default_delivery_address["lat"]
        params["lng"] = self.current_default_delivery_address["lng"]
        point.getPointItemFromServer(
            activity: self,
            id: String(self.current_point_id!),
            params: params as Any,
            success: {point_data in
                self.current_point = point_data
                self.refreshBasketLine()
                DispatchQueue.main.async(execute: {
                    self.headerlabel.text = self.current_catalog_name
                    
                    DispatchQueue.main.async {
                        self.basketFloatView.isHidden = !((point_data["share_link"] as? String ?? "") != "")
                    }
                    
                    self.refreshAll()
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshAll() {
        self.offer_total_count = 0
        self.offer_page_count = 0
        self.offer_page_current = 1
        self.offer_page_size = OFFER_LIST_CNT
        
        self.LIST = Array<[String: Any]>()
        self.OFFER_LIST = Array<[String: Any]>()
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
            
            // Карточка самовывоза в header (как на PointOneLevelVC)
            let section = self.current_point?["section"] as? [String: Any]
            let sectionKey = section?["key"] as? String ?? ""
            let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            
            let hasDelivery = self.current_point?["has_delivery"] as? Bool ?? true
            let hasPickup   = (self.current_point?["has_pickup"]  as? Bool ?? false) && isRestaurantOrShop
            
            if !isRestaurantOrShop {
                self.pickupOnlyLabel?.isHidden = true
                
                self.pickupView?.isHidden = false
                self.pickupHeaderLabel?.text = setLocale(name: "ADDRESS") + ":"
                
                let region = self.current_point?["region"] as? String ?? ""
                let street = self.current_point?["street"] as? String ?? ""
                let house  = self.current_point?["house"]  as? String ?? ""
                let address = self.current_point?["address"] as? String ?? ""
                self.pickupValueLabel?.text = (region.isEmpty && street.isEmpty) ? address : [region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                
                if let pv = self.pickupView {
                    self.table_view.tableHeaderView = pv
                }
            } else if !hasDelivery && hasPickup {
                self.pickupOnlyLabel?.isHidden = false
                self.pickupOnlyLabel?.text = setLocale(name: "ONLY_PICKUP")
                
                self.pickupView?.isHidden = false
                self.pickupHeaderLabel?.text = setLocale(name: "GET_HERE")
                
                let region = self.current_point?["region"] as? String ?? ""
                let street = self.current_point?["street"] as? String ?? ""
                let house  = self.current_point?["house"]  as? String ?? ""
                let address = self.current_point?["address"] as? String ?? ""
                self.pickupValueLabel?.text = (region.isEmpty && street.isEmpty) ? address : [region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                
                if let pv = self.pickupView {
                    self.table_view.tableHeaderView = pv
                }
            } else {
                self.pickupOnlyLabel?.isHidden = true
                self.pickupView?.isHidden = true
                self.table_view.tableHeaderView = nil
            }
        })
        //APP_IMAGE_CACHE.removeAllObjects()
        
        self.refreshOfferList(clear: true)
    }
    
    func refreshAddress() {
        let geo = Geo()
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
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
        params["catalog_id"] = self.current_catalog_id
        params["point_id"] = self.current_point_id
        params["name"] = self.offer_name
        params["page"] = self.offer_page_current
        params["page_size"] = self.offer_page_size
        params["sort"] = self.sort
        if let section = self.current_point?["section"] as? [String: Any], let key = section["key"] as? String {
            if key == "restaurant" || key == "shop" {
                params["method"] = self.DELIVERY_PICKUP_METHOD
            }
        }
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
                    
                    var titleItem = [String: Any]()
                    titleItem["cell"] = "delivery_pickup_title_cell"
                    titleItem["height"] = CGFloat(UITableView.automaticDimension)
                    self.LIST.append(titleItem)
                    
                    var sortItem = [String: Any]()
                    sortItem["cell"] = "sort_cell"
                    sortItem["height"] = CGFloat(0)
                    self.LIST.append(sortItem)
                    
                    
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
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    var OFFER_LIST = Array<[String: Any]>()
    
    let refresh_control = UIRefreshControl()
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        let before_rows = self.LIST.count - self.OFFER_LIST.count
        let div = self.OFFER_LIST.count % 2 > 0 ? 1 : 0
        let mod = Int(self.OFFER_LIST.count / 2)
        
        return mod + div + before_rows
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard indexPath.row >= 0 && indexPath.row < self.LIST.count else {
            return 0
        }
        if let height = self.LIST[indexPath.row]["height"] as? CGFloat, height > 0 {
            return height
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard indexPath.row >= 0 && indexPath.row < self.LIST.count else {
            return UITableViewCell()
        }
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        switch row["cell"] as! String {
        case "two_offer_cell":
            let before_rows = self.LIST.count - self.OFFER_LIST.count
            let index_1 = (indexPath.row - before_rows) * 2
            var index_2 = (indexPath.row - before_rows) * 2 + 1
            
            guard index_1 >= 0 && index_1 < self.OFFER_LIST.count else {
                return cell
            }
            
            if index_2 >= self.OFFER_LIST.count {
                index_2 = -1
            }
            
            (cell as! PointTwoLevelChildrenTwoOfferCell).refreshField_1(
                field: self.OFFER_LIST[index_1], index: indexPath.row, vc: self)
            
            if index_2 > -1 {
                (cell as! PointTwoLevelChildrenTwoOfferCell).refreshField_2(field: self.OFFER_LIST[index_2], index: indexPath.row)
            }
            break
        case "sort_cell":
            (cell as! PointSortCell).configure(vc: self)
            break
        case "delivery_pickup_title_cell":
            if let titleCell = cell as? PointDeliveryPickupTitleCell {
                if self.DELIVERY_PICKUP_METHOD == "pickup" {
                    titleCell.titleLabel.text = setLocale(name: "GOODS_FOR_PICKUP")
                } else {
                    titleCell.titleLabel.text = setLocale(name: "GOODS_FOR_DELIVERY")
                }
            }
            break
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
    
    var currentOffset = 0.0
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }
        
        self.currentOffset = self.table_view.contentOffset.y
        let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
        let deltaOffset = maximumOffset - self.currentOffset
        
        if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
            if self.offer_page_current < self.offer_page_count {
                self.offer_page_current = self.offer_page_current + 1
                self.refreshOfferList(clear: false)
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

extension PointTwoLevelChildrenViewController: BonsaiControllerDelegate {
    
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
