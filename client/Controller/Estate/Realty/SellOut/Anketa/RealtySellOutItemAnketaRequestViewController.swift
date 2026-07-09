//
//  RealtySellOutItemAnketaRequestViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 22.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class RealtySellOutItemAnketaRequestDictionaryCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var openDictionaryButton: MKButton!
    @IBAction func openDictionaryButton_Click(_ sender: Any) {
        GloVar.shared.delay(openDictionaryButton.rippleDuration) {
            switch self.field!["key"] as! String {
            case "city":
                
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyFilterSearchCityVC") as! RealtyToBuyFilterSearchCityViewController
                    vc.secParentVC = self.vc!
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

    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaRequestViewController) {
        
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
                if self.field!["cell_type"] as? String == "country" {
                    let country = CountryEstate()
                    let estate_current_country = country.getCurrentCountry()
                    self.valueLabel.text = estate_current_country["name"] as? String
                    self.vc!.country = estate_current_country["name"] as? String
                } else {
                    self.valueLabel.text = setEstateLocale(name: "ENTER_VALUE")
                }
            } else {
                self.valueLabel.text = self.field!["value"] as? String
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: RealtySellOutItemAnketaRequestViewController?
}

class RealtySellOutItemAnketaRequestPhoneCell: UITableViewCell {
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
    
    @IBAction func textField_Unfocus(_ sender: Any) {
        self.vc!.anketa![index]["value"] = self.phoneField.text
        self.vc!.phoneNumber = self.phoneField.text
        self.vc!.buildPrepareRequest()
        self.vc!.refreshAnketa()
    }
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaRequestViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            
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
                self.vc!.phone.keyboardType = .numberPad
                self.vc!.changeFlag(country: self.vc!.phone_country!, resign: self.vc!.phone_mask_delegated, clear: true)
            } else {
                self.vc!.delegatePhone.resetMask(sourceMask: self.vc!.phone_country!["phone_mask_ios"] as! String, sourceValue: self.vc!.delegatePhone.clearValue.replacingOccurrences(of: self.vc!.phone_country!["phone_prefix"] as! String, with: ""))
            }
        })
    }

    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtySellOutItemAnketaRequestViewController?
}

class RealtySellOutItemAnketaRequestStringCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {

    }
    @IBAction func textField_Focus(_ sender: Any) {
        
    }
    @IBAction func textField_Unfocus(_ sender: Any) {
        self.vc!.anketa![index]["value"] = self.textField.text
        self.vc!.username = self.textField.text
        self.vc!.buildPrepareRequest()
        self.vc!.refreshAnketa()
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaRequestViewController) {
        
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
    weak var vc: RealtySellOutItemAnketaRequestViewController?
}

class RealtySellOutItemAnketaRequestTimeZoneCell: UITableViewCell {
     @IBOutlet weak var headerLabel: UILabel!
     @IBOutlet weak var nameLabel: UILabel!
     @IBOutlet weak var setTimeZoneButton: MKButton!
     @IBAction func setTimeZoneButton_Click(_ sender: Any) {
         GloVar.shared.delay(setTimeZoneButton.rippleDuration) {
             DispatchQueue.main.async(execute: {
                 let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemTimeZoneVC") as! RealtyToBuyItemTimeZoneViewController
                 vc.FROM_ACTIVITY = self.vc!.ACTIVITY_NAME
                 vc.secParentVC = self.vc!
                 vc.selectedTime = self.vc!.selectedTime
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

     func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaRequestViewController) {
         
         self.field = field
         self.index = index
         self.vc = vc

         DispatchQueue.main.async(execute: {
             self.headerLabel.text = self.field!["label"] as? String
             let items = self.field!["items"] as? Array<[String: Any]>
             
             if self.field!["value"] is Int,
                let items = items,
                let item = items.first(where: { $0["id"] as! Int == self.field!["value"] as! Int }) {
                 self.nameLabel.text = (item["name"] as! String) + " " + (item["UTC"] as! String)
             } else if let value = self.field!["value"] as? String, value.count > 0 {
                 self.nameLabel.text = self.field!["value"] as? String
             } else {
                 self.nameLabel.text = setEstateLocale(name: "SELECT_TIME_ZONE")
             }
             
         })
     }
     
     var field: [String: Any]?
     var index: Int = -1
     weak var vc: RealtySellOutItemAnketaRequestViewController?

 }

class RealtySellOutItemAnketaRequestTimeRangeCell: UITableViewCell {
     @IBOutlet weak var headerLabel: UILabel!
     @IBOutlet weak var nameLabel: UILabel!
     @IBOutlet weak var langButton: MKButton!
     @IBAction func langButton_Click(_ sender: Any) {
         GloVar.shared.delay(langButton.rippleDuration) {
             DispatchQueue.main.async(execute: {
                 let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemTimeVC") as! RealtyToBuyItemTimeViewController
                 vc.secParentVC = self.vc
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

     func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaRequestViewController) {
         
         self.field = field
         self.index = index
         self.vc = vc

         DispatchQueue.main.async(execute: {
             self.headerLabel.text = self.field!["label"] as? String
             self.nameLabel.text = self.field!["text"] as? String
         })
     }
     
     var field: [String: Any]?
     var index: Int = -1
     weak var vc: RealtySellOutItemAnketaRequestViewController?

 }

 
 class RealtySellOutItemAnketaRequestRadioCell_CollectionItemCell: UICollectionViewCell {
     @IBOutlet weak var backView: RoundedUIView!
     @IBOutlet weak var nameLabel: UILabel!
     
     @IBOutlet weak var collectionItemButton: MKButton!
     @IBAction func collectionItemButton_Click(_ sender: Any) {
         GloVar.shared.delay(collectionItemButton.rippleDuration) {
             
             if self.vc!.langs.count > 0 {
                 for i in 0...self.vc!.langs.count - 1 {
                     if self.vc!.langs[i]["name"] as? String == self.field!["name"] as? String {
                         self.vc!.langs[i]["id"] = self.field!["id"] as! String
                         self.vc!.anketa![self.index]["value"] = self.field!["id"] as! String
                         self.vc!.selectedLang = self.vc!.langs[i]
                         
                         DispatchQueue.main.async(execute: {
                             self.vc!.buildPrepareRequest()
                             self.vc!.refreshAnketa()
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
         value: Any,
         index: Int,
         vc: RealtySellOutItemAnketaRequestViewController
     ) {
         self.field = field
         self.key_text = key
         self.name_text = name
         self.val = value
         self.index = index
         self.vc = vc
         
         DispatchQueue.main.async(execute: {
             self.nameLabel.text = self.field!["name"] as? String
             
             if self.val is String {
                 if self.val as! String == self.field!["id"] as! String {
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
             
         })
     }

     var index: Int = -1
     var field: [String: Any]?
     var key_text: String?
     var name_text: String?
     var val: Any?
     weak var vc: RealtySellOutItemAnketaRequestViewController?
 }
 
 class RealtySellOutItemAnketaRequestRadioCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {

     @IBOutlet weak var headerLabel: UILabel!

     @IBOutlet weak var collectionView: DynamicHeightCollectionView!
     @IBOutlet weak var collectionViewHeightConstraint: NSLayoutConstraint!
     
     func refreshField(field: [String: Any], index: Int, vc: RealtySellOutItemAnketaRequestViewController) {
  
         self.field = field
         self.items = self.field!["items"] as? Array<[String: Any]>
         self.index = index
         self.vc = vc
         
         DispatchQueue.main.async(execute: {
             self.headerLabel.text = self.field!["name"] as? String
         })

         self.collectionView.delegate = self
         self.collectionView.dataSource = self
         
         let maxRowWidth = Int(UIScreen.main.bounds.width) - Int(self.collectionViewMarginRight)
         var allCellWidth = 0
         let cellHeight = self.backViewMarginTop + self.backViewHeight + self.backViewMarginBottom
         if self.items!.count > 0 {
             for i in 0...self.items!.count - 1 {
                 let text = self.items![i]["name"] as! String //(self.items![i]["UTC"] as! String) + " " + (self.items![i]["name"] as! String)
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
     weak var vc: RealtySellOutItemAnketaRequestViewController?
     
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
         
         let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "collection_item_cell", for: indexPath) as! RealtySellOutItemAnketaRequestRadioCell_CollectionItemCell
         
         DispatchQueue.main.async(execute: {
             cell.refreshField(
                 field: self.items![indexPath.row],
                 key: self.field!["key"] as! String,
                 name: self.field!["name"] as! String,
                 value: self.field!["value"] as Any,
                 index: indexPath.row,
                 vc: self.vc!
             )
         })

         return cell
     }
 }

class RealtySellOutItemAnketaRequestViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutItemAnketaRequestVC"
    
    var IS_SHOWN = false
    
    var service_id: Int?
    
    var can_refresh = true
    
    var anketa: Array<[String: Any]>?
    var json_request = [String: Any]()
    var anketa_response: [String: Any]?
    
    var realty_type: String?
    var phone_country_list = Array<[String: Any]>()
    var phone_country: [String: Any]?
    var flagImage: UIImageView!
    
    var country: String?
    var city: String?
    var phoneNumber: String?
    var username: String?
    var to_time: String?
    var from_time: String?
    
    var selectedTime: [String: Any]?
    
    var langs = Array<[String: Any]>()
    var selectedLang: [String: Any]?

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
            
            let estate = Realty()
            estate.createNewAdItemAnketaFromServer(
                activity: self,
                params: self.json_request,
                success: { create_data in
                    DispatchQueue.main.async(execute: {
                        // Заявка успешно отправлена
                        weak var pvc = self.presentingViewController
                        self.dismiss(
                            animated: true,
                            completion: {
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyItemBookingAnketaCompleteVC") as? RealtyToBuyItemBookingAnketaCompleteViewController
                                vc!.secParentVC = self
                                vc!.anketa_response = create_data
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
            self.headerLabel.text = setEstateLocale(name: "SUBMIT_ORDER")
            
            self.saveButton.setTitle(setEstateLocale(name: "CONTACT_WITH_ME"), for: .normal)
        })
    }
    
    func refreshCountry() {
        DispatchQueue.main.async {
            let country = CountryEstate()
            self.phone_country = country.getCurrentCountry()
            self.current_country = country.getCurrentCountry()
            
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
        
    }
    
    func refreshAnketa() {
        DispatchQueue.main.async {
            ProgressHUD.show()
            
            let estate = Realty()
            estate.createNewAdPrepareItemAnketaFromServer(
                activity: self,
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
    }
    var city_id: Int?
    var current_country: [String: Any]?
    func buildPrepareRequest() {
        var request = [String: Any]()
        // Заполняем тело запроса
        if let anketa = self.anketa, !anketa.isEmpty {
            request["service"] = self.service_id
            request["country_id"] = self.current_country!["id"] as Any
            request["city_id"] = self.city_id
            
            for item in anketa {
                switch item["type"] as! String {
//                case "country":
//                    request["country"] = self.country
//                case "city":
//                    request["city"] = self.city
                case "phone":
                    // Телефон
                    request["phone"] = self.phoneNumber

                case "string":
                    // Имя пользователя
                    request["name"] = self.username

                case "select":
                    // Выбранный часовой пояс
                    if let selectedTime = self.selectedTime, let timeZoneId = selectedTime["id"] as? Int {
                        request["time_zone"] = timeZoneId
                    }

                case "time_range":
                    // Временной диапазон для звонка
                    request["time_from"] = self.from_time
                    request["time_to"] = self.to_time

                case "radio":
                    // Язык общения
                    if let selectedLang = self.selectedLang, let langId = selectedLang["id"] as? String {
                        request["lang_communication"] = langId
                    }

                default:
                    break
                }
            }
        }

        self.json_request = request

    }
    
    func buildAnketa() {
        DispatchQueue.main.async(execute: {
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
                    case "country":
                        var estate_cell = self.anketa![i]
                        estate_cell["cell"] = "dictionary_cell"
                        estate_cell["cell_type"] = "country"
                        estate_cell["height"] = CGFloat(0)
                        estate_cell["value"] = self.country ?? NSNull()
                        self.LIST.append(estate_cell)
                        break
                    case "dictionary":
                        var estate_cell = self.anketa![i]
                        estate_cell["cell"] = "dictionary_cell"
                        estate_cell["height"] = CGFloat(0)
                        estate_cell["value"] = self.city ?? NSNull()
                        self.LIST.append(estate_cell)
                        break
                    case "phone":
                        let phone_cell = [
                            "cell": "phone_cell",
                            "height": CGFloat(90),
                            "label": self.anketa![i]["name"] as! String,
                            "text": self.anketa![i]["value"] is NSNull ? "" : self.anketa![i]["value"] as! String,
                            "template": self.phone_country!["phone_template"] as! String,
                            "mask": self.phone_country!["phone_mask_ios"] as! String,
                            "keyboard": UIKeyboardType.phonePad,
                            "capitalize": false,
                            "anketa_index": i,
                            "boolean_items": i,
                            "phone_raw": self.delegatePhone == nil ? "": self.delegatePhone.clearValue.replacingOccurrences(of: self.phone_country!["phone_prefix"] as! String, with: "")
                        ] as [String : Any]
                        self.LIST.append(phone_cell)
                        //RealtyToBuyItemBookingAnketaPhoneCell
                        break
                    case "string": // Name
                        let name: String = (self.username == nil) ? (self.anketa![i]["value"] is NSNull ? "" : self.anketa![i]["value"] as! String) : self.username!
                        let string_field = [
                            "cell": "string_cell",
                            "height": CGFloat(90),
                            "label": self.anketa![i]["name"] as! String,
                            "text": name,
                            "hint": self.anketa![i]["name"] as! String,
                            "keyboard": UIKeyboardType.default,
                            "capitalize": true
                        ] as [String : Any]
                        self.LIST.append(string_field)
                        //RealtyToBuyItemBookingAnketaStringCell
                        break
                    case "select": //Time Zone
                        let value: Any = (self.selectedTime == nil) ? (self.anketa![i]["value"] is NSNull ? "" : self.anketa![i]["value"] as! Int) : (self.selectedTime!["name"] as! String)
                        let time_zone_field = [
                            "cell": "time_zone_cell",
                            "height": CGFloat(90),
                            "anketa": self.anketa![i],
                            "label": self.anketa![i]["name"] as! String,
                            "value": value,
                            "items": self.anketa![i]["items"] as! Array<[String: Any]>
                        ] as [String : Any]
                        self.LIST.append(time_zone_field)
                        //RealtyToBuyItemBookingAnketaTimeZoneCell
                        break
                    case "time_range": //Time Call
                        var timeRangeText = setEstateLocale(name: "SELECT_TIME")
                        
                        if self.from_time != nil, self.to_time != nil {
                            timeRangeText = self.from_time! + " - " + self.to_time!
                        }
                        
                        if
                            let timeFrom = self.anketa![i]["time_from"] as? String,
                            let timeTo = self.anketa![i]["time_to"] as? String {
                            timeRangeText = timeFrom + " - " + timeTo
                        }
                        let time_range_field = [
                            "cell": "time_range_cell",
                            "height": CGFloat(90),
                            "name": "time_range",
                            "label": self.anketa![i]["name"] as! String,
                            "text": timeRangeText
                        ] as [String : Any]
                        self.LIST.append(time_range_field)
                        //RealtyToBuyItemBookingAnketaTimeRangeCell
                        break
                    case "radio": //Lang Communication
                        let value = (self.selectedLang != nil) ? self.selectedLang!["id"] as! String : self.anketa![i]["value"] is NSNull ? "" : self.anketa![i]["value"] as! String
                        var radioCell = [String : Any]()
                        radioCell["cell"] = "radio_cell"
                        radioCell["height"] = CGFloat(0)
                        radioCell["name"] = self.anketa![i]["name"] as! String
                        radioCell["key"] = self.anketa![i]["key"] as! String
                        radioCell["value"] = value
                        radioCell["items"] = self.anketa![i]["items"] as! Array<[String: Any]>
                        
                        self.langs = self.anketa![i]["items"] as! Array<[String: Any]>
                        self.LIST.append(radioCell)
                        break
                        //RealtyToBuyItemBookingAnketaRadioCell
                    default:
                        break
                    }
                    
                }
            }
            ProgressHUD.dismiss()
            self.table_view.reloadData()
            self.can_refresh = true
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
        case "dictionary_cell":
            (cell as! RealtySellOutItemAnketaRequestDictionaryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "phone_cell":
            (cell as! RealtySellOutItemAnketaRequestPhoneCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "string_cell":
            (cell as! RealtySellOutItemAnketaRequestStringCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_zone_cell":
            (cell as! RealtySellOutItemAnketaRequestTimeZoneCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "time_range_cell":
            (cell as! RealtySellOutItemAnketaRequestTimeRangeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "radio_cell":
            (cell as! RealtySellOutItemAnketaRequestRadioCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension RealtySellOutItemAnketaRequestViewController: BonsaiControllerDelegate {
    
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

