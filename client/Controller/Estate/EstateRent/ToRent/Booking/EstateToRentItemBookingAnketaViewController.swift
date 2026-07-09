//
//  EstateToRentItemBookingAnketaViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD 
import BonsaiController

class EstateToRentItemBookingAnketaEstateCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.photoImageView.cancelLoadingImage()
    }

    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: DownloadableImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var propertiesLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {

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
            
            // Цена
            self.priceLabel.text = self.field!["price_label"] as? String
            
            // Свойства
            let dot = " \u{25CF} "
            var properties = ""
            let properties_object = self.field!["properties"] as! [String: Any]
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
            self.propertiesLabel.text = properties
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaGroupCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaInfoTimeCell: UITableViewCell {
    @IBOutlet weak var fullNameArrivalLabel: UILabel!
    @IBOutlet weak var fullValueArrivalLabel: UILabel!
    @IBOutlet weak var fullNameDepartureLabel: UILabel!
    @IBOutlet weak var fullValueDepartureLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        let time_info_items = self.field!["items"] as! Array<[String: Any]>
        if time_info_items.count > 0 {
            for i in 0...time_info_items.count - 1 {
                switch time_info_items[i]["key"] as! String {
                case "guest_time_from":
                    DispatchQueue.main.async(execute: {
                        // Заезд
                        self.fullNameArrivalLabel.text = time_info_items[i]["name"] as? String
                        self.fullValueArrivalLabel.text = time_info_items[i]["value"] is NSNull ? setEstateLocale(name: "ANY") : time_info_items[i]["value"] as? String
                    })
                    break
                case "guest_time_to":
                    DispatchQueue.main.async(execute: {
                        // Отъезд
                        self.fullNameDepartureLabel.text = time_info_items[i]["name"] as? String
                        self.fullValueDepartureLabel.text = time_info_items[i]["value"] is NSNull ? setEstateLocale(name: "ANY") : time_info_items[i]["value"] as? String
                    })
                    break
                default:
                    break
                }
            }
        }
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaCalendarCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var changeLabel: UILabel!
    
    @IBOutlet weak var openCalendarButton: MKButton!
    @IBAction func openCalendarButton_Click(_ sender: Any) {
        GloVar.shared.delay(openCalendarButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentItemCalendarVC") as? EstateToRentItemCalendarViewController
                vc!.parentVC = self.vc!
                vc!.item_id = self.field!["id"] as? Int
                vc!.rent_type = self.vc!.rent_type
                vc!.booking_dates = self.vc!.blocked_dates
                vc!.blocked_dates = self.vc!.blocked_dates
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
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            
            var calendar_value = setEstateLocale(name: "SELECT_DATE")
            let value_array = self.field!["value"] as! Array<String>
            if value_array.count > 0 {
                if value_array.count == 1 {
                    calendar_value = value_array[0]
                } else {
                    calendar_value = value_array[0] + " - " + value_array[value_array.count - 1]
                }
            }
            self.valueLabel.text = calendar_value
            
            self.changeLabel.text = setEstateLocale(name: "TO_CHANGE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaTimeCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var changeLabel: UILabel!
    
    @IBOutlet weak var openTimeButton: MKButton!
    @IBAction func openTimeButton_Click(_ sender: Any) {
        GloVar.shared.delay(openTimeButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                var guest_time_from = ""
                if self.vc!.anketa!.count > 0 {
                    for i in 0...self.vc!.anketa!.count - 1 {
                        if (
                            self.vc!.anketa![i]["type"] as! String == "estate" &&
                            self.vc!.anketa![i]["key"] as! String == "estate"
                        ) {
                            guest_time_from = self.vc!.anketa![i]["guest_time_from"] is NSNull ? "" : self.vc!.anketa![i]["guest_time_from"] as! String
                            break
                        }
                    }
                }
                
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateToRentItemTimeVC") as? EstateToRentItemTimeViewController
                vc!.parentVC = self.vc!
                vc!.item_id = self.field!["id"] as? Int
                vc!.guest_time_from = guest_time_from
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
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            
            let time_value = self.field!["value"] is NSNull ? setEstateLocale(name: "ANY") : self.field!["value"] as! String
            self.valueLabel.text = time_value
            
            self.changeLabel.text = setEstateLocale(name: "TO_CHANGE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaGuestCountCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var changeLabel: UILabel!
    
    @IBOutlet weak var openGuestCountButton: MKButton!
    @IBAction func openGuestCountButton_Click(_ sender: Any) {
        GloVar.shared.delay(openGuestCountButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.vc!.view.endEditing(true)
                
                GloVar.shared.current_bottom_sheet_height = 250
                
                DispatchQueue.main.async(execute: {
                    let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetToRentBookingGuestCountVC") as! EstateBottomSheetToRentBookingGuestCountViewController
                    smallVC.parentVC = self.vc!
                    smallVC.field = self.field!
                    smallVC.transitioningDelegate = self.vc!
                    smallVC.modalPresentationStyle = .custom
                    self.vc!.present(smallVC, animated: true, completion: nil)
                })
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            
            let guest_count_value = self.field!["value"] is NSNull ? "0" : self.field!["value"] as! String
            self.valueLabel.text = guest_count_value
            
            self.changeLabel.text = setEstateLocale(name: "TO_CHANGE")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaBooleanCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueSwitch: UISwitch!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
            
            // Переключатель
            self.valueSwitch.addTarget(self, action: #selector(self.switchStateDidChange(_:)), for: .valueChanged)
            let value = self.field!["value"] is NSNull ? false : self.field!["value"] as! Bool
            self.valueSwitch.isOn = value
        })
    }
    
    @objc func switchStateDidChange(_ sender: UISwitch!) {
        self.vc!.anketa![self.field!["anketa_index"] as! Int]["value"] = sender.isOn
        if self.vc!.flagImage != nil {
            self.vc!.changeFlag(country: self.vc!.phone_country!, resign: self.vc!.phone_mask_delegated, clear: true)
        }
        self.vc!.clearBooleanItems()
        self.vc!.buildPrepareRequest()
        self.vc!.refreshAnketa()
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaStringCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {

    }
    @IBAction func textField_Focus(_ sender: Any) {
        
    }
    @IBAction func textField_Unfocus(_ sender: Any) {
        let i = self.field!["anketa_index"] as! Int
        let j = self.field!["boolean_items"] as! Int
        var boolean_items = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
        boolean_items[j]["value"] = self.textField.text
        self.vc!.anketa![i]["items"] = boolean_items
        self.vc!.buildPrepareRequest()
        self.vc!.refreshAnketa()
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: self.field!["keyboard"] as! UIKeyboardType, capitalize: self.field!["capitalize"] as! Bool)
            
            self.headerLabel.text = self.field!["label"] as? String
            
            self.textField.text = self.field!["text"] as? String
            self.textField.attributedPlaceholder = NSAttributedString(string: self.field!["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            self.textField.rightView = paddingView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaPhoneCell: UITableViewCell {
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var flagButton: MKButton!
    @IBAction func flagButton_Click(_ sender: Any) {
        GloVar.shared.delay(flagButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.vc!.view.endEditing(true)
                
                let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetPhoneCountryListVC") as! EstateBottomSheetPhoneCountryListViewController
                smallVC.parentVC = self.vc!
                smallVC.phone_country_list = self.vc!.phone_country_list
                smallVC.phone_country = self.vc!.phone_country
                smallVC.transitioningDelegate = self.vc!
                smallVC.modalPresentationStyle = .custom
                self.vc!.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var phoneField: UITextField!
    @IBAction func phoneField_Change(_ sender: Any) {

    }
    @IBAction func phoneField_Focus(_ sender: Any) {
        
    }
    @IBAction func textField_Unfocus(_ sender: Any) {
        let i = self.field!["anketa_index"] as! Int
        let j = self.field!["boolean_items"] as! Int
        var boolean_items = self.vc!.anketa![i]["items"] as! Array<[String: Any]>
        boolean_items[j]["value"] = self.phoneField.text
        self.vc!.anketa![i]["items"] = boolean_items
        self.vc!.buildPrepareRequest()
        self.vc!.refreshAnketa()
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            //setKeyboard(field: self.phoneField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.headerLabel.text = self.field!["label"] as? String
            
            self.phoneField.text = self.field!["text"] as? String
            
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.phoneField.frame.height))
            self.phoneField.rightView = paddingView
            self.phoneField.rightViewMode = .always
            self.phoneField.leftView = paddingView
            self.phoneField.leftViewMode = .always
            self.phoneField.layer.cornerRadius = 12
            self.phoneField.layer.masksToBounds = true
            self.phoneField.clipsToBounds = true
            
            self.vc!.flagImage = self.flagImage
            
            if !self.vc!.phone_mask_delegated {
                self.vc!.delegatePhone = MaskedTextFieldDelegate(self.phoneField, self.field!["mask"] as! String, "")
                self.vc!.phone = self.phoneField
                
                self.vc!.phone.delegate = self.vc!.delegatePhone
                self.vc!.phone_mask_delegated = true
                self.vc!.phone.addTarget(self, action: #selector(self.maskOnFocus), for: .touchDown)
                self.vc!.phone.keyboardType = .numberPad
                self.vc!.changeFlag(country: self.vc!.phone_country!, resign: self.vc!.phone_mask_delegated, clear: true)
            } else {
                //self.phoneField.text = ""
                //self.vc!.delegatePhone.resetMask(sourceMask: self.vc!.phone_country!["phone_mask_ios"] as! String, sourceValue: self.phoneField.text!)
                self.vc!.delegatePhone.resetMask(sourceMask: self.vc!.phone_country!["phone_mask_ios"] as! String, sourceValue: self.vc!.delegatePhone.clearValue.replacingOccurrences(of: self.vc!.phone_country!["phone_prefix"] as! String, with: ""))
            }
        })
    }
    
    @objc func maskOnFocus(textField: UITextField) {
        /*
        let txt = textField.text!
        if let i = txt.firstIndex(of: "_") {
            let index: Int = txt.distance(from: txt.startIndex, to: i)
            if let newPosition = textField.position(from: textField.beginningOfDocument, offset: index) {
                textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
            }
        }
        */
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaPriceCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var priceValueLabel: UILabel!
    @IBOutlet weak var feeLabel: UILabel!
    @IBOutlet weak var feeValueLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var totalValueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Заголовок
            self.headerLabel.text = self.field!["name"] as? String
            
            // Описание расчета
            self.priceLabel.text = self.field!["price_label"] as? String
            self.priceValueLabel.text = self.field!["price_value_label"] as? String
            
            // Комиссия
            self.feeLabel.text = self.field!["fee_label"] as? String
            self.feeValueLabel.text = self.field!["fee_value_label"] as? String
            
            // Итого
            self.totalLabel.text = self.field!["total_label"] as? String
            self.totalValueLabel.text = self.field!["total_value_label"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaSelectCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var openPaymentMethodButton: MKButton!
    @IBAction func openPaymentMethodButton_Click(_ sender: Any) {
        GloVar.shared.delay(openPaymentMethodButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Закрываем клавиатуру чтобы не лагал
                self.vc!.view.endEditing(true)
                
                GloVar.shared.current_bottom_sheet_height = 250
                
                DispatchQueue.main.async(execute: {
                    let smallVC = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateBottomSheetToRentBookingPaymentVC") as! EstateBottomSheetToRentBookingPaymentViewController
                    smallVC.parentVC = self.vc!
                    smallVC.field = self.field!
                    smallVC.transitioningDelegate = self.vc!
                    smallVC.modalPresentationStyle = .custom
                    self.vc!.present(smallVC, animated: true, completion: nil)
                })
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
            if self.field!["value"] is NSNull {
                self.valueLabel.text = setEstateLocale(name: "SELECT_PAYMENT_METHOD")
            } else {
                let items = self.field!["items"] as! Array<[String: Any]>
                let id = self.field!["value"] as! Int
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        if items[i]["id"] as! Int == id {
                            self.valueLabel.text = items[i]["name"] as? String
                        }
                    }
                }
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaRulesCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemBookingAnketaViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemBookingAnketaViewController?
}

class EstateToRentItemBookingAnketaViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentItemBookingAnketaVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    
    var can_refresh = true
    
    var anketa: Array<[String: Any]>?
    var json_request = [String: Any]()
    var anketa_response: [String: Any]?
    var blocked_dates = Array<[String: Any]>()
    var edit_dates: Array<String>?
    var rent_type: String?
    var arrival_time: String?
    var phone_country_list = Array<[String: Any]>()
    var phone_country: [String: Any]?
    var flagImage: UIImageView!

    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var viewBottom_Constraint: NSLayoutConstraint!
    var bottom_view_height = 91
    
    var delegatePhone: MaskedTextFieldDelegate!
    var phone: UITextField!
    var phone_mask_delegated = false
    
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
        
        self.refreshCountry()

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
            
            let estate = Estate()
            estate.getToRentItemBookingCreateOnServer(
                activity: self,
                id: String(self.item_id!),
                params: self.json_request,
                success: { create_data in
                    self.anketa_response = create_data
                    
                    DispatchQueue.main.async(execute: {
                        // Заявка успешно отправлена
                        weak var pvc = self.presentingViewController
                        self.dismiss(
                            animated: true,
                            completion: {
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateToRentItemBookingAnketaCompleteVC") as? EstateToRentItemBookingAnketaCompleteViewController
                                vc!.parentVC = self
                                vc!.anketa_response = self.anketa_response
                                pvc?.present(
                                    vc!,
                                    animated: true,
                                    completion: {
                                        
                                    }
                                )
                            }
                        )
                    })
                    
                    ProgressHUD.dismiss()
                },
                error: {error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
        }
    }
    
    func changeFlag(country: [String: Any], resign: Bool, clear: Bool) {
        DispatchQueue.main.async(execute: {
            let flag_url = country["flag"] as! String
            self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
            
            if resign {
                var clearValue = ""
                if clear {
                    self.phone.text = ""
                } else {
                    clearValue = self.delegatePhone.clearValue.replacingOccurrences(of: self.phone_country!["phone_prefix"] as! String, with: "")
                }
                //self.delegatePhone.resetMask(sourceMask: country["phone_mask_ios"] as! String, sourceValue: self.phone.text!)
                self.delegatePhone.resetMask(sourceMask: country["phone_mask_ios"] as! String, sourceValue: clearValue)
            }
        })
    }
    
    func clearBooleanItems() {
        if self.anketa!.count > 0 {
            for i in 0...self.anketa!.count - 1 {
                if self.anketa![i]["type"] as! String == "boolean" {
                    var boolean_items = self.anketa![i]["items"] as! Array<[String: Any]>
                    if boolean_items.count > 0 {
                        for j in 0...boolean_items.count - 1 {
                            if boolean_items[j]["type"] as! String == "phone" {
                                boolean_items[j]["value"] = NSNull()
                                boolean_items[j]["phone_raw"] = NSNull()
                                self.anketa![i]["items"] = boolean_items
                                break
                            } else {
                                boolean_items[j]["value"] = NSNull()
                                self.anketa![i]["items"] = boolean_items
                            }
                        }
                    }
                }
            }
        }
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
            self.headerLabel.text = setEstateLocale(name: "BOOKING_REQUEST")
            
            self.saveButton.setTitle(setEstateLocale(name: "FINISH_ORDERING"), for: .normal)
        })
    }
    
    func refreshCountry() {
        let country = CountryEstate()
        self.phone_country = country.getCurrentCountry()
        country.getAllCountryListFromServer(
            activity: self,
            params: "",
            success: { country_data in
                self.phone_country_list = country_data
                self.refreshAnketa()
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshAnketa() {
        ProgressHUD.show()
        
        let estate = Estate()
        estate.getToRentItemBookingAnketaFromServer(
            activity: self,
            id: String(self.item_id!),
            params: self.json_request,
            success: { prepare_data in
                self.anketa = prepare_data
                self.buildAnketa()
                ProgressHUD.dismiss()
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
    }
    
    func buildPrepareRequest() {
        self.json_request = [String: Any]()
        if self.anketa!.count > 0 {
            for i in 0...self.anketa!.count - 1 {
                switch self.anketa![i]["type"] as! String {
                case "group":
                    let group_items = self.anketa![i]["items"] as! Array<[String: Any]>
                    if group_items.count > 0 {
                        for j in 0...group_items.count - 1 {
                            switch group_items[j]["type"] as! String {
                            case "calendar":
                                self.json_request["dates"] = self.edit_dates
                                break
                            case "time":
                                self.json_request["arrival_time"] = self.arrival_time
                                break
                            case "guest_count":
                                self.json_request["guest_count"] = group_items[j]["value"] is NSNull ? nil : group_items[j]["value"]
                                break
                            default:
                                break
                            }
                        }
                    }
                    break
                case "boolean":
                    self.json_request["not_me"] = self.anketa![i]["value"] is NSNull ? nil : self.anketa![i]["value"]
                    let boolean_items = self.anketa![i]["items"] as! Array<[String: Any]>
                    if boolean_items.count > 0 {
                        for j in 0...boolean_items.count - 1 {
                            switch boolean_items[j]["type"] as! String {
                            case "string":
                                self.json_request["name"] = boolean_items[j]["value"] is NSNull ? nil : boolean_items[j]["value"]
                                break
                            case "email":
                                self.json_request["email"] = boolean_items[j]["value"] is NSNull ? nil : boolean_items[j]["value"]
                                break
                            case "phone":
                                self.json_request["phone"] = boolean_items[j]["value"] is NSNull ? nil : boolean_items[j]["value"]
                                self.json_request["phone_raw"] = boolean_items[j]["phone_raw"] is NSNull ? nil : boolean_items[j]["phone_raw"]
                                break
                            default:
                                break
                            }
                        }
                    }
                    break
                case "select":
                    json_request["payment_type"] = self.anketa![i]["value"] is NSNull ? nil : self.anketa![i]["value"]
                    break
                default:
                    break
                }
            }
        }
    }
    
    func buildAnketa() {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false

        self.buildPrepareRequest()
        
        self.LIST = Array<[String: Any]>()
        
        if self.anketa!.count > 0 {
            for i in 0...self.anketa!.count - 1 {
                switch self.anketa![i]["type"] as! String {
                case "estate":
                    
                    self.rent_type = self.anketa![i]["rent_type"] as? String
                    
                    var estate_cell = self.anketa![i]
                    estate_cell["cell"] = "estate_cell"
                    estate_cell["height"] = CGFloat(0)
                    self.LIST.append(estate_cell)
                    break
                case "group":
                    let group_cell = [
                        "cell": "group_cell",
                        "height": CGFloat(0),
                        "name": self.anketa![i]["name"] as! String
                    ] as! [String: Any]
                    self.LIST.append(group_cell)
                    
                    let group_items = self.anketa![i]["items"] as! Array<[String: Any]>
                   
                    if group_items.count > 0 {
                        for j in 0...group_items.count - 1 {
                            switch group_items[j]["type"] as! String {
                            case "time_select":
                                
                                var calendar_cell = group_items[j]
                                calendar_cell["cell"] = "time_info_cell"
                                calendar_cell["height"] = CGFloat(0)
                                self.LIST.append(calendar_cell)
                                
                                break
                            case "calendar":
                                
                                var calendar_cell = group_items[j]
                                calendar_cell["cell"] = "calendar_cell"
                                calendar_cell["height"] = CGFloat(0)
                                self.LIST.append(calendar_cell)
                                if let blockedDates = group_items[j]["blocked_dates"] as? Array<[String: Any]> {
                                    self.blocked_dates = blockedDates
                                }
                                break
                            case "time":
                                
                                var time_cell = group_items[j]
                                time_cell["cell"] = "time_cell"
                                time_cell["height"] = CGFloat(0)
                                self.LIST.append(time_cell)
                                
                                break
                            case "guest_count":
                                
                                var guest_count_cell = group_items[j]
                                guest_count_cell["cell"] = "guest_count_cell"
                                guest_count_cell["height"] = CGFloat(0)
                                self.LIST.append(guest_count_cell)
                                
                                break
                          
                                
                            default:
                                break
                            }
                        }
                    }
                    break
                case "boolean":
                    
                    var boolean_cell = self.anketa![i]
                    boolean_cell["cell"] = "boolean_cell"
                    boolean_cell["height"] = CGFloat(0)
                    boolean_cell["name"] = self.anketa![i]["name"] as! String
                    boolean_cell["value"] = self.anketa![i]["value"]
                    boolean_cell["anketa_index"] = i
                    self.LIST.append(boolean_cell)
                    
                    let boolean_items = self.anketa![i]["items"] as! Array<[String: Any]>
                    if boolean_items.count > 0 {
                        for j in 0...boolean_items.count - 1 {
                            switch boolean_items[j]["type"] as! String {
                            case "string":
                                
                                if (
                                    self.anketa![i]["value"] is Bool &&
                                    self.anketa![i]["value"] as! Bool == true
                                ) {
                                    let string_field = [
                                        "cell": "string_cell",
                                        "height": CGFloat(90),
                                        "label": boolean_items[j]["name"] as! String,
                                        "text": boolean_items[j]["value"] is NSNull ? "" : boolean_items[j]["value"] as! String,
                                        "hint": "",
                                        "keyboard": UIKeyboardType.default,
                                        "capitalize": true,
                                        "anketa_index": i,
                                        "boolean_items": j
                                    ] as [String : Any]
                                    self.LIST.append(string_field)
                                }
                                
                                break
                            case "email":
                                
                                if (
                                    self.anketa![i]["value"] is Bool &&
                                    self.anketa![i]["value"] as! Bool == true
                                ) {
                                    let email_field = [
                                        "cell": "string_cell",
                                        "height": CGFloat(90),
                                        "label": boolean_items[j]["name"] as! String,
                                        "text": boolean_items[j]["value"] is NSNull ? "" : boolean_items[j]["value"] as! String,
                                        "hint": "",
                                        "keyboard": UIKeyboardType.emailAddress,
                                        "capitalize": false,
                                        "anketa_index": i,
                                        "boolean_items": j
                                    ] as [String : Any]
                                    self.LIST.append(email_field)
                                }
                                
                                break
                            case "phone":
                                
                                if (
                                    self.anketa![i]["value"] is Bool &&
                                    self.anketa![i]["value"] as! Bool == true
                                ) {
                                    let phone_cell = [
                                        "cell": "phone_cell",
                                        "height": CGFloat(90),
                                        "label": boolean_items[j]["name"] as! String,
                                        "text": boolean_items[j]["value"] is NSNull ? "" : boolean_items[j]["value"] as! String,
                                        "template": self.phone_country!["phone_template"] as! String,
                                        "mask": self.phone_country!["phone_mask_ios"] as! String,
                                        "keyboard": UIKeyboardType.phonePad,
                                        "capitalize": false,
                                        "anketa_index": i,
                                        "boolean_items": j,
                                        "phone_raw": self.delegatePhone == nil ? "": self.delegatePhone.clearValue.replacingOccurrences(of: self.phone_country!["phone_prefix"] as! String, with: "")
                                    ] as [String : Any]
                                    self.LIST.append(phone_cell)
                                }
                                
                                break
                            default:
                                break
                            }
                        }
                    }
                    break
                case "price":
                    
                    var price_cell = self.anketa![i]
                    price_cell["cell"] = "price_cell"
                    price_cell["height"] = CGFloat(0)
                    self.LIST.append(price_cell)
                    
                    break
                case "select":
                    
                    var select_cell = self.anketa![i]
                    select_cell["cell"] = "select_cell"
                    select_cell["height"] = CGFloat(0)
                    self.LIST.append(select_cell)
                    
                    break
                case "text":
                    
                    var rules_cell = self.anketa![i]
                    rules_cell["cell"] = "rules_cell"
                    rules_cell["height"] = CGFloat(0)
                    self.LIST.append(rules_cell)
                    
                    break
                default:
                    break
                }
                
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                })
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
        case "estate_cell":
            (cell as! EstateToRentItemBookingAnketaEstateCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "group_cell":
            (cell as! EstateToRentItemBookingAnketaGroupCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_info_cell":
            (cell as! EstateToRentItemBookingAnketaInfoTimeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "calendar_cell":
            (cell as! EstateToRentItemBookingAnketaCalendarCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_cell":
            (cell as! EstateToRentItemBookingAnketaTimeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "guest_count_cell":
            (cell as! EstateToRentItemBookingAnketaGuestCountCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "boolean_cell":
            (cell as! EstateToRentItemBookingAnketaBooleanCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "string_cell":
            (cell as! EstateToRentItemBookingAnketaStringCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "phone_cell":
            (cell as! EstateToRentItemBookingAnketaPhoneCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "price_cell":
            (cell as! EstateToRentItemBookingAnketaPriceCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "select_cell":
            (cell as! EstateToRentItemBookingAnketaSelectCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "rules_cell":
            (cell as! EstateToRentItemBookingAnketaRulesCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension EstateToRentItemBookingAnketaViewController: BonsaiControllerDelegate {
    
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
