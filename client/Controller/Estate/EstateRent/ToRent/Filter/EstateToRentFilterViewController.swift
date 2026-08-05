//
//  EstateToRentFilterViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 27.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class EstateToRentFilterDictionaryCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var openDictionaryButton: MKButton!
    @IBAction func openDictionaryButton_Click(_ sender: Any) {
        GloVar.shared.delay(openDictionaryButton.rippleDuration) {
            switch self.field!["key"] as! String {
            case "city":
                
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentFilterSearchCityVC") as! EstateToRentFilterSearchCityViewController
                    vc.parentVC = self.vc!
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                
                break
            default:
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
        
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
    weak var vc: EstateToRentFilterViewController?
}

class EstateToRentFilterRadioCell_CollectionItemCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var collectionItemButton: MKButton!
    @IBAction func collectionItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(collectionItemButton.rippleDuration) {
            if self.disabled! {
                return
            }
            
            if self.vc!.filters.count > 0 {
                for i in 0...self.vc!.filters.count - 1 {
                    if self.vc!.filters[i]["key"] as? String == self.key_text {
                        self.vc!.filters[i]["value"] = self.field!["id"]
                        GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.vc!.filters)!)
                        
                        DispatchQueue.main.async(execute: {
                            self.vc!.refreshFilter()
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
        vc: EstateToRentFilterViewController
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
    weak var vc: EstateToRentFilterViewController?
}
class EstateToRentFilterRadioCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {

    @IBOutlet weak var headerLabel: UILabel!

    @IBOutlet weak var collectionView: DynamicHeightCollectionView!
    @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
 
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
    weak var vc: EstateToRentFilterViewController?
    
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
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! EstateToRentFilterRadioCell_CollectionItemCell
        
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

class EstateToRentFilterRangeCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var symbolLabel: UILabel!
    
    @IBOutlet weak var openBottomSheetRangeButton: MKButton!
    @IBAction func openBottomSheetRangeButton_Click(_ sender: Any) {
        GloVar.shared.delay(openBottomSheetRangeButton.rippleDuration) {
            self.vc!.openBottomSheetRange(field: self.field!)
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
        })

        // Значение
        let range_symbol = self.field!["symbol"] is NSNull || self.field!["symbol"] == nil ? "" : self.field!["symbol"] as! String
        var range_value = ""
        
        if self.field!["from"] is NSNull {
            
        } else {
            let range_from = self.field!["from"] as! Int
            range_value = range_value + setEstateLocale(name: "RENT_FROM") + " " + String(range_from) + " "
        }
        
        if self.field!["to"] is NSNull {
            
        } else {
            let range_to = self.field!["to"] as! Int
            range_value = range_value + setEstateLocale(name: "RENT_TO") + " " + String(range_to) + " "
        }
        
        DispatchQueue.main.async(execute: {
            self.valueLabel.text = range_value
            self.symbolLabel.text = range_symbol
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentFilterViewController?
}

class EstateToRentFilterRangePlusCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var symbolLabel: UILabel!
    
    @IBOutlet weak var openBottomSheetRangePlusButton: MKButton!
    @IBAction func openBottomSheetRangePlusButton_Click(_ sender: Any) {
        GloVar.shared.delay(openBottomSheetRangePlusButton.rippleDuration) {
            self.vc!.openBottomSheetRangePlus(field: self.field!)
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
        })

        // Значение
        let range_symbol = self.field!["symbol"] is NSNull || self.field!["symbol"] == nil ? "" : self.field!["symbol"] as! String
        var range_plus_value = ""
        
        if self.field!["from"] is NSNull {
            
        } else {
            let range_from = self.field!["from"] as! Int
            range_plus_value = range_plus_value + setEstateLocale(name: "RENT_FROM") + " " + String(range_from) + " "
        }
        
        if self.field!["to"] is NSNull {
            
        } else {
            let range_to = self.field!["to"] as! Int
            range_plus_value = range_plus_value + setEstateLocale(name: "RENT_TO") + " " + String(range_to) + " "
        }
        
        // Не первый не последний
        var non_first = ""
        if self.field!["non_first"] is NSNull {
            
        } else {
            if self.field!["non_first"] as! Bool {
                non_first = setEstateLocale(name: "NOT_FIRST")
            }
        }
        var non_last = ""
        if self.field!["non_last"] is NSNull {
            
        } else {
            if self.field!["non_last"] as! Bool {
                non_last = setEstateLocale(name: "NOT_LAST")
            }
        }
        var first_last = ""
        if non_first != "" {
            first_last = non_first
        }
        if non_last != "" {
            if non_first != "" {
                first_last = first_last + ", " + non_last
            } else {
                first_last = non_last
            }
        }
        if first_last != "" {
            if range_plus_value == "" {
                range_plus_value = first_last
            } else {
                range_plus_value = first_last + ", " + range_plus_value
            }
        }
        
        DispatchQueue.main.async(execute: {
            self.valueLabel.text = range_plus_value
            self.symbolLabel.text = range_symbol
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentFilterViewController?
}

class EstateToRentFilterCounterCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var plusButton: MKButton!
    @IBAction func plusButton_Click(_ sender: Any) {
        GloVar.shared.delay(plusButton.rippleDuration) {
            if self.vc!.filters.count > 0 {
                for i in 0...self.vc!.filters.count - 1 {
                    if self.vc!.filters[i]["key"] as! String == self.field!["key"] as! String {
                        
                        var value = 0
                        if self.field!["value"] is NSNull {
                            value = 1
                        } else {
                            if self.field!["value"] as! Int > 0 {
                                value = self.field!["value"] as! Int + 1
                            }
                        }
                        self.vc!.filters[i]["value"] = value
                        GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.vc!.filters)!)
                        self.vc!.refreshFilter()
                    }
                }
            }
        }
    }
    
    @IBOutlet weak var minusButton: MKButton!
    @IBAction func minusButton_Click(_ sender: Any) {
        GloVar.shared.delay(minusButton.rippleDuration) {
            if self.vc!.filters.count > 0 {
                for i in 0...self.vc!.filters.count - 1 {
                    if self.vc!.filters[i]["key"] as! String == self.field!["key"] as! String {
                        
                        var value = 0
                        if self.field!["value"] is NSNull {
                            
                        } else {
                            if self.field!["value"] as! Int > 0 {
                                value = self.field!["value"] as! Int - 1
                            }
                        }
                        self.vc!.filters[i]["value"] = value
                        GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.vc!.filters)!)
                        self.vc!.refreshFilter()
                    }
                }
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
        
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
    weak var vc: EstateToRentFilterViewController?
}

class EstateToRentFilterListGroupCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
        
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
    weak var vc: EstateToRentFilterViewController?
}

class EstateToRentFilterSwitchCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.iconImageView.cancelLoadingImage()
    }

    @IBOutlet weak var iconImageView: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueSwitch: UISwitch!

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentFilterViewController) {
        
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
        
        if self.vc!.filters.count > 0 {
            for i in 0...self.vc!.filters.count - 1 {
                if self.vc!.filters[i]["key"] as! String == self.field!["key"] as! String {
                    var value = self.vc!.filters[i]["value"] is NSNull ? Array<Int>() : self.vc!.filters[i]["value"] as! Array<Int>
                    
                    if sender.isOn {
                        var selected = false
                        if value.count > 0 {
                            for j in 0...value.count - 1 {
                                if value[j] == self.field!["id"] as! Int {
                                    selected = true
                                    break
                                }
                            }
                        }
                        if selected == false {
                            value.append(self.field!["id"] as! Int)
                        }
                    } else {
                        for j in 0...value.count - 1 {
                            if value[j] == self.field!["id"] as! Int {
                                value.remove(at: j)
                                break
                            }
                        }
                    }
                    self.vc!.filters[i]["value"] = value
                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.vc!.filters)!)
                    self.vc!.refreshFilter()
                    self.vc!.can_refresh = true
                    break
                }
            }
        }
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentFilterViewController?
}

class EstateToRentFilterViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentFilterVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateToRentPageViewController?
    var filtersChanged = false
    
    var filters = Array<[String: Any]>()
    var filters_short = Array<[String: Any]>()
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var resetFilterLabel: UILabel!
    
    var can_refresh = true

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
        
        self.refreshFilter()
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
        if !filtersChanged {
            self.parentVC?.can_refresh = false
        } else {
            self.parentVC?.can_refresh = true
        }
        self.performSegueToReturnBack()
    }

    @IBOutlet weak var resetFilterButton: MKButton!
    @IBAction func resetFilterButton_Click(_ sender: Any) {
        GloVar.shared.delay(resetFilterButton.rippleDuration) {
            GloVar.shared.estate_filter_selected_city_id = nil
            self.filters = Array<[String: Any]>()
            GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: "[]")
            self.filters_short = Array<[String: Any]>()
            GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: "[]")
            self.filtersChanged = true
            self.refreshFilter()
        }
    }

    @IBOutlet weak var findResultButton: MKButton!
    @IBAction func findResultButton_Click(_ sender: Any) {
        self.filtersChanged = true
        GloVar.shared.delay(findResultButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func openBottomSheetRange(field: [String: Any]) {
        
        GloVar.shared.current_bottom_sheet_height = 370
        
        DispatchQueue.main.async(execute: {
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetFilterRangeVC") as! EstateBottomSheetFilterRangeViewController
            smallVC.parentVC = self
            smallVC.field = field
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
    }
    
    func openBottomSheetRangePlus(field: [String: Any]) {
        
        GloVar.shared.current_bottom_sheet_height = 500
        
        DispatchQueue.main.async(execute: {
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetFilterRangePlusVC") as! EstateBottomSheetFilterRangePlusViewController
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
            self.headerLabel.text = setEstateLocale(name: "FILTER")
            self.resetFilterLabel.text = setEstateLocale(name: "RESET")
        })
    }
    
    func refreshFilter() {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false
        
        self.LIST = Array<[String: Any]>()
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })

        var json_request = [String: Any]()
        json_request["page_size"] = TO_RENT_LIST_CNT
        json_request["page"] = 1
        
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
        
        if self.filters.count > 0 {
            for i in 0...self.filters.count - 1 {
                switch self.filters[i]["type"] as! String {
                case "dictionary":
                    var dictionary_value: Int?
                    if self.filters[i]["id"] is NSNull {
                        dictionary_value = nil
                    } else {
                        dictionary_value = self.filters[i]["id"] as? Int
                    }
                    if dictionary_value != nil {
                        let key = self.filters[i]["key"] as! String
                        json_request[key + "_id"] = dictionary_value
                    }
                    
                    break
                case "radio":
                    var radio_value: Int?
                    if self.filters[i]["value"] is NSNull {
                        radio_value = nil
                    } else {
                        radio_value = self.filters[i]["value"] as? Int
                    }
                    if radio_value != nil {
                        json_request[self.filters[i]["key"] as! String] = radio_value
                    }
                    
                    break
                case "range":
                    var range_from: Int?
                    var range_to: Int?
                    if self.filters[i].keys.contains("from") {
                        if self.filters[i]["from"] is NSNull {
                            range_from = nil
                        } else {
                            range_from = self.filters[i]["from"] as? Int
                        }
                    }
                    if self.filters[i].keys.contains("to") {
                        if self.filters[i]["to"] is NSNull {
                            range_to = nil
                        } else {
                            range_to = self.filters[i]["to"] as? Int
                        }
                    }
                    var range_value = [String: Any]()
                    if range_from != nil {
                        range_value["from"] = range_from
                    }
                    if range_to != nil {
                        range_value["to"] = range_to
                    }
                    json_request[self.filters[i]["key"] as! String] = range_value
                    
                    break
                case "range_plus":
                    var range_plus_from: Int?
                    var range_plus_to: Int?
                    var range_plus_first: Bool?
                    var range_plus_last: Bool?
                    if self.filters[i].keys.contains("from") {
                        if self.filters[i]["from"] is NSNull {
                            range_plus_from = nil
                        } else {
                            range_plus_from = self.filters[i]["from"] as? Int
                        }
                    }
                    if self.filters[i].keys.contains("to") {
                        if self.filters[i]["to"] is NSNull {
                            range_plus_to = nil
                        } else {
                            range_plus_to = filters[i]["to"] as? Int
                        }
                    }
                    
                    // Дополнительно (первый и последний этаж)
                    if self.filters[i].keys.contains("non_first") {
                        if self.filters[i]["non_first"] is NSNull {
                            range_plus_first = nil
                        } else {
                            range_plus_first = self.filters[i]["non_first"] as? Bool
                        }
                    }
                    if self.filters[i].keys.contains("non_last") {
                        if self.filters[i]["non_last"] is NSNull {
                            range_plus_last = nil
                        } else {
                            range_plus_last = self.filters[i]["non_last"] as? Bool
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
                    json_request[self.filters[i]["key"] as! String] = range_plus_value
                    
                    break
                case "counter":
                    var counter_value = 0
                    if (
                        self.filters[i]["value"] is Int &&
                        self.filters[i]["value"] as! Int != 0
                    ) {
                        counter_value = self.filters[i]["value"] as! Int
                    }
                    if counter_value > 0 {
                        json_request[self.filters[i]["key"] as! String] = counter_value
                    }
                    break
                case "list_group":
                    if self.filters[i]["value"] is NSNull {
                        
                    } else {
                        let value = self.filters[i]["value"] as! Array<Int>
                        json_request[self.filters[i]["key"] as! String] = value
                    }
                    break
                default:
                    break
                }
            }
        }
        
        let estate = Estate()
        estate.getToRentListFromServer(
            activity: self,
            params: json_request,
            success: { estate_data in
                DispatchQueue.main.async(execute: {
                    
                    self.filters = estate_data["filters"] as! Array<[String: Any]>
                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.filters)!)
                    self.filters_short = estate_data["filters_short"] as! Array<[String: Any]>
                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: array_to_json_str(from: self.filters_short)!)
                    
                    if self.filters.count > 0 {
                        for i in 0...self.filters.count - 1 {
                            var item = self.filters[i]
                            let filter_item = item["type"] as! String
                            switch filter_item {
                            case "dictionary":
                                
                                item["cell"] = "dictionary_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                                
                                break
                            case "radio":
                                
                                item["cell"] = "radio_cell"
                                item["height"] = CGFloat(0)
                                self.LIST.append(item)
                                
                                break
                            case "range":
                                
                                if item["disabled"] as! Bool == false {
                                    item["cell"] = "range_cell"
                                    item["height"] = CGFloat(0)
                                    self.LIST.append(item)
                                }
                                
                                break
                            case "range_plus":
                                
                                if item["disabled"] as! Bool == false {
                                    item["cell"] = "range_plus_cell"
                                    item["height"] = CGFloat(0)
                                    self.LIST.append(item)
                                }
                                
                                break
                            case "counter":
                                
                                if item["disabled"] as! Bool == false {
                                    item["cell"] = "counter_cell"
                                    item["height"] = CGFloat(0)
                                    self.LIST.append(item)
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
                            default:
                                break
                            }
                        }
                    }
                    
                    ProgressHUD.dismiss()
                    DispatchQueue.main.async(execute: {
                        
                        // Количество записей
                        var total_count_text = setEstateLocale(name: "NUMBER_OF_ADS_FOUND")
                        total_count_text = total_count_text.replacingOccurrences(of: "{number}", with: String(estate_data["total_count"] as! Int))
                        self.findResultButton.setTitle(total_count_text, for: .normal)

                        self.table_view.reloadData()
                        self.can_refresh = true
                    })
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                })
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
        case "dictionary_cell":
            (cell as! EstateToRentFilterDictionaryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "radio_cell":
            (cell as! EstateToRentFilterRadioCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "range_cell":
            (cell as! EstateToRentFilterRangeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "range_plus_cell":
            (cell as! EstateToRentFilterRangePlusCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "counter_cell":
            (cell as! EstateToRentFilterCounterCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "list_group_cell":
            (cell as! EstateToRentFilterListGroupCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "switch_cell":
            (cell as! EstateToRentFilterSwitchCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension EstateToRentFilterViewController: BonsaiControllerDelegate {
    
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


