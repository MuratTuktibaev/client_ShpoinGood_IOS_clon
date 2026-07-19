//
//  BasketPageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class BasketPageBonusCell: UITableViewCell {
    @IBOutlet weak var bonusHeaderLabel: UILabel!
    @IBOutlet weak var bonusDescLabel: UILabel!
    @IBOutlet weak var bonusRadioImage: UIImageView!
    @IBOutlet weak var bonusContentView: UIView!
    @IBOutlet weak var bonusContentViewHeight: NSLayoutConstraint!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint?
    @IBOutlet weak var bonusSelectButton: MKButton!
    @IBAction func bonusSelectButtom_Click(_ sender: Any) {
        GloVar.shared.delay(bonusSelectButton.rippleDuration) {
            // Отключаем промокод при выборе бонусов
            self.vc!.current_order!["promo_selected"] = false
            self.vc!.current_order!["promo_code"] = ""
            self.vc!.current_order!["promotion_id"] = ""
            self.vc!.current_order!["discount"] = 0.0
            
            let was_selected = self.vc!.current_order!["bonus_selected"] as! Bool
            self.vc!.current_order!["bonus_selected"] = !was_selected
            
            // Если включаем бонусы, устанавливаем максимальное значение
            if !was_selected {
                self.vc!.bonuses = self.vc!.bonus_current
                self.vc!.current_order!["bonus"] = self.vc!.bonus_current
            } else {
                self.vc!.bonuses = 0.0
                self.vc!.current_order!["bonus"] = 0.0
            }
            
            DispatchQueue.main.async(execute: {
                self.vc!.table_view.reloadData()
            })
        }
    }
    @IBOutlet weak var bonusFieldHeaderLabel: UILabel!
    @IBOutlet weak var bonusField: UITextField!
    @IBAction func bonusField_Focus(_ sender: Any) {
        //bonusField.selectAll(nil)
        bonusField.becomeFirstResponder()
        bonusField.selectedTextRange = bonusField.textRange(from: bonusField.beginningOfDocument, to: bonusField.endOfDocument)
    }
    @IBAction func bonusField_Change(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            if self.bonusField.text == "" {
                self.bonusField.text = "0"
                self.vc!.bonuses = 0.0
                self.vc!.current_order!["bonus"] = self.vc!.bonuses
                self.vc!.refresh_after_text = true
            }
            
            self.vc!.bonuses = Double(self.bonusField.text!)!
            if self.vc!.current_order!["bonus"] as! Double != self.vc!.bonuses {
                self.vc!.current_order!["bonus"] = self.vc!.bonuses
                self.vc!.refresh_after_text = true
            }
            
            if self.vc!.bonuses > self.vc!.bonus_current {
                self.bonusField.layer.borderColor = COLOR_APP_RED.cgColor
            } else {
                self.bonusField.layer.borderColor = COLOR_APP_BACK.cgColor
            }
            self.bonusField.layer.masksToBounds = true
            self.bonusField.clipsToBounds = true
            self.layoutIfNeeded()
        })
    }
    @IBAction func bonusField_UnFocus(_ sender: Any) {
        if self.vc!.refresh_after_text {
            DispatchQueue.main.async(execute: {
                self.vc!.table_view.reloadData()
                self.layoutIfNeeded()
                self.vc!.refresh_after_text = false
            })
        }
    }
    @IBOutlet weak var clearBonusFieldButton: MKButton!
    @IBAction func clearBonusFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(clearBonusFieldButton.rippleDuration) {
            self.bonusField.text = "0"
            self.bonusField.selectAll(nil)
            self.vc!.bonuses = 0.0
            self.vc!.current_order!["bonus"] = self.vc!.bonuses
            
            DispatchQueue.main.async(execute: {
                self.layoutIfNeeded()
                self.vc!.table_view.reloadData()
            })
        }
    }
    @IBOutlet weak var bonusFieldDescLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.bonusHeaderLabel.text = setLocale(name: "BONUSES")
            self.bonusDescLabel.text = setLocale(name: "AVIALABLE_FOR_WRITE_OFF") + " " + String(format: "%g", self.vc!.bonus_current)
            
            if self.vc!.bonuses > 0.0 {
                // self.vc!.current_order!["promo_selected"] = false
                // self.vc!.current_order!["promo_code"] = ""
                // self.vc!.current_order!["promotion_id"] = ""
                // self.vc!.current_order!["discount"] = 0.0
//                self.vc!.current_order!["bonus_selected"] = true
//                self.bottomConstraint?.isActive = false
                
            }
            
            if self.vc!.current_order!["bonus_selected"] as! Bool {
                self.bonusRadioImage.image = UIImage(named: "icon_radio_active.png")
                self.bonusContentView.isHidden = false
//                self.bottomConstraint?.isActive = false
                self.bonusContentViewHeight.constant = 96.67
            } else {
                self.bonusRadioImage.image = UIImage(named: "icon_radio_unactive.png")
                self.bonusContentView.isHidden = true
//                self.bottomConstraint?.isActive = true
                self.bonusContentViewHeight.constant = 0
            }
            
            self.bonusFieldHeaderLabel.text = setLocale(name: "WRITE_OFF")
            self.bonusField.text = String(format: "%g", self.vc!.bonuses)
            
            self.bonusField.keyboardType = .numberPad
            
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.bonusField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 40, height: self.bonusField.frame.height))
            
            self.bonusField.leftView = paddingLeftView
            self.bonusField.leftViewMode = .always
            self.bonusField.rightView = paddingRightView
            self.bonusField.rightViewMode = .always
            self.bonusField.layer.cornerRadius = 12
            self.bonusField.layer.borderWidth = 1
            if self.vc!.bonuses > self.vc!.bonus_current {
                self.bonusField.layer.borderColor = COLOR_APP_RED.cgColor
                self.bonusField.textColor = COLOR_APP_RED
            } else {
                self.bonusField.layer.borderColor = COLOR_APP_BACK.cgColor
                self.bonusField.textColor = COLOR_APP_BLACK
            }
            self.bonusField.layer.masksToBounds = true
            self.bonusField.clipsToBounds = true
            
            self.bonusFieldDescLabel.text = setLocale(name: "CAN_USE_BONUSES_DESC_NEW").replacingOccurrences(of: "{number}", with: String(Int(self.vc!.bonus_current)))
            
            self.contentView.setNeedsLayout()
            self.contentView.layoutIfNeeded()
            // Обновление высоты ячейки в таблице
            UIView.performWithoutAnimation {
                self.vc?.table_view.beginUpdates()
                self.vc?.table_view.endUpdates()
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPageCashBackCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "ADD_BONUSES")
            self.valueLabel.text = "+" + String(format: "%g", self.vc!.current_order!["cashback"] as! Double)
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

// ****************************************

class BasketPagePointNameCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.vc!.current_order!["name"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPagePromoCodeCell: UITableViewCell {
    @IBOutlet weak var giftLabel: UILabel!
    @IBOutlet weak var promoLabel: UILabel!
    @IBOutlet weak var promoCheckImage: UIImageView!
    @IBOutlet weak var promoRadioImage: UIImageView!
    @IBOutlet weak var promoField: RoundedUIView!
    @IBOutlet weak var promoFieldHeight: NSLayoutConstraint!
    @IBOutlet weak var promoSelectButton: MKButton!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint?
    @IBAction func promoSelectButtom_Click(_ sender: Any) {
        GloVar.shared.delay(promoSelectButton.rippleDuration) {
            self.vc!.current_order!["promo_selected"] = !((self.vc!.current_order?["promo_selected"] as? Bool) ?? false)
            self.vc!.current_order!["promo_code"] = ""
            self.vc!.current_order!["promotion_id"] = ""
            self.vc!.current_order!["discount"] = 0.0
            // Отключаем бонусы при выборе промокода
            self.vc!.current_order!["bonus_selected"] = false
            self.vc!.bonuses = 0.0
            self.vc!.current_order!["bonus"] = self.vc!.bonuses
            
            DispatchQueue.main.async(execute: {
                self.vc!.table_view.reloadData()
            })
        }
    }
    @IBOutlet weak var openPromoBottomSheetButton: MKButton!
    @IBAction func openPromoBottomSheetButton_Click(_ sender: Any) {
        GloVar.shared.delay(openPromoBottomSheetButton.rippleDuration) {
            self.vc!.openPromoBottomSheet()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.giftLabel.text = setLocale(name: "PROMO_CODE")
            if self.vc!.current_order!["promo_code"] as! String == "" {
                self.promoLabel.text = setLocale(name: "ENTER_PROMO_CODE")
                self.promoLabel.textColor = COLOR_APP_TEXT_MIDDLE
                self.promoCheckImage.isHidden = true
            } else {
                self.promoLabel.text = self.vc!.current_order!["promo_code"] as? String
                self.promoLabel.textColor = COLOR_APP_TEXT_DARK
                self.promoCheckImage.isHidden = false
            }
            
            if self.vc!.current_order!["promo_selected"] as! Bool {
                self.promoRadioImage.image = UIImage(named: "icon_radio_active.png")
                self.promoField.isHidden = false
                self.bottomConstraint?.isActive = false
                self.promoFieldHeight.constant = 46
            } else {
                self.promoRadioImage.image = UIImage(named: "icon_radio_unactive.png")
                self.promoField.isHidden = true
                self.bottomConstraint?.isActive = true
                self.promoFieldHeight.constant = 0
            }
            
            let promotions = self.vc!.current_order!["promotions"] as! Array<[String: Any]>
            if promotions.count == 0 && self.vc!.bonus_enabled == false {
//                self.promoRadioImage.isHidden = true
//                self.promoSelectButton.isHidden = true
                self.promoField.isHidden = false
//                self.bottomConstraint?.isActive = false
                self.promoLabel.text = setLocale(name: "NO")
            } else {
//                self.bottomConstraint?.isActive = true
//                self.promoRadioImage.isHidden = false
//                self.promoSelectButton.isHidden = false
            }
            self.contentView.setNeedsLayout()
            self.contentView.layoutIfNeeded()
            // Обновление высоты ячейки в таблице
            UIView.performWithoutAnimation {
                self.vc?.table_view.beginUpdates()
                self.vc?.table_view.endUpdates()
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPageTwoTextCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            
            self.headerLabel.text = self.field!["label"] as? String
            switch self.field!["label"] as? String {
            case setLocale(name: "DISCOUNT"):
                self.valueLabel.text = String(format: "%g", self.vc!.current_order!["discount"] as! Double) + symbol
                break
            case setLocale(name: "DELIVERY"):
                if self.vc!.current_order!["delivery_cost"] as! Double == 0 {
                    self.valueLabel.text = setLocale(name: "FREE")
                } else {
                    self.valueLabel.text = String(format: "%g", self.vc!.current_order!["delivery_cost"] as! Double) + symbol
                }
                break
            case setLocale(name: "SERVICE_COST"):
                if self.vc!.current_order!["service_cost"] as! Double == 0 {
                    self.valueLabel.text = setLocale(name: "FREE")
                } else {
                    self.valueLabel.text = String(format: "%g", self.vc!.current_order!["service_cost"] as! Double) + symbol
                }
                break
            // Доставка/Самовывоз метод
            case setLocale(name: "DELIVERY_TYPE"):
                let method = self.vc!.current_order?["method"] as? String ?? "delivery"
                self.valueLabel.text = method == "pickup" ? setLocale(name: "PICKUP") : setLocale(name: "DELIVERY")
                break
            // Адрес самовывоза
            case setLocale(name: "GET_HERE"):
                let city = (self.vc!.current_order?["city"] as? [String: Any])?["name"] as? String ?? ""
                let region = self.vc!.current_order?["region"] as? String ?? ""
                let street = self.vc!.current_order?["street"] as? String ?? ""
                let house  = self.vc!.current_order?["house"]  as? String ?? ""
                self.valueLabel.text = [city, region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPageItogoCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var oldCostLabel: UILabel!
    @IBOutlet weak var newCostLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "TOTAL")
            
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            
            var total_cost: Double = 0
            let items = self.vc!.current_order!["items"] as! Array<[String: Any]>
            switch self.vc!.current_order!["offers_type"] as! String {
            case "products":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let price = items[i]["price"] as! Double
                        let count = items[i]["count"] as! Int
                        total_cost = total_cost + (price * Double(count)) // Мурат убрал умножение на количество (price * Double(count))
                    }
                }
                break
            case "services":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let price = items[i]["price"] as! Double
                        let count = items[i]["count"] as! Int
                        total_cost = total_cost + price * Double(count) //Мурат убрал умножение на количество (price * Double(count))
                    }
                }
                break
            case "events":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let variant = items[i]["variant"] as! [String: Any]
                        let price = variant["price"] as! Double
                        let count = variant["count"] as! Int
                        total_cost = total_cost + price  * Double(count) //Мурат убрал умножение на количество (price * Double(count))
                    }
                }
                break
            default:
                break
            }
            
            // Доставка
            if self.vc!.current_order!["has_delivery"] as! Bool {
                let delivery_cost = self.vc!.current_order!["delivery_cost"] as! Double
                total_cost = total_cost + delivery_cost
            }
            
            if (
                self.vc!.current_order!["discount"] as! Double > 0.0 ||
                self.vc!.current_order!["bonus"] as! Double > 0.0
            ) {
                self.oldCostLabel.isHidden = false
                self.newCostLabel.isHidden = false
                
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: String(format: "%.0f", total_cost) + symbol)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.oldCostLabel.attributedText = attributeString
                
                let discount = self.vc!.current_order!["discount"] as! Double
                let bonus = self.vc!.current_order!["bonus"] as! Double
                let cost_with_discount = total_cost - discount - bonus
                self.newCostLabel.text = String(format: "%.0f",cost_with_discount) + symbol
                
                // Показ/скрытие текста о минимальном заказе и кнопки
                let min_cost = self.vc!.current_order!["min_cost"] as! Double
                if cost_with_discount < min_cost {
                    DispatchQueue.main.async(execute: {
                        self.vc!.place_blocked = true
                        
                        var add_cost_text = setLocale(name: "ADD_PRODUCT_FOR_SUM")
                        let add_cost = String(format: "%.0f", min_cost - cost_with_discount) + symbol
                        add_cost_text = add_cost_text.replacingOccurrences(of: "{sum}", with: add_cost)
                        self.vc!.addCostTextLabel.text = add_cost_text
                        self.vc!.minCostTextLabel.text = setLocale(name: "MINIMAL_ORDER_AMOUNT") + " - " + String(format: "%.0f",min_cost) + symbol
                        self.vc!.minCostTextView.isHidden = false
                        self.vc!.tableViewTopConstraint.constant = 70
                        self.vc!.placeOrderButton.backgroundColor = COLOR_APP_BACK
                        self.vc!.placeOrderButton.tintColor = COLOR_APP_TEXT_MIDDLE
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        self.vc!.place_blocked = false
                        self.vc!.minCostTextView.isHidden = true
                        self.vc!.tableViewTopConstraint.constant = 0
                        self.vc!.placeOrderButton.backgroundColor = COLOR_APP_PURPLE
                        self.vc!.placeOrderButton.tintColor = COLOR_APP_WHITE
                    })
                }
            } else {
                self.oldCostLabel.isHidden = true
                self.newCostLabel.isHidden = false
                self.newCostLabel.text = String(format: "%.0f", total_cost) + symbol
                
                // Показ/скрытие текста о минимальном заказе и кнопки
                let min_cost = self.vc!.current_order!["min_cost"] as! Double
                if total_cost < min_cost {
                    DispatchQueue.main.async(execute: {
                        self.vc!.place_blocked = true
                        
                        var add_cost_text = setLocale(name: "ADD_PRODUCT_FOR_SUM")
                        let add_cost = String(format: "%.0f", min_cost - total_cost) + symbol
                        add_cost_text = add_cost_text.replacingOccurrences(of: "{sum}", with: add_cost)
                        self.vc!.addCostTextLabel.text = add_cost_text
                        self.vc!.minCostTextLabel.text = setLocale(name: "MINIMAL_ORDER_AMOUNT") + " - " + String(format: "%.0f", min_cost) + symbol
                        self.vc!.minCostTextView.isHidden = false
                        self.vc!.tableViewTopConstraint.constant = 70
                        self.vc!.placeOrderButton.backgroundColor = COLOR_APP_BACK
                        self.vc!.placeOrderButton.tintColor = COLOR_APP_TEXT_MIDDLE
                        
                        self.vc!.minCostTextView.isHidden = false
                        self.vc!.tableViewTopConstraint.constant = 70
                        self.vc!.placeOrderButton.backgroundColor = COLOR_APP_BACK
                        self.vc!.placeOrderButton.tintColor = COLOR_APP_TEXT_MIDDLE
                    })
                    
                } else {
                    DispatchQueue.main.async(execute: {
                        self.vc!.place_blocked = false
                        self.vc!.minCostTextView.isHidden = true
                        self.vc!.tableViewTopConstraint.constant = 0
                        self.vc!.placeOrderButton.backgroundColor = COLOR_APP_PURPLE
                        self.vc!.placeOrderButton.tintColor = COLOR_APP_WHITE
                    })
                }
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

// ****************************************

class BasketPageOfferProductCell: UITableViewCell, UIViewControllerTransitioningDelegate {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    
    @IBOutlet weak var comboItems: UIView!
    @IBOutlet weak var comboItemLabel: UILabel!
    
    @IBOutlet weak var comboDescHeight: NSLayoutConstraint!
    @IBOutlet weak var changeLabel: UILabel!
    @IBAction func changeButton_Click(_ sender: UIButton) {
        DispatchQueue.main.async(execute:  {
            GloVar.shared.current_bottom_sheet_height = self.vc!.view.frame.height - 70
            
            let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "BottomSheetOfferInfoVC") as! BottomSheetOfferInfoViewController
            smallVC.parentVC = self.vc!
            smallVC.current_point = self.vc!.current_order
            smallVC.current_offer = self.field
            smallVC.sender_offer_index = self.index
            smallVC.isEditingMode = true
            smallVC.modalPresentationStyle = .fullScreen
            self.vc!.present(smallVC, animated: true, completion: nil)
        })
    }
    
    @IBOutlet weak var minusButton: MKButton!
    @IBAction func minusButton_Click(_ sender: Any) {
        GloVar.shared.delay(minusButton.rippleDuration) {
            ProgressHUD.show()
            
            var order_index = -1
            var offer_index = -1
            
            if self.vc!.basket_order_list!.count > 0 {
                for i in 0...self.vc!.basket_order_list!.count - 1 {
                    if self.vc!.basket_order_list![i]["id"] as! Int == self.vc!.current_order!["id"] as! Int {
                        var items = self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>
                        order_index = i
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["id"] as! Int == self.field!["id"] as! Int {
                                    
                                    if items[j]["variants_type"] as! String == "combo" {
                                        if items[j]["combo_index"] as! String == self.field!["combo_index"] as! String {
                                            let count = items[j]["count"] as! Int - 1
                                            if count == 0 {
                                                offer_index = j
                                            } else {
                                                items[j]["count"] = count
                                                self.vc!.basket_order_list![i]["items"] = items
                                            }
                                            break
                                        }
                                    } else {
                                        let count = items[j]["count"] as! Int - 1
                                        if count == 0 {
                                            offer_index = j
                                        } else {
                                            items[j]["count"] = count
                                            self.vc!.basket_order_list![i]["items"] = items
                                        }
                                        break
                                    }
                                }
                            }
                        }
                        break
                    }
                }
            }
            
            // Удаляем заказ
            if offer_index != -1 {
                var items = self.vc!.basket_order_list![order_index]["items"] as! Array<[String: Any]>
                items.remove(at: offer_index)
                self.vc!.basket_order_list![order_index]["items"] = items
            }
            
            if (self.vc!.basket_order_list![order_index]["items"] as! Array<[String: Any]>).count == 0 {
                self.vc!.basket_order_list!.remove(at: order_index)
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: self.vc!.basket_order_list!)
            self.vc!.basket_order_list! = order.getBasketOrderList()
            if self.vc!.basket_order_list!.count == 0 {
                self.vc!.refreshBasket()
            } else {
                self.vc!.current_order = self.vc!.basket_order_list![order_index]
                self.vc!.refreshPage()
            }
        }
    }
    
    @IBOutlet weak var plusButton: MKButton!
    @IBAction func plusButton_Click(_ sender: Any) {
        GloVar.shared.delay(plusButton.rippleDuration) {
            ProgressHUD.show()
            
            var order_index = -1
            
            if self.vc!.basket_order_list!.count > 0 {
                for i in 0...self.vc!.basket_order_list!.count - 1 {
                    if self.vc!.basket_order_list![i]["id"] as! Int == self.vc!.current_order!["id"] as! Int {
                        var items = self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>
                        order_index = i
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["id"] as! Int == self.field!["id"] as! Int {
                                    if items[j]["variants_type"] as! String == "combo" {
                                        if items[j]["combo_index"] as! String == self.field!["combo_index"] as! String {
                                            let count = items[j]["count"] as! Int + 1
                                            items[j]["count"] = count
                                            self.vc!.basket_order_list![i]["items"] = items
                                            break
                                        }
                                    } else {
                                        let count = items[j]["count"] as! Int + 1
                                        items[j]["count"] = count
                                        self.vc!.basket_order_list![i]["items"] = items
                                        break
                                    }
                                }
                            }
                        }
                        break
                    }
                }
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: self.vc!.basket_order_list!)
            
            if self.vc!.basket_order_list!.count == 0 {
                self.vc!.refreshBasket()
            } else {
                self.vc!.current_order = self.vc!.basket_order_list![order_index]
                self.vc!.refreshPage()
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            var quantity = ""
            var unit = ""
            if self.field!["unit"] is NSNull {
                unit = ""
                quantity = ""
            } else {
                unit = self.field!["unit"] as! String
                quantity = String(format: "%g", self.field!["quantity"] as! Double)
            }
            let count = self.field!["count"] as! Double //Мурат добавление количесвто и сумм
            let price = self.field!["price"] as! Double
            let sum = count * price
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                //price_str = String(format: "%g", sum) + symbol // Мурат поменял price на sum
                price_str = String(format: "%.0f", sum) + symbol // Мурат поменял format
            }
            self.offerNameLabel.text = self.field!["name"] as? String
            let mutableString = NSMutableAttributedString(string: "")
            
            let nameAttributedString = NSAttributedString(string: (self.field!["name"] as? String)!, attributes: [
                .font: UIFont(name: "Rubik", size: 14)!,
                .foregroundColor: UIColor.init(hex: "#333333")!
            ])
            
            let quantityAttributedString = NSAttributedString(string: (self.field!["count"] as? String ?? "") + " "  + quantity + " " + unit, attributes: [
                .font: UIFont(name: "Rubik", size: 14)!,
                .foregroundColor: UIColor.init(hex: "#6D7885")!
            ])
            
            mutableString.append(nameAttributedString)
            mutableString.append(quantityAttributedString)
            
            self.offerNameLabel.attributedText = mutableString
            self.changeLabel.text = setLocale(name: "TO_CHANGE")
            
            //            self.offerQuantityLabel.text = quantity + " " + unit
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String(self.field!["count"] as! Int)
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true
            
            
            self.vc!.table_view.beginUpdates()
            if let property_names = self.field!["property_names"] as? [String], property_names.count > 0 {
                self.comboDescHeight.constant = 60
                self.comboItems.isHidden = false
                self.comboItemLabel.text = property_names.joined(separator: ", ")
            } else {
                self.comboDescHeight.constant = 0
                self.comboItems.isHidden = true
            }
            self.layoutIfNeeded()
            self.vc!.table_view.endUpdates()
            
            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: self.field!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPageSwitchCulteryCell: UITableViewCell, UIViewControllerTransitioningDelegate {
   
    private weak var titleLabel: UILabel!
    private weak var switchButton: UISwitch!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        makeTitleLabel()
        makeSwichButton()
        
        switchButton.addTarget(self, action: #selector(switcherHandler), for: .valueChanged)
    }
    
    @objc func switcherHandler() {
        self.vc?.need_cultery = self.switchButton.isOn
        if !self.switchButton.isOn {
            self.vc?.current_order!["cultery_count"] = nil
        }
        self.vc?.refreshBasket()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        self.switchButton.isOn = vc.need_cultery
    }
     
    func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "CUTLERY")
        titleLabel.textAlignment = .left
        
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.leading.equalToSuperview().inset(20)
            make.trailing.equalToSuperview().inset(130)
        }
        
        self.titleLabel = titleLabel
    }
    
    private func makeSwichButton() {
        let switchButton = UISwitch()
        switchButton.isOn = false
        switchButton.onTintColor = UIColor.appColorPurple
        
        contentView.addSubview(switchButton)
        switchButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(20)
            make.centerY.equalTo(titleLabel.snp.centerY)
        }
        
        self.switchButton = switchButton
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}


class BasketPageCulteryCell: UITableViewCell, UIViewControllerTransitioningDelegate {
    private weak var titleLabel: UILabel!
    private weak var basketContainerView: UIView!
    private weak var minusButton: UIButton!
    private weak var countLabel: UILabel!
    private weak var plusButton: UIButton!
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        makeRightButtons()
        makeTitleLabel()
        
        minusButton.addAction { [weak self] in guard let self = self else { return }
            if let vc = vc {
                if vc.cultery_count > 1 {
                    vc.cultery_count -= 1
                } else {
                    vc.cultery_count = 1
                }
                countLabel.text = String(vc.cultery_count)
                vc.current_order!["cultery_count"] = String(vc.cultery_count)
            }
            
        }
        
        plusButton.addAction { [weak self] in guard let self = self else { return }
            if let vc = vc {
                vc.cultery_count += 1
                countLabel.text = String(vc.cultery_count)
                vc.current_order!["cultery_count"] = String(vc.cultery_count)
            }
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        self.countLabel.text = String(vc.cultery_count)
        
        self.field = field
        self.index = index
        self.vc = vc
    }
     
   
    private func makeRightButtons() {
        let basketContainerView = UIView()
        basketContainerView.backgroundColor = .clear
        
        contentView.addSubview(basketContainerView)
        basketContainerView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.bottom.equalToSuperview().offset(-16)
            $0.trailing.equalToSuperview().offset(-20)
            $0.height.equalTo(28)
            $0.width.greaterThanOrEqualTo(98)
        }
        
        let minusButton = UIButton(type: .system)
        minusButton.backgroundColor = .appColorWhite
        minusButton.setImage(UIImage(resource: .basketMinusIcon).withRenderingMode(.alwaysOriginal), for: .normal)
        
        basketContainerView.addSubview(minusButton)
        minusButton.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview()
            $0.size.equalTo(28)
        }
        
        let countLabel = UILabel()
        countLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        countLabel.textColor = UIColor.appColorTextDark
        countLabel.text = "1"
        countLabel.textAlignment = .center
        countLabel.numberOfLines = 1
        
        basketContainerView.addSubview(countLabel)
        countLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(minusButton.snp.trailing).offset(5)
        }
        
        let plusButton = UIButton(type: .system)
        plusButton.backgroundColor = .appColorWhite
        plusButton.setImage(UIImage(resource: .basketPlusIcon).withRenderingMode(.alwaysOriginal), for: .normal)
        
        basketContainerView.addSubview(plusButton)
        plusButton.snp.makeConstraints {
            $0.trailing.top.bottom.equalToSuperview()
            $0.leading.equalTo(countLabel.snp.trailing).offset(5)
            $0.size.equalTo(28)
        }
        
        self.basketContainerView = basketContainerView
        self.minusButton = minusButton
        self.countLabel = countLabel
        self.plusButton = plusButton
    }
    
    func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "QUANTITY")
        titleLabel.textAlignment = .left
        
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(basketContainerView.snp.centerY)
            make.leading.equalToSuperview().inset(20)
            make.trailing.lessThanOrEqualTo(basketContainerView.snp.leading)
        }
        
        self.titleLabel = titleLabel
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
  
}


class BasketPageOfferProductGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var giftNameLabel: UILabel!
    @IBOutlet weak var giftRadioImage: UIImageView!
    @IBOutlet weak var giftSelectButton: MKButton!
    @IBAction func giftSelectButtom_Click(_ sender: Any) {
        GloVar.shared.delay(giftSelectButton.rippleDuration) {
            self.vc!.current_order!["promo_selected"] = false
            self.vc!.current_order!["promo_code"] = ""
            self.vc!.current_order!["discount"] = 0.0
            
            self.vc!.current_order!["promotion_id"] = String(self.field!["id"] as! Int)
            
            self.vc!.current_order!["bonus_selected"] = false
            self.vc!.bonuses = 0.0
            self.vc!.current_order!["bonus"] = self.vc!.bonuses
            
            DispatchQueue.main.async(execute: {
                self.vc!.table_view.reloadData()
            })
        }
    }
    
    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let gift = self.field!["gift"] as! [String: Any]
            
            var quantity = ""
            var unit = ""
            if gift["unit"] is NSNull {
                unit = ""
                quantity = ""
            } else {
                unit = gift["unit"] as! String
                quantity = String(format: "%g", gift["quantity"] as! Double)
            }
            self.giftNameLabel.text = self.field!["name"] as? String
            self.offerNameLabel.text = gift["name"] as? String
            self.offerQuantityLabel.text = quantity + " " + unit
            self.offerPriceLabel.text = "0" + symbol
            self.offerCountLabel.text = "1" + " " + setLocale(name: "UNIT")
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true
            
            if self.vc!.current_order!["promotion_id"] as! String == String(self.field!["id"] as! Int) {
                self.giftRadioImage.image = UIImage(named: "icon_radio_active.png")
            } else {
                self.giftRadioImage.image = UIImage(named: "icon_radio_unactive.png")
            }
            
            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: gift["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

// ****************************************

class BasketPageOfferServiceCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    
    @IBOutlet weak var minusButton: MKButton!
    @IBAction func minusButton_Click(_ sender: Any) {
        GloVar.shared.delay(minusButton.rippleDuration) {
            ProgressHUD.show()
            
            var order_index = -1
            var offer_index = -1
            
            if self.vc!.basket_order_list!.count > 0 {
                for i in 0...self.vc!.basket_order_list!.count - 1 {
                    if self.vc!.basket_order_list![i]["id"] as! Int == self.vc!.current_order!["id"] as! Int {
                        var items = self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>
                        order_index = i
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["id"] as! Int == self.field!["id"] as! Int {
                                    if self.field!["variants_type"] as! String == "combo" {
                                        if (items[j]["combo_index"] as? String ?? "2") == (self.field!["combo_index"] as? String ?? "2")
                                            && items[j]["randomIdentityForCombo"] as? Int == self.field!["randomIdentityForCombo"] as? Int {
                                            let count = items[j]["count"] as! Int - 1
                                            if count == 0 {
                                                offer_index = j
                                            } else {
                                                items[j]["count"] = count
                                                self.vc!.basket_order_list![i]["items"] = items
                                            }
                                            break
                                        }
                                        
                                    } else {
                                        let count = items[j]["count"] as! Int - 1
                                        if count == 0 {
                                            offer_index = j
                                        } else {
                                            items[j]["count"] = count
                                            self.vc!.basket_order_list![i]["items"] = items
                                        }
                                        break
                                    }
                                }
                            }
                        }
                        break
                    }
                }
            }
            
            // Удаляем заказ
            if offer_index != -1 {
                var items = self.vc!.basket_order_list![order_index]["items"] as! Array<[String: Any]>
                items.remove(at: offer_index)
                self.vc!.basket_order_list![order_index]["items"] = items
            }
            
            if (self.vc!.basket_order_list![order_index]["items"] as! Array<[String: Any]>).count == 0 {
                self.vc!.basket_order_list!.remove(at: order_index)
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: self.vc!.basket_order_list!)
            self.vc!.basket_order_list! = order.getBasketOrderList()
            if self.vc!.basket_order_list!.count == 0 {
                self.vc!.refreshBasket()
            } else {
                self.vc!.current_order = self.vc!.basket_order_list![order_index]
                self.vc!.refreshPage()
            }
        }
    }
    
    @IBOutlet weak var plusButton: MKButton!
    @IBAction func plusButton_Click(_ sender: Any) {
        GloVar.shared.delay(plusButton.rippleDuration) {
            ProgressHUD.show()
            
            var order_index = -1
            
            if self.vc!.basket_order_list!.count > 0 {
                for i in 0...self.vc!.basket_order_list!.count - 1 {
                    if self.vc!.basket_order_list![i]["id"] as! Int == self.vc!.current_order!["id"] as! Int {
                        var items = self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>
                        order_index = i
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["id"] as! Int == self.field!["id"] as! Int {
                                    if self.field!["variants_type"] as! String == "combo" {
                                        if (items[j]["combo_index"] as? String ?? "1") == (self.field!["combo_index"] as? String ?? "2")
                                            && items[j]["randomIdentityForCombo"] as? Int == self.field!["randomIdentityForCombo"] as? Int {
                                            let count = items[j]["count"] as! Int + 1
                                            items[j]["count"] = count
                                            self.vc!.basket_order_list![i]["items"] = items
                                            break
                                        }
                                    } else {
                                        let count = items[j]["count"] as! Int + 1
                                        items[j]["count"] = count
                                        self.vc!.basket_order_list![i]["items"] = items
                                        break
                                    }
                                }
                            }
                        }
                        break
                    }
                }
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: self.vc!.basket_order_list!)
            
            if self.vc!.basket_order_list!.count == 0 {
                self.vc!.refreshBasket()
            } else {
                self.vc!.current_order = self.vc!.basket_order_list![order_index]
                self.vc!.refreshPage()
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let quantity = String(format: "%g", self.field!["quantity"] as! Double)
            var unit = ""
            if self.field!["unit"] is NSNull {
                unit = ""
            } else {
                unit = self.field!["unit"] as! String
            }
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                //price_str = String(format: "%g", price) + symbol // Мурат поменял format
                price_str = String(format: "%.0f", price) + symbol
            }
            self.offerNameLabel.text = self.field!["name"] as? String
            self.offerQuantityLabel.text = quantity + " " + unit
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String(self.field!["count"] as! Int)
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true
            
            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: self.field!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPageOfferServiceGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var giftNameLabel: UILabel!
    @IBOutlet weak var giftRadioImage: UIImageView!
    @IBOutlet weak var giftSelectButton: MKButton!
    @IBAction func giftSelectButtom_Click(_ sender: Any) {
        GloVar.shared.delay(giftSelectButton.rippleDuration) {
            self.vc!.current_order!["promo_selected"] = false
            self.vc!.current_order!["promo_code"] = ""
            self.vc!.current_order!["discount"] = 0.0
            
            self.vc!.current_order!["promotion_id"] = String(self.field!["id"] as! Int)
            
            self.vc!.current_order!["bonus_selected"] = false
            self.vc!.bonuses = 0.0
            self.vc!.current_order!["bonus"] = self.vc!.bonuses
            
            DispatchQueue.main.async(execute: {
                self.vc!.table_view.reloadData()
            })
        }
    }
    
    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let gift = self.field!["gift"] as! [String: Any]
            
            var quantity = ""
            var unit = ""
            if gift["unit"] is NSNull {
                unit = ""
                quantity = ""
            } else {
                unit = gift["unit"] as! String
                quantity = String(format: "%g", gift["quantity"] as! Double)
            }
            self.giftNameLabel.text = self.field!["name"] as? String
            self.offerNameLabel.text = gift["name"] as? String
            self.offerQuantityLabel.text = quantity + " " + unit
            self.offerPriceLabel.text = "0" + symbol
            self.offerCountLabel.text = "1" + " " + setLocale(name: "UNIT")
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true
            
            if self.vc!.current_order!["promotion_id"] as! String == String(self.field!["id"] as! Int) {
                self.giftRadioImage.image = UIImage(named: "icon_radio_active.png")
            } else {
                self.giftRadioImage.image = UIImage(named: "icon_radio_unactive.png")
            }
            
            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: gift["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

// ****************************************

class BasketPageOfferEventCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerDateLabel: UILabel!
    @IBOutlet weak var offerTimeLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let variant = self.field!["variant"] as! [String: Any]
            let image = self.field!["image"] as! String
            
            self.offerNameLabel.text = self.field!["name"] as? String
            let dt = variant["date"] as! String
            let tm = variant["time"] as! String
            self.offerDateLabel.text = setLocale(name: "DATE_LABEL") + ": " + dt
            self.offerTimeLabel.text = setLocale(name: "TIME_LABEL") + ": " + tm
            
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
    weak var vc: BasketPageViewController?
}

class BasketPageOfferEventVariantCell: UITableViewCell {
    @IBOutlet weak var offerVariantNameLabel: UILabel!
    @IBOutlet weak var offerVariantPriceLabel: UILabel!
    @IBOutlet weak var offerVariantCountLabel: UILabel!
    
    @IBOutlet weak var minusButton: MKButton!
    @IBAction func minusButton_Click(_ sender: Any) {
        GloVar.shared.delay(minusButton.rippleDuration) {
            ProgressHUD.show()
            
            var order_index = -1
            var offer_index = -1
            
            if self.vc!.basket_order_list!.count > 0 {
                for i in 0...self.vc!.basket_order_list!.count - 1 {
                    if self.vc!.basket_order_list![i]["id"] as! Int == self.vc!.current_order!["id"] as! Int {
                        var items = self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>
                        order_index = i
                        var all_count = 0
                        var is_current_offer = false
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                var variant = items[j]["variant"] as! [String: Any]
                                let field_variant = self.field!["variant"] as! [String: Any]
                                if (
                                    items[j]["id"] as! Int == self.field!["id"] as! Int &&
                                    variant["id"] as! Int == field_variant["id"] as! Int
                                ) {
                                    is_current_offer = true
                                    
                                    var count = variant["count"] as! Int - 1
                                    if count < 0 {
                                        count = 0
                                        variant["count"] = count
                                        items[j]["variant"] = variant
                                        self.vc!.basket_order_list![i]["items"] = items
                                    } else {
                                        variant["count"] = count
                                        items[j]["variant"] = variant
                                        self.vc!.basket_order_list![i]["items"] = items
                                    }
                                }
                                let count = ((self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>)[j]["variant"] as! [String: Any])["count"] as! Int
                                all_count = all_count + count
                            }
                        }
                        if is_current_offer && all_count == 0 {
                            offer_index = i
                        }
                        break
                    }
                }
            }
            
            // Удаляем заказ
            if offer_index != -1 {
                self.vc!.basket_order_list!.remove(at: order_index)
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: self.vc!.basket_order_list!)
            self.vc!.basket_order_list! = order.getBasketOrderList()
            if self.vc!.basket_order_list!.count == 0 {
                self.vc!.refreshBasket()
            } else {
                self.vc!.refreshPage()
            }
        }
    }
    
    @IBOutlet weak var plusButton: MKButton!
    @IBAction func plusButton_Click(_ sender: Any) {
        GloVar.shared.delay(plusButton.rippleDuration) {
            ProgressHUD.show()
            
            if self.vc!.basket_order_list!.count > 0 {
                for i in 0...self.vc!.basket_order_list!.count - 1 {
                    if self.vc!.basket_order_list![i]["id"] as! Int == self.vc!.current_order!["id"] as! Int {
                        var items = self.vc!.basket_order_list![i]["items"] as! Array<[String: Any]>
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                var variant = items[j]["variant"] as! [String: Any]
                                let field_variant = self.field!["variant"] as! [String: Any]
                                if (
                                    items[j]["id"] as! Int == self.field!["id"] as! Int &&
                                    variant["id"] as! Int == field_variant["id"] as! Int
                                ) {
                                    let count = variant["count"] as! Int + 1
                                    variant["count"] = count
                                    items[j]["variant"] = variant
                                    self.vc!.basket_order_list![i]["items"] = items
                                }
                            }
                        }
                        break
                    }
                }
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: self.vc!.basket_order_list!)
            self.vc!.basket_order_list! = order.getBasketOrderList()
            if self.vc!.basket_order_list!.count == 0 {
                self.vc!.refreshBasket()
            } else {
                self.vc!.refreshPage()
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let variant = self.field!["variant"] as! [String: Any]
            let price = variant["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                //price_str = String(format: "%g", price) + symbol  //Мурат поменял формат
                price_str = String(format: "%.0f", price) + symbol
            }
            self.offerVariantNameLabel.text = variant["name"] as? String
            self.offerVariantPriceLabel.text = price_str
            self.offerVariantCountLabel.text = String(variant["count"] as! Int)
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

class BasketPageOfferEventGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var giftNameLabel: UILabel!
    @IBOutlet weak var giftRadioImage: UIImageView!
    @IBOutlet weak var giftSelectButton: MKButton!
    @IBAction func giftSelectButtom_Click(_ sender: Any) {
        GloVar.shared.delay(giftSelectButton.rippleDuration) {
            self.vc!.current_order!["promo_selected"] = false
            self.vc!.current_order!["promo_code"] = ""
            self.vc!.current_order!["discount"] = 0.0
            
            self.vc!.current_order!["promotion_id"] = String(self.field!["id"] as! Int)
            
            self.vc!.current_order!["bonus_selected"] = false
            self.vc!.bonuses = 0.0
            self.vc!.current_order!["bonus"] = self.vc!.bonuses
            
            DispatchQueue.main.async(execute: {
                self.vc!.table_view.reloadData()
                self.vc!.view.layoutIfNeeded()
            })
        }
    }
    
    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerDateLabel: UILabel!
    @IBOutlet weak var offerTimeLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let gift = self.field!["gift"] as! [String: Any]
            let image = gift["image"] as! String
            
            self.giftNameLabel.text = self.field!["name"] as? String
            
            self.offerNameLabel.text = gift["name"] as? String
            self.offerDateLabel.text = ""
            self.offerTimeLabel.text = ""
            
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true
            
            if self.vc!.current_order!["promotion_id"] as! String == String(self.field!["id"] as! Int) {
                self.giftRadioImage.image = UIImage(named: "icon_radio_active.png")
            } else {
                self.giftRadioImage.image = UIImage(named: "icon_radio_unactive.png")
            }
            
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
    weak var vc: BasketPageViewController?
}

class BasketPageOfferEventVariantGiftCell: UITableViewCell {
    @IBOutlet weak var offerVariantNameLabel: UILabel!
    @IBOutlet weak var offerVariantPriceLabel: UILabel!
    @IBOutlet weak var offerVariantCountLabel: UILabel!
    @IBOutlet weak var backView: UIView!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        DispatchQueue.main.async(execute: {
            if self.field!["last_variant"] as! Bool {
                // Фон всплывающего окна
                self.backView.layer.masksToBounds = true
                self.backView.layer.cornerRadius = 12
                self.backView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
            }
            
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.offerVariantNameLabel.text = self.field!["name"] as? String
            self.offerVariantPriceLabel.text = "0" + symbol
            self.offerVariantCountLabel.text = "1" + " " + setLocale(name: "UNIT")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}

// ****************************************
class BasketPagePickupAddressCell: UITableViewCell {
    
    private weak var headerLabel: UILabel?
    private weak var addressLabel: UILabel?
    private weak var copyButton: UIButton?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        selectionStyle = .none
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        let header = UILabel()
        header.font = UIFont(name: "Rubik-Regular", size: 14)
        header.textColor = UIColor.appColorTextMiddle
        header.text = setLocale(name: "ADDRESS")
        header.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(header)
        
        let address = UILabel()
        address.font = UIFont(name: "Rubik-Regular", size: 16)
        address.textColor = UIColor.appColorTextDark
        address.numberOfLines = 0
        address.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(address)
        
        let copy = UIButton(type: .system)
        copy.setImage(UIImage(named: "copy_icon")?.withTintColor(.appColorTextDark, renderingMode: .alwaysOriginal), for: .normal)
        copy.translatesAutoresizingMaskIntoConstraints = false
        copy.addTarget(self, action: #selector(copyAddress), for: .touchUpInside)
        contentView.addSubview(copy)
        
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            header.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: copy.leadingAnchor, constant: -8),
            
            address.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 2),
            address.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            address.trailingAnchor.constraint(equalTo: copy.leadingAnchor, constant: -8),
            address.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            
            copy.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            copy.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            copy.widthAnchor.constraint(equalToConstant: 28),
            copy.heightAnchor.constraint(equalToConstant: 28)
        ])
        
        self.headerLabel = header
        self.addressLabel = address
        self.copyButton = copy
    }
    
    @objc private func copyAddress() {
        guard let address = addressLabel?.text, !address.isEmpty else { return }
        
        // Копируем адрес с координатами (как на Android)
        var fullAddress = address
        if let vc = vc,
           let lat = vc.current_order?["lat"],
           let lng = vc.current_order?["lng"],
           !(lat is NSNull), !(lng is NSNull) {
            fullAddress += ", (\(lat), \(lng))"
        }
        
        UIPasteboard.general.string = fullAddress
        
        // Показываем кратковременный фидбэк как toast (не меняем иконку)
        self.vc?.showToast(text: "Адрес скопирован")
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPageViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        let city: String
        if let cityDict = self.vc!.current_order?["city"] as? [String: Any] {
            city = cityDict["name"] as? String ?? ""
        } else {
            city = self.vc!.current_order?["city"] as? String ?? ""
        }
        let region = self.vc!.current_order?["region"] as? String ?? ""
        let street = self.vc!.current_order?["street"] as? String ?? ""
        let house  = self.vc!.current_order?["house"]  as? String ?? ""
        var addressString = [city, region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
        if addressString.isEmpty {
            addressString = self.vc!.current_order?["address"] as? String ?? ""
        }
        self.addressLabel?.text = addressString
        self.contentView.setNeedsLayout()
        self.contentView.layoutIfNeeded()
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPageViewController?
}


class BasketPageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BasketPageVC"
    
    var IS_SHOWN = false
    
    var basket_order_list: Array<[String: Any]>?
    var current_order: [String: Any]?
    
    var basketEmptyVC: BasketEmptyViewController?
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var backView: UIView!
    
    var is_float = false
    @IBOutlet weak var headerLabelLeftConstraint: NSLayoutConstraint!
    @IBOutlet weak var backButtonView: UIView!
    
    @IBOutlet weak var minCostTextView: UIView!
    @IBOutlet weak var tableViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var addCostTextLabel: UILabel!
    @IBOutlet weak var minCostTextLabel: UILabel!
    
    var place_blocked = true
    
    var bonus_enabled = false
    var referral_available = false
    var bonus_current = 0.0
    var bonuses = 0.0
    var cashback = 0.0
    var need_cultery: Bool = false
    var cultery_count = 1
    
    var refresh_after_text = false
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appColorWhite
        table_view.backgroundColor = .appColorWhite
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 110, right: 0)
        table_view.contentOffset = CGPoint(x: 0, y: 0)
        if #available(iOS 15.0, *) {
            table_view.sectionHeaderTopPadding = 0
        }
         
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()
        
        // BROADCAST
        self.registerBroadcast()
        
        self.table_view.register(RecommendationsCell.self, forCellReuseIdentifier: "recommendations_cell")
        self.table_view.register(BasketPageSwitchCulteryCell.self, forCellReuseIdentifier: "switch_cutlery_cell")
        self.table_view.register(BasketPageCulteryCell.self, forCellReuseIdentifier: "cutlery_cell")
        self.table_view.register(BasketPagePickupAddressCell.self, forCellReuseIdentifier: "pickup_address_cell")
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            if self.is_float {
                self.headerLabelLeftConstraint.constant = 56
                self.backButtonView.isHidden = false
            } else {
                self.headerLabelLeftConstraint.constant = 20
                self.backButtonView.isHidden = true
            }
            self.placeOrderButton.isHidden = false
            
            // Устанавливаем начальное состояние minCostTextView и констрейнта
            self.minCostTextView.isHidden = true
            self.tableViewTopConstraint.constant = 0
            UIView.animate(withDuration: 0) {
                self.view.layoutIfNeeded()
            }
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            if self.is_float {
                self.performSegueToReturnBack()
            } else {
                let nc = NotificationCenter.default
                nc.post(name: NSNotification.Name(BROADCAST_CLOSE_BASKET_PAGE), object: nil, userInfo: nil)
                GloVar.shared.go_to_main_from_basket = false
            }
            return
        }
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        if self.is_float == false {
            self.view.frame = GloVar.shared.main_frame!
        }
        // Обновление списка
        self.refreshPage()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        //APP_IMAGE_CACHE.removeAllObjects()
        // GloVar.shared.FOREGROUND_VC = nil
        
        //self.current_order = [String: Any]()
        self.LIST = Array<[String: Any]>()
        
        //bonus_enabled = false
        //referral_available = false
        //bonus_current = 0.0
        //bonuses = 0.0
        //cashback = 0.0
        
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
        
        if self.basketEmptyVC != nil {
            self.basketEmptyVC?.removeFromParent()
        }
        self.basketEmptyVC = nil
        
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
    
    func showToast(text: String) {
        let alert = UIAlertController(title: nil, message: text, preferredStyle: .alert)
        self.present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            alert.dismiss(animated: true)
        }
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
    
    @IBOutlet weak var clearBasketButton: MKButton!
    @IBAction func clearBasketButton_Click(_ sender: Any) {
        GloVar.shared.delay(clearBasketButton.rippleDuration) {
            DispatchQueue.main.async() {
                let alert_text = setLocale(name: "ALERT_BASKET_CLEAR")
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let yesAction = UIAlertAction(
                    title: setLocale(name: "YES"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        let order = Order()
                        order.clearBasket()
                        self.refreshPage()
                    }
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(yesAction)
                alert.addAction(cancelAction)
                self.present(alert, animated: true, completion: nil)
            }
        }
    }
    
    @IBOutlet weak var placeOrderButton: MKButton!
    @IBAction func placeOrderButton_Click(_ sender: Any) {
        GloVar.shared.delay(placeOrderButton.rippleDuration) {
            if self.place_blocked {
                return
            }
            let profile = Profile()
            let cabinet_token = profile.getCabinetToken()
            if cabinet_token == "" {
                DispatchQueue.main.async(execute: {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "GuestVC") as! GuestViewController
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                return
            }
            
            if (
                self.current_order!["promo_selected"] as! Bool &&
                self.current_order!["promo_code"] as! String == ""
            ) {
                self.showErrorAlert(error: setLocale(name: "ENTER_PROMO_CODE"))
                return
            }
            
            if (
                self.current_order!["bonus_selected"] as! Bool &&
                self.current_order!["bonus"] as! Double == 0.0
            ) {
                self.showErrorAlert(error: setLocale(name: "ENTER_BONUS"))
                return
            }
            
            if self.current_order!["bonus"] as! Double > self.bonus_current {
                self.showErrorAlert(error: setLocale(name: "CAN_USE_BONUSES_DESC"))
                return
            }
            
//            // AppMetrica - Отправка оформление заказа
//            let point_param = [String: Any]()
//            let offer_param = [String: Any]()
//            let order_param = self.current_order!
//            GloVar.shared.sendAppMetrica(
//                activity: self,
//                event_name: "Placing basket order",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
//            // Facebook - Отправка оформление заказа
//            GloVar.shared.sendFacebook(
//                activity: self,
//                event_name: "Placing basket order",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
            
            self.current_order!["bonus_enabled"] = self.bonus_enabled
            self.current_order!["referral_available"] = self.referral_available
            
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "BasketPlacingVC") as! BasketPlacingViewController
                vc.current_order = self.current_order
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
    
    func openPromoBottomSheet() {
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "GuestVC") as! GuestViewController
                self.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
            return
        }
        
        DispatchQueue.main.async(execute: {
            GloVar.shared.current_bottom_sheet_height = 320
            
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetPromoVC") as! BottomSheetPromoViewController
            smallVC.parentVC = self
            smallVC.current_order = self.current_order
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
        self.headerLabel.text = setLocale(name: "BASKET")
        
        self.placeOrderButton.setTitle(setLocale(name: "PLACE_ORDER"), for: .normal)
    }
    
    func refreshPage() {
        let order = Order()
        self.basket_order_list = order.getBasketOrderList()
        if self.basket_order_list!.count == 0 {
            DispatchQueue.main.async(execute: {
                /*
                 if self.is_float == false && GloVar.shared.mainVC!.basketPageVC == nil {
                 return
                 }
                 */
                if self.basketEmptyVC == nil {
                    self.basketEmptyVC = self.storyboard?.instantiateViewController(withIdentifier: "BasketEmptyVC") as? BasketEmptyViewController
                    self.basketEmptyVC!.view.alpha = 0
                    self.basketEmptyVC!.view.frame = self.backView.frame
                    
                    // Показываем окно
                    UIView.transition(
                        with: self.view,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            self.view.addSubview(self.basketEmptyVC!.view)
                            self.basketEmptyVC!.view.alpha = 1
                        },
                        completion: { _ in
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        } else {
            DispatchQueue.main.async(execute: {
                if self.basketEmptyVC != nil {
                    UIView.transition(
                        with: self.view,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            self.basketEmptyVC?.view.removeFromSuperview()
                        },
                        completion: { _ in
                            self.basketEmptyVC = nil
                        }
                    )
                }
            })
            
            self.placeOrderButton.isHidden = false
            
            if IS_SINGLE_ORDER {
                if (
                    self.bonuses == 0.0 &&
                    (
                        self.current_order == nil ||
                        !self.current_order!.keys.contains("promo_selected") ||
                        (
                            self.current_order!.keys.contains("promo_selected") &&
                            
                            self.current_order!["promo_selected"] as! Bool == false
                        )
                    )
                ) {
                    self.current_order = self.basket_order_list![0]
                    self.current_order!["operator_call"] = true
                    self.current_order!["delivery_date"] = ""
                    self.current_order!["delivery_time"] = ""
                    self.current_order!["payment_id"] = ""
                    self.current_order!["payment_name"] = ""
                    self.current_order!["discount"] = 0.0
                    self.current_order!["promotion_id"] = ""
                    self.current_order!["promo_selected"] = false
                    self.current_order!["promo_code"] = ""
                    self.current_order!["bonus_selected"] = self.bonuses != 0.0
                    self.current_order!["bonus"] = self.bonuses
                }
            } else {
                // TODO Когда можно делать заказы с разных заведений
                return
            }
            
            self.prepareBasketOrder()
        }
    }
    
    func prepareBasketOrder() {
        DispatchQueue.main.async(execute: {
            self.minCostTextView.isHidden = true
            self.tableViewTopConstraint.constant = 0
        })
        
        ProgressHUD.show()
        
        // Получение профиля
        if GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: "") == "" {
            bonus_enabled = false
            referral_available = false
            cashback = 0.0
            self.sendPrepare()
        } else {
            let profile = Profile()
            profile.getProfilePersonalDataFromServer(
                activity: self,
                params: "",
                success: { personal_data in
                    self.bonus_enabled = personal_data["bonus_enabled"] as! Bool
                    self.referral_available = personal_data["referral_available"] as! Bool
                    self.cashback = 0.0
                    
                    if self.bonus_enabled {
                        profile.getProfileBonusFromServer(
                            activity: self,
                            params: "",
                            success: { bonus_data in
                                let balance = bonus_data["balance"] as! [String: Any]
                                self.bonus_current = balance["current"] as! Double
                                
                                self.sendPrepare()
                            },
                            error: { error in
                                self.showErrorAlert(error: error)
                            })
                    } else {
                        self.sendPrepare()
                    }
                },
                error: { error in
                    self.showErrorAlert(error: error)
                })
        }
    }
    
    func sendPrepare() {
        var prepareOrder = [String: Any]()
        
        let geo = Geo()
        let current_delivery_address = geo.getDefaultDeliveryAddress()
        prepareOrder["lat"] = current_delivery_address["lat"]
        prepareOrder["lng"] = current_delivery_address["lng"]
        
        prepareOrder["point_id"] = self.current_order!["id"] as! Int
        let items = self.current_order!["items"] as! Array<[String: Any]>
        var prepareItems = Array<[String: Any]>()
        switch self.current_order!["offers_type"] as! String {
        case "products":
            if items.count > 0 {
                for i in 0...items.count - 1 {
                    var item = [String: Any]()
                    let count = items[i]["count"]as! Double
                    let price = items[i]["price"]as! Double
                    
                    item["offer_id"] = items[i]["id"]
                    item["variant_id"] = NSNull()
                    item["count"] = items[i]["count"]
                    //item["summ"] = count * price  //Мурат добавление сумм
                    item["property_ids"] = items[i]["property_ids"]
                    //                    item["property_names"] = items[i]["property_names"]
                    prepareItems.append(item)
                }
            }
            prepareOrder["items"] = prepareItems
            break
        case "services":
            if items.count > 0 {
                for i in 0...items.count - 1 {
                    var item = [String: Any]()
                    item["offer_id"] = items[i]["id"]
                    item["variant_id"] = NSNull()
                    item["count"] = items[i]["count"]
                    item["property_ids"] = items[i]["property_ids"]
                    //                    item["property_names"] = items[i]["property_names"]
                    prepareItems.append(item)
                }
            }
            prepareOrder["items"] = prepareItems
            break
        case "events":
            if items.count > 0 {
                for i in 0...items.count - 1 {
                    var item = [String: Any]()
                    let variant = items[i]["variant"] as! [String: Any]
                    item["offer_id"] = items[i]["id"]
                    item["variant_id"] = variant["id"]
                    item["count"] = variant["count"]
                    prepareItems.append(item)
                }
            }
            prepareOrder["items"] = prepareItems
            break
        default:
            break
        }
        
        if !self.current_order!.keys.contains("promo_code") {
            self.current_order!["promo_code"] = ""
        }
        prepareOrder["promo_code"] = self.current_order!["promo_code"]
        
        let order = Order()
        order.sendPrepareOrderToServer(
            activity: self,
            params: prepareOrder,
            success: { prepare_order_data in
                let prepare_items = prepare_order_data["items"] as! Array<[String: Any]>
                var current_order_items = self.current_order!["items"] as! Array<[String: Any]>
                var new_items = Array<[String: Any]>()
                
                switch self.current_order!["offers_type"] as! String {
                case "products":
                    if current_order_items.count > 0 {
                        for i in 0...current_order_items.count - 1 {
                            if prepare_items.count > 0 {
                                for j in 0...prepare_items.count - 1 {
                                    if current_order_items[i]["id"] as! Int == prepare_items[j]["offer_id"] as! Int {
                                        // Комбо товары
                                        if let _ = prepare_items[j]["property_names"] as? [String] {
                                            var index = -1
                                            if new_items.count > 0 {
                                                for k in 0...new_items.count - 1 {
                                                    if new_items[k]["id"] as! Int == prepare_items[j]["offer_id"] as! Int,
                                                       (new_items[k]["property_names"] as! [String]).sorted() == (prepare_items[j]["property_names"] as! [String]).sorted() {
                                                        index = k
                                                        break
                                                    }
                                                }
                                            }
                                            if index == -1 {
                                                //current_order_items[i]["price"] = prepare_items[j]["price"]
                                                let price = prepare_items[j]["price"] as! Double
                                                let count = prepare_items[j]["count"] as! Double
                                                let summ_price = price // * count    //  Мурат добавил в сумм прайс количество * count
                                                current_order_items[i]["price"] = price
                                                current_order_items[i]["count"] = prepare_items[j]["count"]
                                                current_order_items[i]["property_names"] = prepare_items[j]["property_names"]
                                                new_items.append(current_order_items[i])
                                            } else {
                                                new_items[index]["price"] = prepare_items[j]["price"]
                                                new_items[index]["count"] = prepare_items[j]["count"]
                                                new_items[index]["property_names"] = prepare_items[j]["property_names"]
                                            }
                                            
                                        } else {
                                            // Обычные товары
                                            var index = -1
                                            if new_items.count > 0 {
                                                for k in 0...new_items.count - 1 {
                                                    if new_items[k]["id"] as! Int == prepare_items[j]["offer_id"] as! Int {
                                                        index = k
                                                        break
                                                    }
                                                }
                                            }
                                            if index == -1 {
                                                current_order_items[i]["price"] = prepare_items[j]["price"]
                                                current_order_items[i]["property_names"] = prepare_items[j]["property_names"]
                                                new_items.append(current_order_items[i])
                                            } else {
                                                new_items[index]["price"] = prepare_items[j]["price"]
                                                new_items[index]["property_names"] = prepare_items[j]["property_names"]
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    break
                case "services":
                    if current_order_items.count > 0 {
                        for i in 0...current_order_items.count - 1 {
                            if prepare_items.count > 0 {
                                for j in 0...prepare_items.count - 1 {
                                    if current_order_items[i]["id"] as! Int == prepare_items[j]["offer_id"] as! Int {
                                        if prepare_items[j]["active"] as! Bool {
                                            var index = -1
                                            if new_items.count > 0 {
                                                for k in 0...new_items.count - 1 {
                                                    if new_items[k]["id"] as! Int == prepare_items[j]["offer_id"] as! Int {
                                                        index = k
                                                        break
                                                    }
                                                }
                                            }
                                            if index == -1 {
                                                current_order_items[i]["price"] = prepare_items[j]["price"]
                                                current_order_items[i]["property_names"] = prepare_items[j]["property_names"]
                                                new_items.append(current_order_items[i])
                                            } else {
                                                new_items[index]["price"] = prepare_items[j]["price"]
                                                new_items[index]["property_names"] = prepare_items[j]["property_names"]
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    break
                case "events":
                    if current_order_items.count > 0 {
                        for i in 0...current_order_items.count - 1 {
                            if prepare_items.count > 0 {
                                for j in 0...prepare_items.count - 1 {
                                    let current_order_variant = current_order_items[i]["variant"] as! [String: Any]
                                    if (
                                        current_order_items[i]["id"] as! Int == prepare_items[j]["offer_id"] as! Int &&
                                        current_order_variant["id"] as! Int == prepare_items[j]["variant_id"] as! Int
                                    ) {
                                        if prepare_items[j]["active"] as! Bool {
                                            var index = -1
                                            if new_items.count > 0 {
                                                for k in 0...new_items.count - 1 {
                                                    let new_items_variant = new_items[k]["variant"] as! [String: Any]
                                                    if (
                                                        new_items[k]["id"] as! Int == prepare_items[j]["offer_id"] as! Int &&
                                                        new_items_variant["id"] as! Int == prepare_items[j]["variant_id"] as! Int
                                                    ) {
                                                        index = k
                                                        break
                                                    }
                                                }
                                            }
                                            if index == -1 {
                                                current_order_items[i]["price"] = prepare_items[j]["price"]
                                                new_items.append(current_order_items[i])
                                            } else {
                                                new_items[index]["price"] = prepare_items[j]["price"]
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    break
                default:
                    break
                }
                
                self.current_order!["items"] = new_items
                self.current_order!["sunat_data"] = prepare_order_data["sunat_data"]
                self.current_order!["promotions"] = prepare_order_data["promotions"]
                
                self.current_order!["min_cost"] = prepare_order_data["min_cost"]
                self.current_order!["delivery_cost"] = prepare_order_data["delivery_cost"]
                
                self.current_order!["cashback"] = prepare_order_data["cashback"]
                self.current_order!["bonus"] = self.bonuses
                self.current_order!["recommendations"] =  prepare_order_data["recommendations"]
                
                self.cashback = prepare_order_data["cashback"] as! Double
                
                var new_basket_list = Array<[String: Any]>()
                if self.basket_order_list!.count > 0 {
                    for i in 0...self.basket_order_list!.count - 1 {
                        if self.basket_order_list![i]["id"] as! Int == self.current_order!["id"] as! Int {
                            new_basket_list.append(self.current_order!)
                        } else {
                            new_basket_list.append(self.basket_order_list![i])
                        }
                    }
                }
                
                order.saveBasketOrderList(basket_list: new_basket_list)
                self.basket_order_list = order.getBasketOrderList()
                
                self.refreshBasket()
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshBasket() {
        DispatchQueue.main.async(execute: {
            self.minCostTextView.isHidden = true
            self.tableViewTopConstraint.constant = 0
        })
        
        if self.basket_order_list!.count == 0 {
            DispatchQueue.main.async(execute: {
                /*
                 if self.is_float == false && GloVar.shared.mainVC!.basketPageVC == nil {
                 return
                 }
                 */
                if self.basketEmptyVC == nil {
                    self.basketEmptyVC = self.storyboard?.instantiateViewController(withIdentifier: "BasketEmptyVC") as? BasketEmptyViewController
                    self.basketEmptyVC!.view.alpha = 0
                    self.basketEmptyVC!.view.frame = self.backView.frame
                    
                    // Показываем окно
                    UIView.transition(
                        with: self.view,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            self.view.addSubview(self.basketEmptyVC!.view)
                            self.basketEmptyVC!.view.alpha = 1
                        },
                        completion: { _ in
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
            return
        }
        
        self.LIST = Array<[String: Any]>()
        
        if IS_SINGLE_ORDER {
            if self.bonuses == 0.0 {
                self.current_order = self.basket_order_list![0]
            }
            
            // Название заведения
            let point_name_cell = [
                "cell": "point_name_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(point_name_cell)
            
            let method = (self.current_order?["method"] as? String) ?? "delivery"
            let section = self.current_order?["section"] as? [String: Any]
            let sectionKey = section?["key"] as? String ?? ""
            let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            
            if method == "pickup" && isRestaurantOrShop {
                // Адрес самовывоза с кнопкой копирования
                let pickup_addr_cell = [
                    "cell": "pickup_address_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(pickup_addr_cell)
            }
            
            // Список заказа
            self.refreshOrderItemList()
            
            // Подарки
            self.refreshOrderGiftList()
            
            // Промокод
            let promo_code_cell = [
                "cell": "promo_code_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(promo_code_cell)
            
            // Списываемые бонусы
            if self.bonus_enabled {
                let bonus_cell = [
                    "cell": "bonus_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(bonus_cell)
            }
            
            // Скидка
            let discount_cell = [
                "cell": "two_text_cell",
                "height": CGFloat(0),
                "label": setLocale(name: "DISCOUNT")
            ] as! [String: Any]
            self.LIST.append(discount_cell)
            
            // Доставка
            
            let delivery_cost = self.current_order!["delivery_cost"] as? Double ?? 0.0
            let showDelivery = (isRestaurantOrShop || delivery_cost > 0.0)
            
            if method != "pickup" && self.current_order!["has_delivery"] as! Bool && showDelivery {
                let delivery_cell = [
                    "cell": "two_text_cell",
                    "height": CGFloat(0),
                    "label": setLocale(name: "DELIVERY")
                ] as! [String: Any]
                self.LIST.append(delivery_cell)
            }
            
            // Общая стоимость заказа
            let itogo_cell = [
                "cell": "itogo_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(itogo_cell)
            
            // Кэшбэк
            if self.cashback > 0 {
                let caskback_cell = [
                    "cell": "cashback_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(caskback_cell)
            }
            
            // Recommendation
            if let recommendations = self.current_order!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                let recommendations_cell = [
                    "cell": "recommendations_cell",
                    "recommendations": recommendations,
                    "height": CGFloat(301)
                ] as! [String: Any]
                self.LIST.append(recommendations_cell)
            }
            
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
                ProgressHUD.dismiss()
            })
        } else {
            // TODO Когда можно делать заказы с разных заведений одновременно
        }
    }
    
    func refreshOrderItemList() {
        switch self.current_order!["offers_type"] as! String {
        case "products":
            // Добавляем дополнительные товары
            self.refreshRequiredOrderItemList()
            self.showProductOrder()
            break
        case "services":
            self.showServiceOrder()
            break
        case "events":
            self.showEventsOrder()
            break
        default:
            break
        }
    }
    
    func refreshOrderGiftList() {
        switch self.current_order!["offers_type"] as! String {
        case "products":
            self.showProductGift()
            break
        case "services":
            self.showServiceGift()
            break
        case "events":
            self.showEventsGift()
            break
        default:
            break
        }
    }
    
    func refreshRequiredOrderItemList() {
        var items = self.current_order!["items"] as! Array<[String: Any]>
        let required_offers = self.current_order!["required_offers"] as! Array<[String: Any]>
        var is_changed = false
        if required_offers.count > 0 {
            for i in 0...required_offers.count - 1 {
                var index = -1
                if items.count > 0 {
                    for j in 0...items.count - 1 {
                        if required_offers[i]["id"] as! Int == items[j]["id"] as! Int {
                            index = j
                            break
                        }
                        
                    }
                }
                
                if index == -1 {
                    is_changed = true
                    var required_offer = required_offers[index]
                    required_offer["count"] = 1
                    items.append(required_offer)
                    self.current_order!["items"] = items
                }
            }
        }
        
        if is_changed {
            var new_basket_list = Array<[String: Any]>()
            if self.basket_order_list!.count > 0 {
                for i in 0...self.basket_order_list!.count - 1 {
                    if self.basket_order_list![i]["id"] as! Int == self.current_order!["id"] as! Int {
                        new_basket_list.append(self.current_order!)
                    } else {
                        new_basket_list.append(self.basket_order_list![i])
                    }
                }
            }
            
            let order = Order()
            order.saveBasketOrderList(basket_list: new_basket_list)
            self.basket_order_list = order.getBasketOrderList()
        }
    }
    
    func showProductOrder() {
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                var item = items[i]
                item["cell"] = "offer_product_cell"
                item["height"] = CGFloat(0)
                self.LIST.append(item)
            }
        }
    }
    
    func showProductGift() {
        let promotions = self.current_order!["promotions"] as! Array<[String: Any]>
        if promotions.count > 0 {
            for i in 0...promotions.count - 1 {
                if i == 0 {
                    if self.current_order!["promo_selected"] as! Bool == false {
                        if self.current_order!["promotion_id"] as! String == "" {
                            self.current_order!["promotion_id"] = String(promotions[i]["id"] as! Int)
                            self.current_order!["promo_code"] = ""
                            self.current_order!["discount"] = 0.0
                        }
                    }
                }
                var promotion = promotions[i]
                promotion["cell"] = "offer_product_gift_cell"
                promotion["height"] = CGFloat(0)
                self.LIST.append(promotion)
            }
        }
    }
    
    func showServiceOrder() {
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                var item = items[i]
                item["cell"] = "offer_service_cell"
                item["height"] = CGFloat(0)
                self.LIST.append(item)
            }
        }
    }
    
    func showServiceGift() {
        let promotions = self.current_order!["promotions"] as! Array<[String: Any]>
        if promotions.count > 0 {
            for i in 0...promotions.count - 1 {
                if i == 0 {
                    if self.current_order!["promo_selected"] as! Bool == false {
                        if self.current_order!["promotion_id"] as! String == "" {
                            self.current_order!["promotion_id"] = String(promotions[i]["id"] as! Int)
                            self.current_order!["promo_code"] = ""
                            self.current_order!["discount"] = 0.0
                        }
                    }
                }
                var promotion = promotions[i]
                promotion["cell"] = "offer_product_gift_cell"
                promotion["height"] = CGFloat(0)
                self.LIST.append(promotion)
            }
        }
    }
    
    func showEventsOrder() {
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                if i == 0 {
                    var item = items[i]
                    item["cell"] = "offer_event_cell"
                    item["height"] = CGFloat(0)
                    self.LIST.append(item)
                }
                var item = items[i]
                item["cell"] = "offer_event_variant_cell"
                item["height"] = CGFloat(0)
                self.LIST.append(item)
            }
        }
    }
    
    func showEventsGift() {
        let promotions = self.current_order!["promotions"] as! Array<[String: Any]>
        if promotions.count > 0 {
            for i in 0...promotions.count - 1 {
                if self.current_order!["promo_selected"] as! Bool == false {
                    if self.current_order!["promotion_id"] as! String == "" {
                        self.current_order!["promotion_id"] = String(promotions[i]["id"] as! Int)
                        self.current_order!["promo_code"] = ""
                        self.current_order!["discount"] = 0.0
                    }
                }
                var promotion = promotions[i]
                promotion["cell"] = "offer_event_gift_cell"
                promotion["height"] = CGFloat(0)
                self.LIST.append(promotion)
                
                let gift = promotion["gift"] as! [String: Any]
                let variants = gift["variants"] as! Array<[String: Any]>
                
                if variants.count > 0 {
                    for j in 0...variants.count - 1 {
                        var variant = variants[j]
                        variant["cell"] = "offer_event_variant_gift_cell"
                        variant["height"] = CGFloat(0)
                        
                        if i == variants.count - 1 {
                            variant["last_variant"] = true
                        } else {
                            variant["last_variant"] = false
                        }
                        self.LIST.append(variant)
                        
                    }
                }
            }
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
        case "cashback_cell":
            (cell as! BasketPageCashBackCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "bonus_cell":
            (cell as! BasketPageBonusCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_name_cell":
            (cell as! BasketPagePointNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "promo_code_cell":
            (cell as! BasketPagePromoCodeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "two_text_cell":
            (cell as! BasketPageTwoTextCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "pickup_address_cell":
            (cell as! BasketPagePickupAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "itogo_cell":
            (cell as! BasketPageItogoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
            
        case "offer_product_cell":
            (cell as! BasketPageOfferProductCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "offer_product_gift_cell":
            (cell as! BasketPageOfferProductGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
            
        case "offer_service_cell":
            (cell as! BasketPageOfferServiceCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "offer_service_gift_cell":
            (cell as! BasketPageOfferServiceGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
            
        case "offer_event_cell":
            (cell as! BasketPageOfferEventCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "offer_event_variant_cell":
            (cell as! BasketPageOfferEventVariantCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "offer_event_gift_cell":
            (cell as! BasketPageOfferEventGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "offer_event_variant_gift_cell":
            (cell as! BasketPageOfferEventVariantGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "recommendations_cell":
            (cell as! RecommendationsCell).configure(row["recommendations"] as! [[String : Any]])
            (cell as! RecommendationsCell).addNewProduct = { [weak self] product in
                guard let self = self else { return }
                let order = Order()
                order.addItemToBasket(
                    activity: self,
                    point: self.current_order!,
                    offer: product.toDictionary(),
                    delivery_pickup_method: (self.current_order?["method"] as? String) ?? "delivery") { [weak self] _ in
                        self?.refreshBasket()
                        self?.refreshPage()
                    }
            }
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

extension BasketPageViewController: BonsaiControllerDelegate {
    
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

extension String {
    func removingWhitespaces() -> String {
        return components(separatedBy: .whitespaces).joined()
    }
}
