//
//  BottomSheetOfferInfoViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 30.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetOfferInfoImageCell_CollectionItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var collectionItemButton: MKButton!
    @IBAction func collectionItemButton_Click(_ sender: Any) {
    }
    
    func refreshField(
        images: [String],
        index: Int,
        vc: BottomSheetOfferInfoViewController
    ) {
        self.images = images
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            if self.images?.count ?? 0 > 0 {
                let width = Int(UIScreen.main.bounds.width)
                let height = Int(width / 2)
                let frame = CGRect(x: 0, y: 0, width: width, height: height)
                self.prepareForReuse()
                self.photoImageView.downloadToCollectionView(
                    at: self,
                    urlStr: self.images?[self.index] ?? "",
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
    var images: [String]?
    weak var vc: BottomSheetOfferInfoViewController?
}

class BottomSheetOfferInfoImageCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var offerImage: DownloadableImageView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var photoCountLabel: UILabel!
    
    @IBOutlet weak var shareLinkFloatView: UIView!
    @IBOutlet weak var shareLinkFloatButton: MKButton!
    @IBAction func sharLinkFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(shareLinkFloatButton.rippleDuration) {
            if let current_offer = self.vc?.current_offer, let shareLink = current_offer["share_link"] as? String {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self.vc?.present(activity, animated: true, completion: nil)
            }
        }
    }
    
    @IBOutlet weak var closeButton: MKButton!
    @IBAction func closeButton_Click(_ sender: Any) {
        GloVar.shared.delay(closeButton.rippleDuration) {
            let indexPath = IndexPath(row: self.vc!.sender_offer_index!, section: 0)
            if self.vc!.parentVC is PointOneLevelViewController {
                if (self.vc!.parentVC as! PointOneLevelViewController).can_refresh == false {
                    return
                }
                (self.vc!.parentVC as! PointOneLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.vc!.parentVC as! PointOneLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.vc!.parentVC as! PointOneLevelViewController).refreshBasketLine()
            }
            
            if self.vc!.parentVC is PointTwoLevelViewController {
                if (self.vc!.parentVC as! PointTwoLevelViewController).can_refresh == false {
                    return
                }
                (self.vc!.parentVC as! PointTwoLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.vc!.parentVC as! PointTwoLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.vc!.parentVC as! PointTwoLevelViewController).refreshBasketLine()
            }
            
            if self.vc!.parentVC is PointTwoLevelChildrenViewController {
                if (self.vc!.parentVC as! PointTwoLevelChildrenViewController).can_refresh == false {
                    return
                }
                (self.vc!.parentVC as! PointTwoLevelChildrenViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.vc!.parentVC as! PointTwoLevelChildrenViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.vc!.parentVC as! PointTwoLevelChildrenViewController).refreshBasketLine()
            }
            
            self.vc!.performSegueToReturnBack()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetOfferInfoViewController) {
        
        DispatchQueue.main.async(execute: {
            self.field = field
            self.index = index
            self.vc = vc
            self.items = (self.vc!.current_offer!["images_small"] as? Array<String>) ?? (self.vc!.current_offer!["images"] as? Array<String>) ?? []
            
            
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            
            if self.items.count == 0 {
                self.offerImage.isHidden = false
                
                
                let frame = self.offerImage.frame
                let imageUrl = (self.vc!.current_offer!["image_small"] as? String) ?? (self.vc!.current_offer!["image"] as? String) ?? ""
                self.offerImage.downloadToTableView(
                    at: self,
                    urlStr: imageUrl,
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_offer.png",
                    image_frame: frame
                )
                self.collectionView.isHidden = true
            } else {
                self.collectionView.isHidden = false
                self.offerImage.isHidden = true
            }

            var current_page = 0
            if self.collectionView.contentOffset.x >= self.collectionView.frame.size.width {
                current_page = Int(self.collectionView.contentOffset.x / self.collectionView.frame.size.width)
            }
            if self.items.count == 0 {
                self.photoCountLabel.text = String(current_page + 1) + "/" + String(1)
            } else {
                self.photoCountLabel.text = String(current_page + 1) + "/" + String(self.items.count)
            }
            
            self.collectionView.remembersLastFocusedIndexPath = true

            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    var items: [String] = [String]()
    weak var vc: BottomSheetOfferInfoViewController?
}

extension BottomSheetOfferInfoImageCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = Int(UIScreen.main.bounds.width)
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! BottomSheetOfferInfoImageCell_CollectionItemCell
        
        DispatchQueue.main.async(execute: {
            cell.refreshField(
                images: self.items,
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
            self.photoCountLabel.text = String(current_page + 1) + "/" + String(self.items.count)
        }
    }
}

class BottomSheetOfferInfoNameCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetOfferInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
            self.descLabel.text = self.field!["desc"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetOfferInfoViewController?
}

class BottomSheetOfferInfoDescCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    var alreadyUpdated = false
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetOfferInfoViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
            self.descLabel.text = self.field!["desc"] as? String
            if !self.alreadyUpdated {
                self.vc!.table_view.reloadRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
                self.alreadyUpdated = true
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetOfferInfoViewController?
}

class BottomSheetOfferInfoComboSelectCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var name1Label: UILabel!
    @IBOutlet weak var checkBox1ImageView: UIImageView!
    @IBOutlet weak var button1: MKButton!
    
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var name2Label: UILabel!
    @IBOutlet weak var checkBox2ImageView: UIImageView!
    @IBOutlet weak var button2: MKButton!
    
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var name3Label: UILabel!
    @IBOutlet weak var checkBox3ImageView: UIImageView!
    @IBOutlet weak var button3: MKButton!
    
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var name4Label: UILabel!
    @IBOutlet weak var checkBox4ImageView: UIImageView!
    @IBOutlet weak var button4: MKButton!
    
    @IBOutlet weak var view5: UIView!
    @IBOutlet weak var name5Label: UILabel!
    @IBOutlet weak var checkBox5ImageView: UIImageView!
    @IBOutlet weak var button5: MKButton!
    
    @IBOutlet weak var view6: UIView!
    @IBOutlet weak var name6Label: UILabel!
    @IBOutlet weak var checkBox6ImageView: UIImageView!
    @IBOutlet weak var button6: MKButton!
    
    @IBOutlet weak var view7: UIView!
    @IBOutlet weak var name7Label: UILabel!
    @IBOutlet weak var checkBox7ImageView: UIImageView!
    @IBOutlet weak var button7: MKButton!
    
    @IBOutlet weak var view8: UIView!
    @IBOutlet weak var name8Label: UILabel!
    @IBOutlet weak var checkBox8ImageView: UIImageView!
    @IBOutlet weak var button8: MKButton!
    
    @IBOutlet weak var view9: UIView!
    @IBOutlet weak var name9Label: UILabel!
    @IBOutlet weak var checkBox9ImageView: UIImageView!
    @IBOutlet weak var button9: MKButton!
    
    @IBOutlet weak var view10: UIView!
    @IBOutlet weak var name10Label: UILabel!
    @IBOutlet weak var checkBox10ImageView: UIImageView!
    @IBOutlet weak var button10: MKButton!
    
    
    @IBOutlet weak var view11: UIView!
    @IBOutlet weak var name11Label: UILabel!
    @IBOutlet weak var checkBox11ImageView: UIImageView!
    @IBOutlet weak var button11: MKButton!
    
    @IBOutlet weak var view12: UIView!
    @IBOutlet weak var name12Label: UILabel!
    @IBOutlet weak var checkBox12ImageView: UIImageView!
    @IBOutlet weak var button12: MKButton!
    
    @IBOutlet weak var view13: UIView!
    @IBOutlet weak var name13Label: UILabel!
    @IBOutlet weak var checkBox13ImageView: UIImageView!
    @IBOutlet weak var button13: MKButton!
    
    @IBOutlet weak var view14: UIView!
    @IBOutlet weak var name14Label: UILabel!
    @IBOutlet weak var checkBox14ImageView: UIImageView!
    @IBOutlet weak var button14: MKButton!
    
    @IBOutlet weak var view15: UIView!
    @IBOutlet weak var name15Label: UILabel!
    @IBOutlet weak var checkBox15ImageView: UIImageView!
    @IBOutlet weak var button15: MKButton!
    
    @IBOutlet weak var view16: UIView!
    @IBOutlet weak var name16Label: UILabel!
    @IBOutlet weak var checkBox16ImageView: UIImageView!
    @IBOutlet weak var button16: MKButton!
    
    @IBOutlet weak var view17: UIView!
    @IBOutlet weak var name17Label: UILabel!
    @IBOutlet weak var checkBox17ImageView: UIImageView!
    @IBOutlet weak var button17: MKButton!
    
    @IBOutlet weak var view18: UIView!
    @IBOutlet weak var name18Label: UILabel!
    @IBOutlet weak var checkBox18ImageView: UIImageView!
    @IBOutlet weak var button18: MKButton!
    
    @IBOutlet weak var view19: UIView!
    @IBOutlet weak var name19Label: UILabel!
    @IBOutlet weak var checkBox19ImageView: UIImageView!
    @IBOutlet weak var button19: MKButton!
    
    @IBOutlet weak var view20: UIView!
    @IBOutlet weak var name20Label: UILabel!
    @IBOutlet weak var checkBox20ImageView: UIImageView!
    @IBOutlet weak var button20: MKButton!
    
    @IBOutlet weak var view21: UIView!
    @IBOutlet weak var name21Label: UILabel!
    @IBOutlet weak var checkBox21ImageView: UIImageView!
    @IBOutlet weak var button21: MKButton!
    
    @IBOutlet weak var view22: UIView!
    @IBOutlet weak var name22Label: UILabel!
    @IBOutlet weak var checkBox22ImageView: UIImageView!
    @IBOutlet weak var button22: MKButton!
    
    @IBOutlet weak var view23: UIView!
    @IBOutlet weak var name23Label: UILabel!
    @IBOutlet weak var checkBox23ImageView: UIImageView!
    @IBOutlet weak var button23: MKButton!
    
    @IBOutlet weak var view24: UIView!
    @IBOutlet weak var name24Label: UILabel!
    @IBOutlet weak var checkBox24ImageView: UIImageView!
    @IBOutlet weak var button24: MKButton!
    
    @IBOutlet weak var view25: UIView!
    @IBOutlet weak var name25Label: UILabel!
    @IBOutlet weak var checkBox25ImageView: UIImageView!
    @IBOutlet weak var button25: MKButton!
    
    @IBAction func selectButton_Click(_ sender: UIButton) {
        DispatchQueue.main.async(execute: {
            self.selectItem(sender)
        })
    }
    
    private var alreadyUpdated = false
    private let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
    private var views: [UIView] = []
    private var nameLabels: [UILabel] = []
    private var checkBoxImageViews: [UIImageView] = []
    private var buttons: [MKButton] = []
    
    var type: SelectType = .select
    var index: Int = -1
    var propertyIndex: Int = 0
    
    var field: [String: Any]?
    weak var vc: BottomSheetOfferInfoViewController?
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetOfferInfoViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        DispatchQueue.main.async(execute: {
            self.views = [
                self.view1, self.view2, self.view3, self.view4, self.view5,
                self.view6, self.view7, self.view8, self.view9, self.view10,
                self.view11, self.view12, self.view13, self.view14, self.view15,
                self.view16, self.view17, self.view18, self.view19, self.view20,
                self.view21, self.view22, self.view23, self.view24, self.view25
            ]
            self.nameLabels = [
                self.name1Label, self.name2Label, self.name3Label, self.name4Label, self.name5Label,
                self.name6Label, self.name7Label, self.name8Label, self.name9Label, self.name10Label,
                self.name11Label, self.name12Label, self.name13Label, self.name14Label, self.name15Label,
                self.name16Label, self.name17Label, self.name18Label, self.name19Label, self.name20Label,
                self.name21Label, self.name22Label, self.name23Label, self.name24Label, self.name25Label
            ]
            
            self.checkBoxImageViews = [
                self.checkBox1ImageView, self.checkBox2ImageView, self.checkBox3ImageView, self.checkBox4ImageView, self.checkBox5ImageView,
                self.checkBox6ImageView, self.checkBox7ImageView, self.checkBox8ImageView, self.checkBox9ImageView, self.checkBox10ImageView,
                self.checkBox11ImageView, self.checkBox12ImageView, self.checkBox13ImageView, self.checkBox14ImageView, self.checkBox15ImageView,
                self.checkBox16ImageView, self.checkBox17ImageView, self.checkBox18ImageView, self.checkBox19ImageView, self.checkBox20ImageView,
                self.checkBox21ImageView, self.checkBox22ImageView, self.checkBox23ImageView, self.checkBox24ImageView, self.checkBox25ImageView
            ]
            
            self.buttons = [
                self.button1, self.button2, self.button3, self.button4, self.button5,
                self.button6, self.button7, self.button8, self.button9, self.button10,
                self.button11, self.button12, self.button13, self.button14, self.button15,
                self.button16, self.button17, self.button18, self.button19, self.button20,
                self.button21, self.button22, self.button23, self.button24, self.button25
            ]
            
            self.propertyIndex = field["propertyIndex"] as! Int
            self.setProperties()
        })
    }
    
    
    fileprivate func setProperties() {
        guard let properties = field?["properties"] as? [String: Any],
              let items = properties["items"] as? [[String: Any]] else {
            return
        }
        
        
        type = (properties["type"] as? String) == "select" ? .select : .multiselect
        
        let mutableString = NSMutableAttributedString(string: "")
        
        let nameAttributedString = NSAttributedString(string: (properties["name"] as? String)!, attributes: [
            .font: UIFont(name: "Rubik", size: 16)!,
            .foregroundColor: UIColor.init(hex: "#333333")!
        ])
        
        let priceAttributedString = NSAttributedString(string: "\n" + setLocale(name: "SELECT_TO_COUNT").replacingOccurrences(of: "{number}", with: String(properties["max_select"] as! Int)), attributes: [
            .font: UIFont(name: "Rubik", size: 14)!,
            .foregroundColor: UIColor.init(hex: "#6D7885")!
        ])
        
        mutableString.append(nameAttributedString)
        if properties["max_select"] as! Int != 0 {
            mutableString.append(priceAttributedString)
        }
        
        txtLabel.attributedText = mutableString
        views.forEach { $0.isHidden = true }
        for itemIndex in 0..<items.count {
            let itemName = items[itemIndex]["name"] as? String ?? ""
            let price = items[itemIndex]["price"] as? Int ?? 0
            let quantity = items[itemIndex]["quantity"] as? Int ?? 0
            let unit = items[itemIndex]["unit"] as? String ?? ""
            
            views[itemIndex].isHidden = false
            buttons[itemIndex].tag = itemIndex
            
            let isSelected = calculateIsSelected(itemIndex: itemIndex)
            
            let mutableString = createAttributedString(itemName: itemName, quantity: quantity, unit: unit, price: price, isSelected: isSelected)
            
            nameLabels[itemIndex].attributedText = mutableString
            updateCheckBoxImageView(itemIndex: itemIndex, isSelected: isSelected)
            
            //            if itemIndex == items.count - 1 {
            //                if !alreadyUpdated {
            //                    vc?.table_view.reloadRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
            //                }
            //            }
        }
        
        //        if !alreadyUpdated {
        //            vc?.table_view.reloadRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
        //            alreadyUpdated = true
        //        }
    }
    
    fileprivate func calculateIsSelected(itemIndex: Int) -> Bool {
        guard var properties = field?["properties"] as? [String: Any],
              var items = properties["items"] as? [[String: Any]],
              let offer = field?["offer"] as? [String: Any],
              let propertyIds = offer["property_ids"] as? [Int] else {
            return false
        }
        
        let isSelected = propertyIds.contains(where: { $0 == (items[itemIndex]["id"] as? Int ?? 0) })
        items[itemIndex]["status"] = isSelected ? "selected" : "not_selected"
        
        
        properties["items"] = items
        self.field!["properties"] = properties
        
        // Теперь проверьте статус элемента с индексом itemIndex
        return isSelected
    }
    
    fileprivate func selectItem(_ sender: UIButton) {
        guard var properties = self.field?["properties"] as? [String: Any],
              var items = properties["items"] as? [[String: Any]] else {
            return
        }
        
        let minSelect = properties["min_select"] as? Int ?? 0
        let maxSelect = properties["max_select"] as? Int ?? 0
        
        let buttonIndex = sender.tag
        
        if type == .multiselect {
            if (items.filter { $0["status"] as? String == "selected" }.count) == maxSelect {
                for index in 0..<items.count {
                    items[index]["status"] = "not_selected"
                }
            }
        }
        
        for indexForItem in 0..<items.count {
            if type == .select {
                if (indexForItem == buttonIndex && minSelect == 0 && items[indexForItem]["status"] as! String != "not_selected") {
                    items[indexForItem]["status"] = "not_selected"
                } else {
                    items[indexForItem]["status"] = (indexForItem == buttonIndex) ? "selected" : "not_selected"
                }
            } else if type == .multiselect {
                if (items.filter { $0["status"] as? String == "selected" }.count) < maxSelect {
                    if indexForItem == buttonIndex {
                        if items[indexForItem]["status"] as? String == "selected" {
                            items[indexForItem]["status"] = "not_selected"
                        } else {
                            items[indexForItem]["status"] = "selected"
                        }
                    }
                } else if (items.filter { $0["status"] as? String == "selected" }.count) > minSelect {
                    if indexForItem == buttonIndex {
                        items[indexForItem]["status"] = "not_selected"
                    }
                }
            }
        }
        
        var offer = field!["offer"] as! [String: Any]
        var currentPropertyIds = offer["property_ids"] as! [Int]
        
        // Обновление propertyIds
        for item in items {
            if let id = item["id"] as? Int {
                if item["status"] as? String == "selected" && !currentPropertyIds.contains(id) {
                    currentPropertyIds.append(id)
                } else if item["status"] as? String == "not_selected", let index = currentPropertyIds.firstIndex(of: id) {
                    currentPropertyIds.remove(at: index)
                }
            }
        }
        
        
        properties["items"] = items
        self.field!["properties"] = properties
        offer["property_ids"] = currentPropertyIds
        self.field!["offer"] = offer
        self.vc!.current_offer!["property_ids"] = currentPropertyIds
        self.vc!.selected_property_ids = currentPropertyIds
        
        DispatchQueue.main.async {
            if var mainProperties: [[String : Any]] = self.vc!.current_offer!["properties"] as? [[String: Any]], self.propertyIndex < mainProperties.count {
                mainProperties[self.propertyIndex] = properties
                self.vc!.current_offer!["properties"] = mainProperties
                let selectedItemsIds: [Int] = mainProperties.compactMap { property in
                    (property["items"] as? [[String: Any]])?
                        .filter { $0["status"] as? String == "selected" }
                        .compactMap { $0["id"] as? Int }
                }.flatMap { $0 }.enumerated().sorted { $0.element < $1.element }.map { $0.element }
                
                self.vc!.selected_property_ids = selectedItemsIds
                self.vc!.current_offer!["property_ids"] = selectedItemsIds
                self.field!["property_ids"] = selectedItemsIds
                
                self.refreshField(field: self.field!, index: self.index, vc: self.vc!)
                
                if self.vc!.isEditingMode {
                    self.vc!.getOfferItemPrice(property_ids: selectedItemsIds, offer_id:  self.vc!.current_offer!["id"] as! Int) { price in
                        self.vc!.current_offer!["price"] = Double(price)
                        let indexPath = IndexPath(row: self.vc!.LIST.count - 1, section: 0)
                        DispatchQueue.main.async {
                            self.vc!.table_view.reloadRows(at: [indexPath], with: .automatic)
                        }
                    }
                }
                
            }
            
        }
        
        
    }
    
    private func createAttributedString(itemName: String, quantity: Int, unit: String, price: Int, isSelected: Bool) -> NSMutableAttributedString {
        let mutableString = NSMutableAttributedString(string: "")
        
        let nameAttributedString = NSAttributedString(string: itemName + " (\(quantity) \(unit))", attributes: [
            .font: UIFont(name: "Rubik", size: 14)!,
            .foregroundColor: isSelected ? UIColor.appColorPurple : UIColor.init(hex: "#333333")!
        ])
        
        let priceAttributedString = NSAttributedString(string: " +\(price) \(symbol)", attributes: [
            .font: UIFont(name: "Rubik", size: 14)!,
            .foregroundColor: UIColor.init(hex: "#6D7885")!
        ])
        
        mutableString.append(nameAttributedString)
        mutableString.append(priceAttributedString)
        
        return mutableString
    }
    
    private func updateCheckBoxImageView(itemIndex: Int, isSelected: Bool) {
        checkBoxImageViews[itemIndex].image = (type == .select) ?
        UIImage(named: isSelected ? "icon_radio_active" : "icon_radio_unactive")!.withRenderingMode(.alwaysOriginal) :
        UIImage(named: isSelected ? "icon_check_order_active" : "icon_check_order_unactive")!.withRenderingMode(.alwaysOriginal)
    }
    
    
    enum SelectType {
        case select
        case multiselect
    }
}

class BottomSheetOfferInfoButtonCell: UITableViewCell {
    @IBOutlet weak var basketButton: MKButton!
    @IBAction func basketButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketButton.rippleDuration) {
            if (
                self.vc!.current_point!["has_delivery"] as! Bool &&
                self.vc!.current_point!["zone_status"] as! String == "out"
            ) {
                self.vc!.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            
            if let recommendations = self.vc!.current_offer!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                let recVC = BottomSheetRecommendationsVC(recommendations)
                recVC.addNewProduct = { [weak self] product in
                    guard let self = self else { return }
                    let order = Order()
                    order.addItemToBasket(
                        activity: self.vc!,
                        point: self.vc!.current_point!,
                        offer: product.toDictionary(),
                        delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { _ in
                            (self.vc!.parentVC as? BasketPageViewController)?.refreshBasket()
                            (self.vc!.parentVC as? BasketPageViewController)?.refreshPage()
                        }
                }
                self.vc!.presentPanModal(recVC)
            }
            
            self.addItemInBasket()
        }
    }
    @IBOutlet weak var basketMinusButtonImage: UIImageView!
    @IBOutlet weak var basketMinusButton: MKButton!
    @IBAction func basketMinusButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketMinusButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: self.vc!.current_offer!
                )
                self.basketButton.setTitle(button_text, for: .normal)
                if button_text == setLocale(name: "INTO_BASKET") {
                    self.basketMinusButton.isHidden = true
                    self.basketPlusButton.isHidden = true
                    self.basketMinusButtonImage.isHidden = true
                    self.basketPlusButtonImage.isHidden = true
                }
                
                self.basketFloatView.isHidden = true
                self.basketButtonLeftConstraint.constant = 20
                self.point_in_basket = order.pointInBasket(point_id: self.vc!.current_point!["id"] as! Int)
                if self.point_in_basket {
                    self.basketFloatView.isHidden = false
                    self.basketButtonLeftConstraint.constant = 107
                }
                
                let indexPath = IndexPath(row: self.vc!.sender_offer_index!, section: 0)
                
                if self.vc!.parentVC is BasketPageViewController {
                    (self.vc!.parentVC as! BasketPageViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                    (self.vc!.parentVC as! BasketPageViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    
                    (self.vc!.parentVC as! BasketPageViewController).refreshBasket()
                }
                
                if self.vc!.parentVC is PointOneLevelViewController {
                    if (self.vc!.parentVC as! PointOneLevelViewController).can_refresh == false {
                        return
                    }
                    (self.vc!.parentVC as! PointOneLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                    (self.vc!.parentVC as! PointOneLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    
                    (self.vc!.parentVC as! PointOneLevelViewController).refreshBasketLine()
                }
                
                if self.vc!.parentVC is PointTwoLevelViewController {
                    if (self.vc!.parentVC as! PointTwoLevelViewController).can_refresh == false {
                        return
                    }
                    (self.vc!.parentVC as! PointTwoLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                    (self.vc!.parentVC as! PointTwoLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    
                    (self.vc!.parentVC as! PointTwoLevelViewController).refreshBasketLine()
                }
                
                if self.vc!.parentVC is PointTwoLevelChildrenViewController {
                    if (self.vc!.parentVC as! PointTwoLevelChildrenViewController).can_refresh == false {
                        return
                    }
                    (self.vc!.parentVC as! PointTwoLevelChildrenViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                    (self.vc!.parentVC as! PointTwoLevelChildrenViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    
                    (self.vc!.parentVC as! PointTwoLevelChildrenViewController).refreshBasketLine()
                }
            })
        }
    }
    @IBOutlet weak var basketPlusButtonImage: UIImageView!
    @IBOutlet weak var basketPlusButton: MKButton!
    @IBAction func basketPlusButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketPlusButton.rippleDuration) {
            self.addItemInBasket()
        }
    }
    
    @IBOutlet weak var basketButtonLeftConstraint: NSLayoutConstraint!
    @IBOutlet weak var basketFloatView: UIView!
    @IBOutlet weak var basketFloatButton: MKButton!
    @IBAction func basketFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketFloatButton.rippleDuration) {
            
            let alert_text = setLocale(name: "ALERT_ASK_GO_TO_BASKET")
            let alert = UIAlertController(
                title: setLocale(name: "WARNING"),
                message: alert_text,
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: setLocale(name: "GO"),
                style: .default,
                handler: { _ in
                    alert.dismiss(animated: true)
                    
                    let order = Order()
                    var basket_list = order.getBasketOrderList()
                    if basket_list.count > 0 {
                        for i in 0...basket_list.count - 1 {
                            basket_list[i]["method"] = self.vc!.DELIVERY_PICKUP_METHOD
                        }
                        order.saveBasketOrderList(basket_list: basket_list)
                    }
                    
                    self.vc!.open_basket_float = true
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "BasketPageVC") as! BasketPageViewController
                    vc.is_float = true
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            )
            let cancelAction = UIAlertAction(
                title: setLocale(name: "CANCEL"),
                style: .cancel,
                handler: { _ in
                    alert.dismiss(animated: true)
                }
            )
            alert.addAction(okAction)
            alert.addAction(cancelAction)
            self.vc!.present(alert, animated: true, completion: nil)
        }
    }
    
//    @IBOutlet weak var dublicateButton: MKButton!
//    @IBAction func dublicateButton_Click(_ sender: Any) {
//        GloVar.shared.delay(dublicateButton.rippleDuration) {
//
//            //            let alert_text = setLocale(name: "ALERT_ASK_DUPLICATE_ORDER")
//            //            let alert = UIAlertController(
//            //                title: setLocale(name: "WARNING"),
//            //                message: alert_text,
//            //                preferredStyle: .alert
//            //            )
//            //            let okAction = UIAlertAction(
//            //                title: "OK",
//            //                style: .default,
//            //                handler: { _ in
//            //                    alert.dismiss(animated: true)
//            //
//            self.vc!.randomIdentityForCombo = Int.random(in: 1...9999999999)
//            self.addItemInBasket()
//            //                }
//            //            )
//            //            let cancelAction = UIAlertAction(
//            //                title: setLocale(name: "CANCEL"),
//            //                style: .cancel,
//            //                handler: { _ in
//            //                    alert.dismiss(animated: true)
//            //                }
//            //            )
//            //            alert.addAction(okAction)
//            //            alert.addAction(cancelAction)
//            //            self.vc!.present(alert, animated: true, completion: nil)
//        }
//
//    }
    
    fileprivate func addItemInBasket() {
        DispatchQueue.main.async(execute: {
            let order = Order()
            order.addItemToBasket(
                activity: self.vc!,
                point: self.vc!.current_point!,
                offer: self.vc!.current_offer!,
                delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
                    self.basketButton.setTitle(button_text, for: .normal)
                    
                    if button_text == setLocale(name: "INTO_BASKET") {
                        self.basketMinusButton.isHidden = true
                        self.basketPlusButton.isHidden = true
                        self.basketMinusButtonImage.isHidden = true
                        self.basketPlusButtonImage.isHidden = true
                    } else {
                        if !self.vc!.isEditingMode {
                            self.basketMinusButton.isHidden = false
                            self.basketPlusButton.isHidden = false
                            self.basketMinusButtonImage.isHidden = false
                            self.basketPlusButtonImage.isHidden = false
                        } else {
                            self.basketMinusButton.isHidden = true
                            self.basketPlusButton.isHidden = true
                            self.basketMinusButtonImage.isHidden = true
                            self.basketPlusButtonImage.isHidden = true
                            (self.vc!.parentVC as! BasketPageViewController).refreshBasket()
                            (self.vc!.parentVC as! BasketPageViewController).refreshPage()
                        }
                        
                    }
                    
                    if self.vc?.LIST.count ?? 0 >= self.vc?.sender_offer_index ?? 0 {
                        let indexPath = IndexPath(row: self.vc!.sender_offer_index!, section: 0)
                        
                        if self.vc!.parentVC is PointOneLevelViewController {
                            (self.vc!.parentVC as! PointOneLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                            (self.vc!.parentVC as! PointOneLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                            
                            (self.vc!.parentVC as! PointOneLevelViewController).refreshBasketLine()
                            
                            // Очищаем строку поиска
                            if self.vc!.current_offer!["has_variants"] as! Bool {
                                (self.vc!.parentVC as! PointOneLevelViewController).offer_name = ""
                            } else {
                                (self.vc!.parentVC as! PointOneLevelViewController).offer_name = ""
                            }
                        }
                        
                        if self.vc!.parentVC is PointTwoLevelViewController {
                            (self.vc!.parentVC as! PointTwoLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                            (self.vc!.parentVC as! PointTwoLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                            
                            (self.vc!.parentVC as! PointTwoLevelViewController).refreshBasketLine()
                            
                            // Очищаем строку поиска
                            if self.vc!.current_offer!["has_variants"] as! Bool {
                                (self.vc!.parentVC as! PointTwoLevelViewController).offer_name = ""
                            } else {
                                (self.vc!.parentVC as! PointTwoLevelViewController).offer_name = ""
                            }
                        }
                        
                        if self.vc!.parentVC is PointTwoLevelChildrenViewController {
                            (self.vc!.parentVC as! PointTwoLevelChildrenViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                            (self.vc!.parentVC as! PointTwoLevelChildrenViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                            
                            (self.vc!.parentVC as! PointTwoLevelChildrenViewController).refreshBasketLine()
                        }
                        
                        if self.vc!.isEditingMode {
                            self.vc!.dismiss(animated: true)
                        }
                        
                        self.basketFloatView.isHidden = true
                        self.basketButtonLeftConstraint.constant = 20
                        self.point_in_basket = order.pointInBasket(point_id: self.vc!.current_point!["id"] as! Int)
                        
                        
                        if self.point_in_basket {
                            self.basketFloatView.isHidden = false
                            self.basketButtonLeftConstraint.constant = 107
                        }
                    }
                }
        })
        
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetOfferInfoViewController) {
        
        DispatchQueue.main.async(execute: {
            self.field = field
            self.index = index
            self.vc = vc
            
            self.basketFloatButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.basketFloatButton.layer.borderWidth = 0.5
            
//            self.dublicateButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
//            self.dublicateButton.layer.borderWidth = 0.5
            
            let order = Order()
            let point_id = self.vc!.current_point!["id"] as! Int
            let offer_id = self.vc!.current_offer!["id"] as! Int
            
            let price = String(format: "%g", self.vc!.current_offer!["price"] as! Double)
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            
            if self.vc!.isEditingMode {
                let txt = setLocale(name: "CLOSE_IT") + " | " + price + " " + symbol
                DispatchQueue.main.async(execute: {
                    self.basketButton.setTitle(txt, for: .normal)
                    self.basketMinusButton.isHidden = true
                    self.basketPlusButton.isHidden = true
                    self.basketMinusButtonImage.isHidden = true
                    self.basketPlusButtonImage.isHidden = true
                })
                
                self.basketFloatView.isHidden = true
                self.basketButtonLeftConstraint.constant = 20
                self.point_in_basket = order.pointInBasket(point_id: self.vc!.current_point!["id"] as! Int)
                
                return
            }
            
            let count = order.checkOfferInPoint(point_id: point_id, offer_id: offer_id)
            if count > 0 && (self.vc!.current_offer!["variants_type"] as? String != "combo") {
                
                let txt = String(count) + " | " + price + " " + symbol
                
                DispatchQueue.main.async(execute: {
                    self.basketButton.setTitle(txt, for: .normal)
                    self.basketMinusButton.isHidden = false
                    self.basketPlusButton.isHidden = false
                    self.basketMinusButtonImage.isHidden = false
                    self.basketPlusButtonImage.isHidden = false
                })
            } else {
                DispatchQueue.main.async(execute: {
                    self.basketButton.setTitle(setLocale(name: "INTO_BASKET"), for: .normal)
                    self.basketMinusButton.isHidden = true
                    self.basketPlusButton.isHidden = true
                    self.basketMinusButtonImage.isHidden = true
                    self.basketPlusButtonImage.isHidden = true
                })
            }
            
            self.basketFloatView.isHidden = true
            self.basketButtonLeftConstraint.constant = 20
            self.point_in_basket = order.pointInBasket(point_id: self.vc!.current_point!["id"] as! Int)
            
            
            
            if self.point_in_basket && (self.vc!.current_offer!["variants_type"] as? String != "combo") {
                self.basketFloatView.isHidden = false
                self.basketButtonLeftConstraint.constant = 107
            }
        })
    }
    
    var selected_property_ids = [Int]()
    
    var point_in_basket = false
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BottomSheetOfferInfoViewController?
}

class BottomSheetOfferInfoViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetOfferInfoVC"
    
    var IS_SHOWN = false
    
    
    var isEditingMode: Bool = false
    var DELIVERY_PICKUP_METHOD: String = "delivery"
    
    var parentVC: UIViewController?
    var sender_offer_index: Int?
    var current_point: [String: Any]?
    var current_offer: [String: Any]?
    
    var randomIdentityForCombo = Int.random(in: 1...9999999999)
    var selected_property_ids = [Int]()
    
    @IBOutlet weak var backView: UIView!
    
    @IBAction func backButton(_ sender: UIButton) {
        DispatchQueue.main.async {
            let indexPath = IndexPath(row: self.sender_offer_index!, section: 0)
            if self.parentVC is PointOneLevelViewController {
                if (self.parentVC as! PointOneLevelViewController).can_refresh == false {
                    return
                }
                (self.parentVC as! PointOneLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.parentVC as! PointOneLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.parentVC as! PointOneLevelViewController).refreshBasketLine()
            }
            
            if self.parentVC is PointTwoLevelViewController {
                if (self.parentVC as! PointTwoLevelViewController).can_refresh == false {
                    return
                }
                (self.parentVC as! PointTwoLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.parentVC as! PointTwoLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.parentVC as! PointTwoLevelViewController).refreshBasketLine()
            }
            
            if self.parentVC is PointTwoLevelChildrenViewController {
                if (self.parentVC as! PointTwoLevelChildrenViewController).can_refresh == false {
                    return
                }
                (self.parentVC as! PointTwoLevelChildrenViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.parentVC as! PointTwoLevelChildrenViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.parentVC as! PointTwoLevelChildrenViewController).refreshBasketLine()
            }
            
            self.performSegueToReturnBack()
        }
    }
    
    @IBAction func shareLinkButton(_ sender: UIButton) {
        if let current_offer = self.current_offer, let shareLink = current_offer["share_link"] as? String {
            let items = [shareLink]
            let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
            self.present(activity, animated: true, completion: nil)
        }
    }
    @IBOutlet weak var shareLinkButton: UIButton!
    
    var open_basket_float = false
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()
        
        self.table_view.contentInset = .zero
        self.table_view.contentOffset = .zero
        self.table_view.contentInsetAdjustmentBehavior = .never
        
        if #available(iOS 15.0, *) {
            self.table_view.sectionHeaderTopPadding = 0
        }
        
        
        // BROADCAST
        self.registerBroadcast()
        self.table_view.register(BottomSheetOfferKBJUCell.self, forCellReuseIdentifier: "kbju_cell")
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
           
            
            // AppMetrica - Отправка показа товара
            let point_param = self.current_point!
            let offer_param = self.current_offer!
            let order_param = [String: Any]()
            GloVar.shared.sendAppMetrica(
                activity: self,
                event_name: "Show offer",
                point: point_param,
                offer: offer_param,
                order: order_param
            )
            // Facebook - Отправка показа товара
            GloVar.shared.sendFacebook(
                activity: self,
                event_name: "Show offer",
                point: point_param,
                offer: offer_param,
                order: order_param
            )
           
            
            self.getOffer()
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                if self.parentVC is PointOneLevelViewController {
                    (self.parentVC as! PointOneLevelViewController).backFunction()
                } else if self.parentVC is PointTwoLevelChildrenViewController {
                    (self.parentVC as! PointTwoLevelChildrenViewController).backFunction()
                } else if self.parentVC is PointTwoLevelViewController {
                    (self.parentVC as! PointTwoLevelViewController).backFunction()
                }
                self.parentVC = nil
            })
            return
        }
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        if open_basket_float {
            self.open_basket_float = false
            
            let indexPath = IndexPath(row: self.sender_offer_index!, section: 0)
            if self.parentVC is PointOneLevelViewController {
                (self.parentVC as! PointOneLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.parentVC as! PointOneLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.parentVC as! PointOneLevelViewController).refreshBasketLine()
            }
            
            if self.parentVC is PointTwoLevelViewController {
                (self.parentVC as! PointTwoLevelViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.parentVC as! PointTwoLevelViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.parentVC as! PointTwoLevelViewController).refreshBasketLine()
            }
            
            if self.parentVC is PointTwoLevelChildrenViewController {
                (self.parentVC as! PointTwoLevelChildrenViewController).table_view.reloadRows(at: [indexPath], with: .fade)
                (self.parentVC as! PointTwoLevelChildrenViewController).table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                
                (self.parentVC as! PointTwoLevelChildrenViewController).refreshBasketLine()
            }
            
            self.performSegueToReturnBack()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        //self.parentVC = nil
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    
    func getOffer() {
        let offer = Offer()
        var params = [String: Any]()
        params["method"] = self.DELIVERY_PICKUP_METHOD
        offer.getOfferItemFromServer(
            activity: self,
            offer_id: String(self.current_offer!["id"] as! Int),
            params: params,
            success: { offer_data in
                self.current_offer = offer_data
                self.showOfferInfo()
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func showOfferInfo() {
        self.LIST = Array<[String: Any]>()
        
        // Картинка
        let image_item = [
            "cell": "image_cell",
            "height": CGFloat(0),
        ] as [String : Any]
        self.LIST.append(image_item)
        
        // Наименование
        var txt = ""
        if self.current_offer!["unit"] is NSNull {
            txt = ""
        } else {
            let quantity = String(format: "%g", self.current_offer!["quantity"] as! Double)
            let unit = self.current_offer!["unit"] as! String
            txt = quantity + " " + unit
        }
        let name_item = [
            "cell": "name_cell",
            "height": CGFloat(0),
            "text": self.current_offer!["name"] as! String,
            "desc": txt
        ] as [String : Any]
        self.LIST.append(name_item)
        
        // Описание
        let desc_cell = [
            "cell": "desc_cell",
            "height": CGFloat(0),
            "text": setLocale(name: "DESCRIPTION"),
            "desc": self.current_offer!["description"] as! String
        ] as [String : Any]
        self.LIST.append(desc_cell)
        
        // KBJU
        if let show_nutrient = self.current_offer!["show_nutrient"] as? Bool,
           show_nutrient {
            let kbju_cell = [
                "cell": "kbju_cell",
                "calories": self.current_offer!["calories"] as? Double ?? 0.0,
                "proteins": self.current_offer!["proteins"] as? Double ?? 0.0,
                "fats": self.current_offer!["fats"] as? Double ?? 0.0,
                "carbs": self.current_offer!["carbs"] as? Double ?? 0.0,
                "height": CGFloat(117)
            ] as! [String: Any]
            self.LIST.append(kbju_cell)
        }
        
        // Комбо
        if let variants_type = self.current_offer!["variants_type"] as? String, variants_type == "combo" {
            
            if !isEditingMode {
                self.current_offer!["randomIdentityForCombo"] = randomIdentityForCombo
            }
            //} else {
            //self.current_offer!["isEditingMode"] = true
            //}
            
            let properties = self.current_offer!["properties"] as! [[String: Any]]
            
            self.current_offer!["randomIdentityForCombo"] = randomIdentityForCombo
            
            for propertyIndex in 0..<properties.count {
                let name_item = [
                    "cell": "combo_select_cell",
                    "height": CGFloat(0),
                    "offer": self.current_offer!,
                    "properties": properties[propertyIndex],
                    "propertyIndex": propertyIndex
                ] as [String : Any]
                self.LIST.append(name_item)
            }
        }
        // Кнопка
        let button_item = [
            "cell": "button_cell",
            "height": CGFloat(0),
        ] as [String : Any]
        self.LIST.append(button_item)
        
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
    }
    
    func getOfferItemPrice(property_ids: [Int], offer_id: Int, completion: @escaping (String) -> Void) {
        let offer = Offer()
        var params = [String: Any]()
        params["property_ids"] = property_ids
        params["method"] = self.DELIVERY_PICKUP_METHOD
        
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
            (cell as! BottomSheetOfferInfoImageCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "name_cell":
            (cell as! BottomSheetOfferInfoNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "desc_cell":
            (cell as! BottomSheetOfferInfoDescCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "button_cell":
            (cell as! BottomSheetOfferInfoButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "combo_select_cell":
            (cell as! BottomSheetOfferInfoComboSelectCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "kbju_cell":
            (cell as! BottomSheetOfferKBJUCell).configure(field: row)
        default:
            break
        }
        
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

class BottomSheetOfferKBJUCell: UITableViewCell {
    
    private weak var kbjuTitleLabel: UILabel!
    
    private var kbjuStackView: UIStackView!
    private weak var kcalLabel: UILabel!
    private weak var proteintsLabel: UILabel!
    private weak var fatsLabel: UILabel!
    private weak var carbohyDreatesLabel: UILabel!
    private weak var kbjuDescLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .appColorWhite
        makeKBJUTitleLabel()
        makekbjuLabels()
        makekbjuDesc()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(field: [String: Any]) {
        let calories = field["calories"] as? Double ?? 0.0
        let proteins = field["proteins"] as? Double ?? 0.0
        let fats = field["fats"] as? Double ?? 0.0
        let carbs = field["carbs"] as? Double ?? 0.0
        

        self.kcalLabel.attributedText = createAttributedText(title: setLocale(name: "KCAL"), value: calories)
        self.proteintsLabel.attributedText = createAttributedText(title: setLocale(name: "PROTEINS"), value: proteins)
        self.fatsLabel.attributedText = createAttributedText(title: setLocale(name: "FATS"), value: fats)
        self.carbohyDreatesLabel.attributedText = createAttributedText(title: setLocale(name: "CARBOHYDRATES"), value: carbs)
    }
    
    private func createAttributedText(title: String, value: Double) -> NSMutableAttributedString {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Rubik-Medium", size: 14)!,
            .foregroundColor: UIColor.appColorTextDark,
            .paragraphStyle: paragraphStyle
        ]
        
       
        let valueAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Rubik-Regular", size: 14)!,
            .foregroundColor: UIColor.appColorTextDark,
            .paragraphStyle: paragraphStyle
        ]
        
        let attributedText = NSMutableAttributedString(string: "\(value)\n", attributes: valueAttributes)
        let titleAttributedString = NSAttributedString(string: title, attributes: titleAttributes)
        
        attributedText.append(titleAttributedString)
        
        return attributedText
    }
    
    private func makeKBJUTitleLabel() {
        let kbjuTitleLabel = UILabel()
        kbjuTitleLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        kbjuTitleLabel.textColor = UIColor.appColorTextDark
        kbjuTitleLabel.text = setLocale(name: "KBJU")
        kbjuTitleLabel.textAlignment = .left
        
        contentView.addSubview(kbjuTitleLabel)
        kbjuTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.kbjuTitleLabel = kbjuTitleLabel
    }
    
    private func makekbjuLabels() {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .fill
        stackView.alignment = .leading
        
        let kcalLabel = UILabel()
        kcalLabel.font = UIFont.init(name: "Rubik-Medium", size: 17)
        kcalLabel.textColor = UIColor.appColorBlack
        kcalLabel.text = setLocale(name: "KCAL")
        kcalLabel.textAlignment = .center
        kcalLabel.numberOfLines = 0
        stackView.addArrangedSubview(kcalLabel)
        
        
        self.kcalLabel = kcalLabel
        
        let proteintsLabel = UILabel()
        proteintsLabel.font = UIFont.init(name: "Rubik-Medium", size: 17)
        proteintsLabel.textColor = UIColor.appColorBlack
        proteintsLabel.text = setLocale(name: "PROTEINS")
        proteintsLabel.textAlignment = .center
        proteintsLabel.numberOfLines = 0
        stackView.addArrangedSubview(proteintsLabel)
        
        self.proteintsLabel = proteintsLabel
        
        let fatsLabel = UILabel()
        fatsLabel.font = UIFont.init(name: "Rubik-Medium", size: 17)
        fatsLabel.textColor = UIColor.appColorBlack
        fatsLabel.text = setLocale(name: "FATS")
        fatsLabel.textAlignment = .center
        fatsLabel.numberOfLines = 0
        stackView.addArrangedSubview(fatsLabel)
        
        self.fatsLabel = fatsLabel
        
        let carbohyDreatesLabel = UILabel()
        carbohyDreatesLabel.font = UIFont.init(name: "Rubik-Medium", size: 17)
        carbohyDreatesLabel.textColor = UIColor.appColorBlack
        carbohyDreatesLabel.text = setLocale(name: "CARBOHYDRATES")
        carbohyDreatesLabel.textAlignment = .center
        carbohyDreatesLabel.numberOfLines = 0
        stackView.addArrangedSubview(carbohyDreatesLabel)
        
        self.carbohyDreatesLabel = carbohyDreatesLabel
        
        contentView.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            if let kbjuTitleLabel = kbjuTitleLabel {
                make.top.equalTo(kbjuTitleLabel.snp.bottom).offset(8)
            }
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(36)
        }
        
        self.kbjuStackView = stackView
    }
    
    
    private func makekbjuDesc() {
        let kbjuDescLabel = UILabel()
        kbjuDescLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        kbjuDescLabel.textColor = UIColor.appColorTextMiddle
        kbjuDescLabel.text = setLocale(name: "KBJU_PUBLIC")
        kbjuDescLabel.textAlignment = .left
        kbjuDescLabel.numberOfLines = 0
        
        contentView.addSubview(kbjuDescLabel)
        kbjuDescLabel.snp.makeConstraints { make in
            make.top.equalTo(kbjuStackView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().offset(-12)
        }
        
        self.kbjuDescLabel = kbjuDescLabel
    }
    
    
}

