//
//  RealtySellOutItemAnketaViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 22.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class RealtySellOutItemAnketaGroupCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaRadioCell_CollectionItemCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var collectionItemButton: MKButton!
    @IBAction func collectionItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(collectionItemButton.rippleDuration) {
            if self.disabled! {
                return
            }
            
            if self.vc!.anketa!.count > 0 {
                for i in 0...self.vc!.anketa!.count - 1 {
                    if self.vc!.anketa![i]["type"] as? String == "group" {
                        var group_items = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
                        if group_items.count > 0 {
                            for j in 0...group_items.count - 1 {
                                if group_items[j]["key"] as? String == self.key_text {
                                    group_items[j]["value"] = self.field!["id"]
                                    self.vc!.anketa![i]["items"] = group_items
                                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
                                    
                                    DispatchQueue.main.async(execute: {
                                        self.vc!.refreshAnketa()
                                    })
                                    break
                                }
                            }
                        }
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
        vc: RealtySellOutItemAnketaViewController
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
            } else {
                self.backView.borderColor = COLOR_APP_PURPLE
                self.backView.backgroundColor = COLOR_APP_WHITE
                self.nameLabel.textColor = COLOR_APP_TEXT_DARK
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
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaRadioCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var headerLabel: UILabel!

    @IBOutlet weak var collectionView: DynamicHeightCollectionView!
    @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
 
        self.field = field
        self.items = self.field!["items"] as? Array<[String: Any]>
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
        })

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
                var cellWidth = self.backViewMarginLeft + self.nameLabelMarginLeft + self.backViewBorderWidth + text.size(withAttributes: [.font: UIFont(name: "Rubik-Regular", size: 14.0)!]).width + self.backViewBorderWidth + self.nameLabelMarginRight + self.backViewMarginRight
                
                if Int(cellWidth) > maxRowWidth / 2 {
                    cellWidth = Double(maxRowWidth / 2)
                }
                
                allCellWidth = allCellWidth + Int(cellWidth)
            }
            let div = allCellWidth % maxRowWidth > 0 ? 1 : 0
            let mod = Int(allCellWidth / maxRowWidth)
            
            let h = Double(mod + div)
            self.collectionViewHeightConstraint.constant = CGFloat(h * cellHeight) + 20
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
    weak var vc: RealtySellOutItemAnketaViewController?
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items!.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let text = self.items![indexPath.row]["name"] as! String
        // po UIFont.fontNames(forFamilyName: "Rubik")
        var cellWidth = self.backViewMarginLeft + self.nameLabelMarginLeft + self.backViewBorderWidth + text.size(withAttributes: [.font: UIFont(name: "Rubik-Regular", size: 14.0)!]).width + self.backViewBorderWidth + self.nameLabelMarginRight + self.backViewMarginRight
        
        let maxRowWidth = Int(UIScreen.main.bounds.width) - Int(self.collectionViewMarginRight)
        if Int(cellWidth) > maxRowWidth / 2 {
            cellWidth = Double(maxRowWidth / 2)
        }
        
        return CGSize(width: cellWidth, height: backViewMarginTop + backViewHeight + backViewMarginBottom)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! RealtySellOutItemAnketaRadioCell_CollectionItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                field: self.items![indexPath.row],
                key: self.field!["key"] as! String,
                name: self.field!["name"] as! String,
                disabled: self.items![indexPath.row]["disabled"] as! Bool,
                value: self.field!["value"] as Any,
                index: indexPath.row,
                vc: self.vc!
            )
        })

        return cell
    }
}

class RealtySellOutItemAnketaCounterCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var plusButton: MKButton!
    @IBAction func plusButton_Click(_ sender: Any) {
        GloVar.shared.delay(plusButton.rippleDuration) {
            if self.vc!.anketa!.count > 0 {
                for i in 0...self.vc!.anketa!.count - 1 {
                    if self.vc!.anketa![i]["type"] as! String == "group" {
                        var group_items = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
                        if group_items.count > 0 {
                            for j in 0...group_items.count - 1 {
                                if group_items[j]["key"] as! String == self.field!["key"] as! String {
                                    
                                    var value = 0
                                    if self.field!["value"] is NSNull {
                                        value = 1
                                    } else {
                                        if self.field!["value"] as! Int > 0 {
                                            value = self.field!["value"] as! Int + 1
                                        }
                                    }
                                    group_items[j]["value"] = value
                                    self.vc!.anketa![i]["items"] = group_items
                                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
                                    self.vc!.refreshAnketa()
                                    break
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    @IBOutlet weak var minusButton: MKButton!
    @IBAction func minusButton_Click(_ sender: Any) {
        GloVar.shared.delay(minusButton.rippleDuration) {
            if self.vc!.anketa!.count > 0 {
                for i in 0...self.vc!.anketa!.count - 1 {
                    if self.vc!.anketa![i]["type"] as! String == "group" {
                        var group_items = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
                        if group_items.count > 0 {
                            for j in 0...group_items.count - 1 {
                                if group_items[j]["key"] as! String == self.field!["key"] as! String {
                                    
                                    var value = 0
                                    if self.field!["value"] is NSNull {
                                        
                                    } else {
                                        if self.field!["value"] as! Int > 0 {
                                            value = self.field!["value"] as! Int - 1
                                        }
                                    }
                                    if value == 0 {
                                        value = 1
                                    }
                                    group_items[j]["value"] = value
                                    self.vc!.anketa![i]["items"] = group_items
                                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
                                    self.vc!.refreshAnketa()
                                    break
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
            
            // Значение
            self.valueLabel.text = self.field!["value"] is NSNull ? "0": String(self.field!["value"] as! Int)
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaNumberCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        
    }
    @IBAction func textField_Focus(_ sender: Any) {
        
    }
    @IBAction func textField_Unfocus(_ sender: Any) {
        let value = self.textField.text == "" ? 0 : Int(self.textField.text!)
        let i = self.field!["anketa_index"] as! Int
        let j = self.field!["group_index"] as! Int
        var group_item = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
        group_item[j]["value"] = value
        self.vc!.anketa![i]["items"] = group_item
        GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
        self.vc!.refreshAnketa()
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: self.field!["keyboard"] as! UIKeyboardType, capitalize: self.field!["capitalize"] as! Bool)
            
            
            self.headerLabel.text = self.field!["name"] as? String
            
//            self.textField.text = self.field!["value"] is NSNull ? "" : String(self.field!["value"] as! Int)
            if let value = self.field?["value"] {
                if value is NSNull {
                    self.textField.text = ""
                } else if let intValue = value as? Int {
                    self.textField.text = String(intValue)
                } else if let doubleValue = value as? Double {
                    self.textField.text = String(Int(doubleValue))
                } else if let stringValue = value as? String, let intValue = Int(stringValue) {
                    self.textField.text = String(intValue)
                } else {
                    self.textField.text = ""
                }
            } else {
                self.textField.text = ""
            }
            
            self.textField.attributedPlaceholder = NSAttributedString(string: self.field!["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            self.textField.rightView = paddingView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
            
            if let symbol = self.field!["symbol"] as? String {
                let rightLabel = UILabel()
                rightLabel.text = symbol
                rightLabel.font = UIFont(name: "Rubik", size: 20)
                rightLabel.textAlignment = .right
                rightLabel.textColor = UIColor.appColorTextDark
                rightLabel.translatesAutoresizingMaskIntoConstraints = false
                
                self.textField.addSubview(rightLabel)
                rightLabel.snp.makeConstraints { make in
                    make.centerY.equalToSuperview()
                    make.trailing.equalToSuperview().inset(18)
                }
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?

}

class RealtySellOutItemAnketaMapCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var openMapButton: MKButton!
    @IBAction func openMapButton_Click(_ sender: Any) {
        GloVar.shared.delay(openMapButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
//                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaSearchCityVC") as! RealtySellOutItemAnketaSearchCityViewController
//                vc.parentVC = self.vc!
//                self.vc!.present(
//                    vc,
//                    animated: true,
//                    completion: {
//                        ProgressHUD.dismiss()
//                    }
//                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
            
            // Значение
            if (
                self.field!["value"] is NSNull ||
                self.field!["value"] as! String == ""
            ) {
                self.valueLabel.text = setEstateLocale(name: "ENTER_VALUE")
            } else {
                self.valueLabel.text = self.field!["value"] as? String
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: RealtySellOutItemAnketaViewController?

}

class RealtySellOutItemAnketaFloorCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var openBottomSheetFloorButton: MKButton!
    @IBAction func openBottomSheetFloorButton_Click(_ sender: Any) {
        GloVar.shared.delay(openBottomSheetFloorButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.vc!.view.endEditing(true)
                
                GloVar.shared.current_bottom_sheet_height = 300
                
//                let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetRentOutItemAnketaFloorVC") as! EstateBottomSheetRentOutItemAnketaFloorViewController
//                smallVC.parentVC = self.vc!
//                smallVC.field = self.field!
//                smallVC.transitioningDelegate = self.vc!
//                smallVC.modalPresentationStyle = .custom
//                self.vc!.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
            if (
                self.field!["floor_count"] is NSNull ||
                self.field!["floor_count"] as! Int == 0
            ) {
                self.valueLabel.text = ""
            } else {
                let floor_count_int = self.field!["floor_count"] as! Int
                var floor_count = setEstateLocale(name: "FLOORS_NUMBER")
                floor_count = floor_count.replacingOccurrences(of: "{number}", with: String(floor_count_int))
                self.valueLabel.text = floor_count
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaFloorRangeCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var openBottomSheetFloorRangeButton: MKButton!
    @IBAction func openBottomSheetFloorRangeButton_Click(_ sender: Any) {
        GloVar.shared.delay(openBottomSheetFloorRangeButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.vc!.view.endEditing(true)
                
                GloVar.shared.current_bottom_sheet_height = 400
                
//                let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetRentOutItemAnketaFloorRangeVC") as! EstateBottomSheetRentOutItemAnketaFloorRangeViewController
//                smallVC.parentVC = self.vc!
//                smallVC.field = self.field!
//                smallVC.transitioningDelegate = self.vc!
//                smallVC.modalPresentationStyle = .custom
//                self.vc!.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
            var floor_value = ""
            if (
                self.field!["floor"] is NSNull ||
                self.field!["floor_count"] is NSNull
            ) {
                
            } else {
                let floor = String(self.field!["floor"] as! Int)
                floor_value = setEstateLocale(name: "FLOOR") + " " + floor
                
                let floor_count_int = self.field!["floor_count"] as! Int
                var floor_count = setEstateLocale(name: "FLOORS_NUMBER")
                floor_count = floor_count.replacingOccurrences(of: "{number}", with: String(floor_count_int))
                floor_value = floor_value + " - " + floor_count
            }
            self.valueLabel.text = floor_value
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaTextCell: UITableViewCell, UITextViewDelegate {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueTextView: UITextView!

    @IBOutlet weak var openInFullScreenButton: UIButton!
    @IBAction func openInFullScreenButtonPressed(_ sender: UIButton) {
        print(vc)
        DispatchQueue.main.async(execute: {
        
            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutAnketaTextValueVC") as! RealtySellOutAnketaTextValueViewController
            vc.valueTextViewText = self.valueTextView.text
            vc.didTextChanged = { [weak self] text in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.valueTextView.text = text
                    let value = self.valueTextView.text!
                    let i = self.field!["anketa_index"] as! Int
                    let j = self.field!["group_index"] as! Int
                    var group_item = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
                    group_item[j]["value"] = value
                    self.vc!.anketa![i]["items"] = group_item
                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
                    self.vc!.refreshAnketa()
                }

            }
            self.vc!.present(
                vc,
                animated: true,
                completion: {
                    ProgressHUD.dismiss()
                }
            )
        })
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
            
            // Значение
            self.valueTextView.delegate = self
            self.valueTextView.text = field["value"] is NSNull ? "" : field["value"] as! String
        })
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        let value = self.valueTextView.text!
        let i = self.field!["anketa_index"] as! Int
        let j = self.field!["group_index"] as! Int
        var group_item = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
        group_item[j]["value"] = value
        self.vc!.anketa![i]["items"] = group_item
        GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
        self.vc!.refreshAnketa()
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaListGroupCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaSwitchCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.iconImageView.cancelLoadingImage()
    }

    @IBOutlet weak var iconImageView: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueSwitch: UISwitch!

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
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
            
            // Переключатель
            self.valueSwitch.addTarget(self, action: #selector(self.switchStateDidChange(_:)), for: .valueChanged)
            var has_value = false
            let values = self.field!["value"] is NSNull ? Array<Int>() : self.field!["value"] as! Array<Int>
            if values.count > 0 {
                for i in 0...values.count - 1 {
                    if self.field!["id"] as! Int == values[i] {
                        has_value = true
                        break
                    }
                }
            }
            self.valueSwitch.isOn = has_value
        })
    }
    
    @objc func switchStateDidChange(_ sender: UISwitch!) {
        if self.vc!.can_refresh == false {
            return
        }
        self.vc!.can_refresh = false
        
        if self.vc!.anketa!.count > 0 {
            for i in 0...self.vc!.anketa!.count - 1 {
                if self.vc!.anketa![i]["type"] as! String == "list_group" {
                    var list_group_value = self.vc!.anketa![i]["value"] is NSNull ? Array<Int>() : self.vc!.anketa![i]["value"] as! Array<Int>
                    
                    if self.vc!.anketa![i]["key"] as! String == self.field!["key"] as! String {
                        
                        if sender.isOn {
                            var selected = false
                            if list_group_value.count > 0 {
                                for k in 0...list_group_value.count - 1 {
                                    if list_group_value[k] == self.field!["id"] as! Int {
                                        selected = true
                                        break
                                    }
                                }
                            }
                            if selected == false {
                                list_group_value.append(self.field!["id"] as! Int)
                            }
                        } else {
                            for k in 0...list_group_value.count - 1 {
                                if list_group_value[k] == self.field!["id"] as! Int {
                                    list_group_value.remove(at: k)
                                    break
                                }
                            }
                        }
                        self.vc!.anketa![i]["value"] = list_group_value
                        GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.vc!.anketa!)!)
                        self.vc!.refreshAnketa()
                        self.vc!.can_refresh = true
                        break
                    }
                }
            }
        }
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaTimeSelectCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var changeLabel: UILabel!
    
    @IBOutlet weak var openTimeButton: MKButton!
    @IBAction func openTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(openTimeButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
//                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaTimeSelectVC") as? RealtySellOutItemAnketaTimeSelectViewController
//                vc!.parentVC = self.vc!
//                vc!.current_time_json = self.field!
//                self.vc!.present(
//                    vc!,
//                    animated: true,
//                    completion: {
//                        ProgressHUD.dismiss()
//                    }
//                )
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            
            var time_select_value = ""
            if self.field!["value"] is NSNull {
                time_select_value = setEstateLocale(name: "ANY")
            } else {
                let value = self.field!["value"] as! String
                let label = self.field!["label"] as! String
                time_select_value = label + " " + value
            }
            
            self.valueLabel.text = time_select_value
            
            self.changeLabel.text = setEstateLocale(name: "TO_CHANGE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaTimeRangeCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var changeLabel: UILabel!
    
    @IBOutlet weak var openTimeButton: MKButton!
    @IBAction func openTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(openTimeButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                if self.vc!.anketa!.count > 0 {
                    for i in 0...self.vc!.anketa!.count - 1 {
                        if (
                            self.vc!.anketa![i]["type"] as! String == "time_range" &&
                            self.vc!.anketa![i]["key"] as! String == "guest_time"
                        ) {
//                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaTimeVC") as? RealtySellOutItemAnketaTimeViewController
//                            vc!.parentVC = self.vc!
//                            vc!.time_from = self.vc!.anketa![i]["guest_time_from"] is NSNull ? "" : self.vc!.anketa![i]["guest_time_from"] as! String
//                            vc!.time_to = self.vc!.anketa![i]["guest_time_to"] is NSNull ? "" : self.vc!.anketa![i]["guest_time_to"] as! String
//                            self.vc!.present(
//                                vc!,
//                                animated: true,
//                                completion: {
//                                    ProgressHUD.dismiss()
//                                }
//                            )
                            break
                        }
                    }
                }
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            
            var time_range_value = ""
            if (
                self.field!["guest_time_from"] is NSNull ||
                self.field!["guest_time_to"] is NSNull
            ) {
                time_range_value = setEstateLocale(name: "ANY")
            } else {
                let time_from_value = self.field!["guest_time_from"] as! String
                let time_range_from = setEstateLocale(name: "RENT_FROM") + " " + time_from_value
                let time_to_value = self.field!["guest_time_to"] as! String
                let time_range_to =  setEstateLocale(name: "RENT_TO") + " " + time_to_value
                time_range_value = time_range_from + " " + time_range_to
            }
            
            self.valueLabel.text = time_range_value
            
            self.changeLabel.text = setEstateLocale(name: "TO_CHANGE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}

class RealtySellOutItemAnketaAddImageCell_CollectionItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageView: DownloadableImageView!
    
    func refreshField(
        images: Array<[String: Any]>,
        index: Int,
        vc: RealtySellOutItemAnketaViewController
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
                    urlStr: self.images![self.index]["link"] as! String,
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
    var images: Array<[String: Any]>?
    weak var vc: RealtySellOutItemAnketaViewController?
}
class RealtySellOutItemAnketaImagesCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var headerLabel: UILabel!

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
 
        self.field = field
        self.index = index
        self.vc = vc
        self.items = self.field!["items"] as? Array<[String: Any]>

        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        
        self.collectionView.remembersLastFocusedIndexPath = true

        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
            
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
    var items: Array<[String: Any]>?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items!.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        return CGSize(width: 210, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! RealtySellOutItemAnketaAddImageCell_CollectionItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                images: self.items! ,
                index: indexPath.row,
                vc: self.vc!
            )
        })

        return cell
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {

    }
}

class RealtySellOutItemAnketaAddImageCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!

    @IBOutlet weak var loadPhotoButton: MKButton!
    @IBAction func loadPhotoButton_Click(_ sender: Any) {
        GloVar.shared.delay(loadPhotoButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaAddPhotoVC") as? EstateRentOutItemAnketaAddPhotoViewController
                vc!.secParentVC = self.vc!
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

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Кнопка "Отмена аренды"
            self.buttonLabel.text = setEstateLocale(name: "LOAD_PHOTO")
            
            self.loadPhotoButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.loadPhotoButton.layer.borderWidth = 0.5
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: RealtySellOutItemAnketaViewController?
}

//restriction_text_cell
class RealtySellOutItemAnketaRestictionCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["text"] as? String ?? ""
            self.subtitleLabel.text = self.field!["desc"] as? String ?? ""
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}
//rules_text_cell
class RealtySellOutItemAnketaRulesCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["text"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaViewController?
}


class RealtySellOutItemAnketaViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutItemAnketaVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    
    var anketa: Array<[String: Any]>?
    var json_request: [String: Any]?

    @IBOutlet weak var headerLabel: UILabel!
    
    var can_refresh = true
    
    @IBOutlet weak var viewBottom_Constraint: NSLayoutConstraint!
    var bottom_view_height = 90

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

        // Прослушиваем событие показа клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillShow(notification:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        // Прослушиваем событие скрывания клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillHide(notification:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // При показе клавиатуры
    @objc func keyboardWillShow(notification: NSNotification) {
        if let info = notification.userInfo {
            let rect: CGRect = info["UIKeyboardFrameEndUserInfoKey"] as! CGRect
            self.view.layoutIfNeeded()
            
            UIView.animate(withDuration: 0.25, animations: {
                self.view.layoutIfNeeded()
                self.viewBottom_Constraint.constant = rect.height - CGFloat(self.bottom_view_height)
            }, completion: {(finished: Bool) in
                
            })
        }
    }
    
    // При скрывании клавиатуры
    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.25, animations: {
            self.view.layoutIfNeeded()
            self.viewBottom_Constraint.constant = 0
        }, completion: {(finished: Bool) in
            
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
        
        self.refreshAnketa()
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
    
    @IBOutlet weak var saveButton: MKButton!
    @IBAction func saveButton_Click(_ sender: Any) {
        GloVar.shared.delay(saveButton.rippleDuration) {
            
            ProgressHUD.show()
            
            if self.item_id == nil {
                self.addNewRentOutItem()
            } else {
                if self.anketa!.count > 0 {
                    for i in 0...self.anketa!.count - 1 {
                        if self.anketa![i]["type"] as! String == "hidden" {
                            if self.anketa![i]["key"] as! String == "verified" {
                                if self.anketa![i]["value"] as! Bool {
                                    DispatchQueue.main.async(execute: {
                                        let alert = UIAlertController(
                                            title: setEstateLocale(name: "WARNING"),
                                            message: setEstateLocale(name: "ALERT_SAVE_VERIFIED"),
                                            preferredStyle: .alert
                                        )
                                        let saveAction = UIAlertAction(
                                            title: setEstateLocale(name: "SAVE"),
                                            style: .default,
                                            handler: { _ in
                                                alert.dismiss(animated: true)
                                                
                                                self.editRentOutItem()
                                            }
                                        )
                                        let cancelAction = UIAlertAction(
                                            title: setEstateLocale(name: "CANCEL"),
                                            style: .cancel,
                                            handler: { _ in
                                                alert.dismiss(animated: true)
                                            }
                                        )
                                        alert.addAction(saveAction)
                                        alert.addAction(cancelAction)
                                        self.present(alert, animated: true, completion: nil)
                                    })
                                } else {
                                    self.editRentOutItem()
                                }
                                break
                            }
                        }
                    }
                }
            }
        }
    }
    
    func addNewRentOutItem() {
        ProgressHUD.show()
        let estate = Realty()
        estate.setSellOutCreateOnServer(
            activity: self,
            params: self.json_request!,
            success: { create_data in
                self.item_id = create_data["id"] as? Int
                GloVar.shared.rent_out_item_after_complete = self.item_id
                
                DispatchQueue.main.async(execute: {
                    // Заявка успешно отправлена
                    /*
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaCompleteVC") as! RealtySellOutItemAnketaCompleteViewController
                    self.view.addSubview(vc.view)
                    vc.item_id = self.item_id
                    vc.parentVC = self
                    vc.is_new = false
                    vc.view.alpha = 0
                    
                    // Устанавливаем контейнер анимации
                    let animationContainerView = UIView(frame: self.view.bounds)
                    animationContainerView.frame = self.view.bounds
                    self.view.addSubview(animationContainerView)
                    UIView.transition(
                        with: animationContainerView,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            animationContainerView.addSubview(vc.view)
                            vc.view.alpha = 1
                        },
                        completion: { _ in
                            
                        }
                    )
                    */
                    
                    
                    /*
                    weak var pvc = self.presentingViewController
                    self.dismiss(
                        animated: true,
                        completion: {
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaCompleteVC") as? RealtySellOutItemAnketaCompleteViewController
                            vc!.item_id = self.item_id
                            vc!.parentVC = self
                            vc!.is_new = true
                            pvc?.present(
                                vc!,
                                animated: true,
                                completion: {
                                    
                                }
                            )
                        }
                    )
                    */
                    
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaCompleteVC") as? RealtySellOutItemAnketaCompleteViewController
//                    vc!.item_id = self.item_id
//                    vc!.parentVC = self
//                    vc!.is_new = true
//                    self.present(
//                        vc!,
//                        animated: true,
//                        completion: {
//                            
//                        }
//                    )
                })
                
                ProgressHUD.dismiss()
            },
            error: { error in
                ProgressHUD.dismiss()
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func editRentOutItem() {
        ProgressHUD.show()
        let estate = Realty()
        estate.setSellOutEditOnServer(
            activity: self,
            id: String(self.item_id!),
            params: self.json_request!,
            success: { edit_data in
                
                GloVar.shared.rent_out_item_after_complete = nil
                
                DispatchQueue.main.async(execute: {
                    // Заявка успешно отправлена
                    /*
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaCompleteVC") as! RealtySellOutItemAnketaCompleteViewController
                    self.view.addSubview(vc.view)
                    vc.item_id = self.item_id
                    vc.parentVC = self
                    vc.is_new = false
                    vc.view.alpha = 0
                    
                    // Устанавливаем контейнер анимации
                    let animationContainerView = UIView(frame: self.view.bounds)
                    animationContainerView.frame = self.view.bounds
                    self.view.addSubview(animationContainerView)
                    UIView.transition(
                        with: animationContainerView,
                        duration: DURATION_TRANSFER,
                        options: [.curveEaseIn],
                        animations: {
                            animationContainerView.addSubview(vc.view)
                            vc.view.alpha = 1
                        },
                        completion: { _ in
                            
                        }
                    )
                    */
                    
                    
                    /*
                    weak var pvc = self.presentingViewController
                    self.dismiss(
                        animated: true,
                        completion: {
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaCompleteVC") as? RealtySellOutItemAnketaCompleteViewController
                            vc!.item_id = self.item_id
                            vc!.parentVC = self
                            vc!.is_new = false
                            pvc?.present(
                                vc!,
                                animated: true,
                                completion: {
                                    
                                }
                            )
                        }
                    )
                    */
                    
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaCompleteVC") as? RealtySellOutItemAnketaCompleteViewController
//                    vc!.item_id = self.item_id
//                    vc!.parentVC = self
//                    vc!.is_new = true
//                    self.present(
//                        vc!,
//                        animated: true,
//                        completion: {
//                            
//                        }
//                    )
                })
                
                ProgressHUD.dismiss()
            },
            error: { error in
                ProgressHUD.dismiss()
                self.showErrorAlert(error: error)
            }
        )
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
            if self.item_id == nil {
                self.headerLabel.text = setEstateLocale(name: "TO_ADD_ADS")
                self.saveButton.setTitle(setEstateLocale(name: "TO_PUBLISH"), for: .normal)
            } else {
                self.headerLabel.text = setEstateLocale(name: "TO_EDIT_ADS")
                self.saveButton.setTitle(setEstateLocale(name: "SAVE"), for: .normal)
            }
        })
    }
    
    func refreshAnketa() {
        ProgressHUD.show()
        
        let estate = Realty()
        if self.item_id == nil {
            // ************************
            // Создать новое объявление
            // ************************
            
            // Проверяем сохраненную анкету
            do {
                self.anketa = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_REALTY_SELL_OUT_ANKETA, def: "[]"))
            } catch {
                self.anketa = Array<[String: Any]>()
            }
            
            self.buildPrepareRequest()
            
            estate.getSellOutCreatePrepareFromServer(
                activity: self,
                params: self.json_request!,
                success: { estate_data in
                    self.anketa = estate_data
                    GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.anketa)!)
                    
                    self.buildAnketa()
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
        } else {
            // ************************
            // Редактировать объявление
            // ************************
            if self.json_request == nil {
                estate.getSellOutEditPrepareFromServer(
                    activity: self,
                    id: String(self.item_id!),
                    params: "",
                    success: { estate_data in
                        
                        self.anketa = estate_data
                        
                        self.buildPrepareRequest()
                        
                        GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.anketa)!)
                        
                        self.buildAnketa()
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                )
            } else {
                // Проверяем сохраненную анкету
                do {
                    self.anketa = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_REALTY_SELL_OUT_ANKETA, def: "[]"))
                } catch {
                    self.anketa = Array<[String: Any]>()
                }
                
                self.buildPrepareRequest()
                
                estate.getSellOutEditPrepareFromServer(
                    activity: self,
                    id: String(self.item_id!),
                    params: self.json_request!,
                    success: { estate_data in
                        self.anketa = estate_data
                        GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: array_to_json_str(from: self.anketa)!)
                        
                        self.buildAnketa()
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                )
            }
        }
    }
    
    func buildPrepareRequest() {
        self.json_request = [String: Any]()
        if (
            self.anketa != nil &&
            self.anketa!.count > 0
        ) {
            for i in 0...self.anketa!.count - 1 {
                switch self.anketa![i]["type"] as! String {
                case "group":
                    let group_items = self.anketa![i]["items"] as! Array<[String: Any]>
                    if group_items.count > 0 {
                        for j in 0...group_items.count - 1 {
                            switch group_items[j]["type"] as! String {
                            case "radio":
                                let radio_value = group_items[j]["value"] is NSNull ? nil : group_items[j]["value"] as? Int
                                let key = group_items[j]["key"] as! String
                                self.json_request![key] = radio_value
                                break
                            case "counter":
                                let counter_value = group_items[j]["value"] is NSNull || group_items[j]["value"] as! Int == 0 ? nil : group_items[j]["value"] as? Int
                                let key = group_items[j]["key"] as! String
                                self.json_request![key] = counter_value
                                break
                            case "number":
                                let key = group_items[j]["key"] as! String
                                if let numberString = group_items[j]["value"] as? String, let numberValue = Int(numberString) {
                                    self.json_request![key] = numberValue
                                } else if let numberValue = group_items[j]["value"] as? Double {
                                    self.json_request![key] = Int(numberValue)
                                } else if let numberValue = group_items[j]["value"] as? Int {
                                    self.json_request![key] = numberValue
                                } else {
                                    self.json_request![key] = nil
                                }
                                
                                break
                            case "map":
                                let city_id = group_items[j]["city_id"] is NSNull ? nil : group_items[j]["city_id"] as? Int
                                self.json_request!["city_id"] = city_id
                                
                                let lat = group_items[j]["lat"] is NSNull ? nil : group_items[j]["lat"] as? String
                                self.json_request!["lat"] = lat
                                
                                let lng = group_items[j]["lng"] is NSNull ? nil : group_items[j]["lng"] as? String
                                self.json_request!["lng"] = lng
                                
                                let address = group_items[j]["value"] is NSNull ? nil : group_items[j]["value"] as? String
                                self.json_request!["address"] = address
                                
                                break
                            case "floor":
                                let floor_floor_count = group_items[j]["floor_count"] == nil || group_items[j]["floor_count"] is NSNull ? nil : group_items[j]["floor_count"] as? Int
                                self.json_request!["floor_count"] = floor_floor_count
                                break
                            case "floor_range":
                                let floor_range_floor = group_items[j]["floor"] == nil || group_items[j]["floor"] is NSNull ? nil : group_items[j]["floor"] as? Int
                                
                                let floor_range_floor_count = group_items[j]["floor_count"] == nil || group_items[j]["floor_count"] is NSNull ? nil : group_items[j]["floor_count"] as? Int
                                
                                if (
                                    floor_range_floor == nil ||
                                    floor_range_floor_count == nil
                                ) {
                                    self.json_request!["floor"] = nil
                                    self.json_request!["floor_count"] = nil
                                } else {
                                    self.json_request!["floor"] = floor_range_floor
                                    self.json_request!["floor_count"] = floor_range_floor_count
                                }
                                
                                break
                            case "text":
                                let text_value = group_items[j]["value"] is NSNull ? nil : group_items[j]["value"] as? String
                                let key = group_items[j]["key"] as! String
                                self.json_request![key] = text_value
                                break
                            default:
                                break
                            }
                        }
                    }
                    break
                case "list_group":
                    if self.anketa![i]["value"] is NSNull {
                        
                    } else {
                        let value = self.anketa![i]["value"] as! Array<Int>
                        let key = self.anketa![i]["key"] as! String
                        self.json_request![key] = value
                    }
                    break
                /*
                case "time_range":
                    let time_range_from_value = self.anketa![i]["guest_time_from"] is NSNull ? nil : self.anketa![i]["guest_time_from"] as? String
                    self.json_request!["guest_time_from"] = time_range_from_value
                    
                    let time_range_to_value = self.anketa![i]["guest_time_to"] is NSNull ? nil : self.anketa![i]["guest_time_to"] as? String
                    self.json_request!["guest_time_to"] = time_range_to_value
                    
                    break
                */
                case "time_select":
                    let key = self.anketa![i]["key"] as! String
                    switch key {
                    case "guest_time_from":
                        var time_select_from_value: String?
                        if self.anketa![i]["value"] is NSNull {
                            
                        } else {
                            time_select_from_value = self.anketa![i]["value"] as? String
                        }
                        self.json_request!["guest_time_from"] = time_select_from_value
                        break
                    case "guest_time_to":
                        var time_select_to_value: String?
                        if self.anketa![i]["value"] is NSNull {
                            
                        } else {
                            time_select_to_value = self.anketa![i]["value"] as? String
                        }
                        self.json_request!["guest_time_to"] = time_select_to_value
                        break
                    default:
                        break
                    }
                    
                    break
                case "images":
                    let images_value = self.anketa![i]["items"] is NSNull ? nil : self.anketa![i]["items"] as? Array<[String: Any]>
                    self.json_request!["images"] = images_value
                    
                    break
                
                default:
                    break
                }
            }
        }
    }
    
    func buildAnketa() {
        self.LIST = Array<[String: Any]>()
        
        if (
            self.anketa != nil &&
            self.anketa!.count > 0
        ) {
            for i in 0...self.anketa!.count - 1 {
                let item = self.anketa![i]
                
                switch item["type"] as! String {
                case "group":
                    
                    let group_item = [
                        "cell": "group_cell",
                        "height": CGFloat(0),
                        "name": item["name"]
                    ] as! [String: Any]
                    self.LIST.append(group_item)

                    let group_items = item["items"] as! Array<[String: Any]>
                    if group_items.count > 0 {
                        for j in 0...group_items.count - 1 {
                            
                            switch group_items[j]["type"] as! String {
                            case "radio":
                                
                                var radio_item = group_items[j]
                                radio_item["cell"] = "radio_cell"
                                radio_item["height"] = CGFloat(0)
                                self.LIST.append(radio_item)
                                
                                break
                            case "counter":
                                
                                var counter_item = group_items[j]
                                if counter_item["disabled"] as! Bool == false {
                                    counter_item["cell"] = "counter_cell"
                                    counter_item["height"] = CGFloat(0)
                                    self.LIST.append(counter_item)
                                }
                                
                                break
                            case "number":
                                
                                var number_item = group_items[j]
                                if number_item["disabled"] as! Bool == false {
                                    number_item["cell"] = "number_cell"
                                    number_item["height"] = CGFloat(90)
                                    number_item["keyboard"] = UIKeyboardType.numberPad
                                    number_item["capitalize"] = false
                                    number_item["hint"] = ""
                                    number_item["anketa_index"] = i
                                    number_item["group_index"] = j
                                    self.LIST.append(number_item)
                                }
                                
                                break
                            case "map":
                                
                                var map_item = group_items[j]
                                if map_item["disabled"] as! Bool == false {
                                    map_item["cell"] = "map_cell"
                                    map_item["height"] = CGFloat(0)
                                    self.LIST.append(map_item)
                                }
                                
                                break
                            case "floor":
                                
                                var floor_item = group_items[j]
                                if floor_item["disabled"] as! Bool == false {
                                    floor_item["cell"] = "floor_cell"
                                    floor_item["height"] = CGFloat(0)
                                    self.LIST.append(floor_item)
                                }
                                
                                break
                            case "floor_range":
                                
                                var floor_range_item = group_items[j]
                                if floor_range_item["disabled"] as! Bool == false {
                                    floor_range_item["cell"] = "floor_range_cell"
                                    floor_range_item["height"] = CGFloat(0)
                                    self.LIST.append(floor_range_item)
                                }
                                
                                break
                            case "text":
                                
                                var text_item = group_items[j]
                                if text_item["disabled"] as! Bool == false {
                                    text_item["cell"] = "text_cell"
                                    text_item["height"] = CGFloat(0)
                                    text_item["anketa_index"] = i
                                    text_item["group_index"] = j
                                    self.LIST.append(text_item)
                                }
                                
                                break
                            default:
                                break
                            }
                        }
                    }
                    break
                case "list_group":
                    
                    let key = item["key"] as! String
                    let parent_type = item["type"] as! String
                    let value = item["value"]
                    let list_group_items = item["items"] as! Array<[String: Any]>

                    if list_group_items.count > 0 {
                        for j in 0...list_group_items.count - 1 {
                            
                            let list_group_item = [
                                "cell": "list_group_cell",
                                "height": CGFloat(0),
                                "name": list_group_items[j]["name"]
                            ] as! [String: Any]
                            self.LIST.append(list_group_item)
                            
                            let key_items = list_group_items[j][key] as! Array<[String: Any]>
                            if key_items.count > 0 {
                                for k in 0...key_items.count - 1 {
                                    let key_item_type = key_items[k]["type"] as! String
                                    switch key_item_type {
                                    case "switch":
                                        
                                        var key_item = key_items[k]
                                        key_item["cell"] = "switch_cell"
                                        key_item["height"] = CGFloat(0)
                                        key_item["key"] = key
                                        key_item["parent_type"] = parent_type
                                        key_item["value"] = value
                                        self.LIST.append(key_item)
                                        
                                        break
                                    default:
                                        break
                                    }
                                }
                            }
                        }
                    }
                    break
                /*
                case "time_range":
                    
                    var time_range_cell = self.anketa![i]
                    if time_range_cell["disabled"] as! Bool == false {
                        time_range_cell["cell"] = "time_range_cell"
                        time_range_cell["height"] = CGFloat(0)
                        self.LIST.append(time_range_cell)
                    }
                    
                    break
                */
                case "time_select":
                    
                    var time_range_cell = self.anketa![i]
                    if time_range_cell["disabled"] as! Bool == false {
                        time_range_cell["cell"] = "time_select_cell"
                        time_range_cell["height"] = CGFloat(0)
                        self.LIST.append(time_range_cell)
                    }
                    
                    break
                case "images":
                    
                    let images = self.anketa![i]["items"] as! Array<[String: Any]>
                    if images.count > 0 {
                        var images_cell = self.anketa![i]
                        images_cell["cell"] = "images_cell"
                        images_cell["height"] = CGFloat(0)
                        self.LIST.append(images_cell)
                    }
                case "restriction":
                    //restriction_text_cell
//                    class RealtySellOutItemAnketaRestictionCell
                    var text_item = self.anketa![i]
                    text_item["cell"] = "restriction_text_cell"
                    text_item["height"] = CGFloat(0)
                    text_item["text"] = self.anketa![i]["text"]
                    self.LIST.append(text_item)
                case "rules":
                    //rules_text_cell
//                    class RealtySellOutItemAnketaRulesCell
                    var text_item = self.anketa![i]
                    text_item["cell"] = "rules_text_cell"
                    text_item["height"] = CGFloat(0)
                    text_item["text"] = self.anketa![i]["text"]
                    break
                default:
                    break
                }
            }
        }

        var add_photo_item = [String: Any]()
        add_photo_item["cell"] = "add_image_cell"
        add_photo_item["height"] = CGFloat(0)
        self.LIST.append(add_photo_item)

        ProgressHUD.dismiss()
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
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
        case "group_cell":
            (cell as! RealtySellOutItemAnketaGroupCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "radio_cell":
            (cell as! RealtySellOutItemAnketaRadioCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "counter_cell":
            (cell as! RealtySellOutItemAnketaCounterCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "number_cell":
            (cell as! RealtySellOutItemAnketaNumberCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "map_cell":
            (cell as! RealtySellOutItemAnketaMapCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "floor_cell":
            (cell as! RealtySellOutItemAnketaFloorCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "floor_range_cell":
            (cell as! RealtySellOutItemAnketaFloorRangeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_cell":
            (cell as! RealtySellOutItemAnketaTextCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "list_group_cell":
            (cell as! RealtySellOutItemAnketaListGroupCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "switch_cell":
            (cell as! RealtySellOutItemAnketaSwitchCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_range_cell":
            (cell as! RealtySellOutItemAnketaTimeRangeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_select_cell":
            (cell as! RealtySellOutItemAnketaTimeSelectCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "images_cell":
            (cell as! RealtySellOutItemAnketaImagesCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "add_image_cell":
            (cell as! RealtySellOutItemAnketaAddImageCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "restriction_text_cell":
            (cell as! RealtySellOutItemAnketaRestictionCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "rules_text_cell":
            (cell as! RealtySellOutItemAnketaRulesCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        switch row["cell"] as! String {
        case "rules_text_cell":
            guard let url = URL(string: GloVar.shared.SETTINGS_ESTATE["link_privacy_policy"] as! String) else {
                return
            }
            UIApplication.shared.open(url)
            break
        default: break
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

extension RealtySellOutItemAnketaViewController: BonsaiControllerDelegate {
    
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

