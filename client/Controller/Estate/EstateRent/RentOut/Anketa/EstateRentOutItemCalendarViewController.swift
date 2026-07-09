//
//  EstateRentOutItemCalendarViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 06.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutCalendarMonthNameCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemCalendarViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemCalendarViewController?
}

class EstateRentOutCalendarWeekCell: UITableViewCell {
    @IBOutlet weak var mondayBackView: RoundedUIView!
    @IBOutlet weak var mondayLabel: UILabel!
    @IBOutlet weak var mondayButton: MKButton!
    @IBAction func mondayButton_Click(_ sender: Any) {
        GloVar.shared.delay(mondayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "monday")
            })
        }
    }

    @IBOutlet weak var tuesdayBackView: RoundedUIView!
    @IBOutlet weak var tuesdayLabel: UILabel!
    @IBOutlet weak var tuesdayButton: MKButton!
    @IBAction func tuesdayButton_Click(_ sender: Any) {
        GloVar.shared.delay(tuesdayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "tuesday")
            })
        }
    }

    @IBOutlet weak var wednesdayBackView: RoundedUIView!
    @IBOutlet weak var wednesdayLabel: UILabel!
    @IBOutlet weak var wednesdayButton: MKButton!
    @IBAction func wednesdayButton_Click(_ sender: Any) {
        GloVar.shared.delay(wednesdayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "wednesday")
            })
        }
    }

    @IBOutlet weak var thursdayBackView: RoundedUIView!
    @IBOutlet weak var thursdayLabel: UILabel!
    @IBOutlet weak var thursdayButton: MKButton!
    @IBAction func thursdayButton_Click(_ sender: Any) {
        GloVar.shared.delay(thursdayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "thursday")
            })
        }
    }

    @IBOutlet weak var fridayBackView: RoundedUIView!
    @IBOutlet weak var fridayLabel: UILabel!
    @IBOutlet weak var fridayButton: MKButton!
    @IBAction func fridayButton_Click(_ sender: Any) {
        GloVar.shared.delay(fridayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "friday")
            })
        }
    }

    @IBOutlet weak var saturdayBackView: RoundedUIView!
    @IBOutlet weak var saturdayLabel: UILabel!
    @IBOutlet weak var saturdayButton: MKButton!
    @IBAction func saturdayButton_Click(_ sender: Any) {
        GloVar.shared.delay(saturdayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "saturday")
            })
        }
    }

    @IBOutlet weak var sundayBackView: RoundedUIView!
    @IBOutlet weak var sundayLabel: UILabel!
    @IBOutlet weak var sundayButton: MKButton!
    @IBAction func sundayButton_Click(_ sender: Any) {
        GloVar.shared.delay(sundayButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.clickDay(field: self.field!, index: self.index, week_day_name: "sunday")
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemCalendarViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.mondayBackView.borderColor = COLOR_APP_WHITE
            self.tuesdayBackView.borderColor = COLOR_APP_WHITE
            self.wednesdayBackView.borderColor = COLOR_APP_WHITE
            self.thursdayBackView.borderColor = COLOR_APP_WHITE
            self.fridayBackView.borderColor = COLOR_APP_WHITE
            self.saturdayBackView.borderColor = COLOR_APP_WHITE
            self.sundayBackView.borderColor = COLOR_APP_WHITE

            self.mondayBackView.backgroundColor = COLOR_APP_WHITE
            self.tuesdayBackView.backgroundColor = COLOR_APP_WHITE
            self.wednesdayBackView.backgroundColor = COLOR_APP_WHITE
            self.thursdayBackView.backgroundColor = COLOR_APP_WHITE
            self.fridayBackView.backgroundColor = COLOR_APP_WHITE
            self.saturdayBackView.backgroundColor = COLOR_APP_WHITE
            self.sundayBackView.backgroundColor = COLOR_APP_WHITE
            
            self.mondayLabel.textColor = COLOR_APP_TEXT_DARK
            self.tuesdayLabel.textColor = COLOR_APP_TEXT_DARK
            self.wednesdayLabel.textColor = COLOR_APP_TEXT_DARK
            self.thursdayLabel.textColor = COLOR_APP_TEXT_DARK
            self.fridayLabel.textColor = COLOR_APP_TEXT_DARK
            self.saturdayLabel.textColor = COLOR_APP_TEXT_DARK
            self.sundayLabel.textColor = COLOR_APP_TEXT_DARK
        })
        
        // Понедельник
        let monday: [String: Any] = self.field!["monday"] as! [String: Any]
        let mondayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: monday["label"] as! String)
        mondayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: mondayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.mondayLabel.attributedText = mondayAttributeString
            if (
                monday["label"] as! String == "" ||
                monday["before_today"] as! Bool
            ) {
                self.mondayButton.isHidden = true
            } else {
                self.mondayButton.isHidden = false
            }
            
            self.mondayLabel.textColor = COLOR_APP_TEXT_DARK
            if monday["before_today"] as! Bool {
                self.mondayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if monday["today"] as! Bool {
                self.mondayBackView.borderColor = COLOR_APP_BROWN
            }
            if monday["before_today"] as! Bool == false {
                if monday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: monday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.mondayLabel.attributedText = attributeString
                    self.mondayLabel.textColor = COLOR_APP_BLUE
                }
                if monday["is_blocking_date"] as! Bool {
                    self.mondayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if monday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: monday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.mondayLabel.attributedText = attributeString
                self.mondayLabel.textColor = COLOR_APP_RED
                self.mondayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.mondayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if monday["is_edit_edge_date"] as! Bool {
                        self.mondayLabel.textColor = COLOR_APP_WHITE
                        self.mondayBackView.backgroundColor = COLOR_APP_BLUE
                        self.mondayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if monday["is_edit_date"] as! Bool {
                        self.mondayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.mondayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.mondayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if monday["is_edit_edge_date"] as! Bool {
                        self.mondayLabel.textColor = COLOR_APP_WHITE
                        self.mondayBackView.backgroundColor = COLOR_APP_GREEN
                        self.mondayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if monday["is_edit_date"] as! Bool {
                        self.mondayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.mondayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.mondayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })

        // Вторник
        let tuesday: [String: Any] = self.field!["tuesday"] as! [String: Any]
        let tuesdayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: tuesday["label"] as! String)
        tuesdayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: tuesdayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.tuesdayLabel.attributedText = tuesdayAttributeString
            if (
                tuesday["label"] as! String == "" ||
                tuesday["before_today"] as! Bool
            ) {
                self.tuesdayButton.isHidden = true
            } else {
                self.tuesdayButton.isHidden = false
            }
            
            self.tuesdayLabel.textColor = COLOR_APP_TEXT_DARK
            if tuesday["before_today"] as! Bool {
                self.tuesdayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if tuesday["today"] as! Bool {
                self.tuesdayBackView.borderColor = COLOR_APP_BROWN
            }
            if tuesday["before_today"] as! Bool == false {
                if tuesday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: tuesday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.tuesdayLabel.attributedText = attributeString
                    self.tuesdayLabel.textColor = COLOR_APP_BLUE
                }
                if tuesday["is_blocking_date"] as! Bool {
                    self.tuesdayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if tuesday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: tuesday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.tuesdayLabel.attributedText = attributeString
                self.tuesdayLabel.textColor = COLOR_APP_RED
                self.tuesdayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.tuesdayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if tuesday["is_edit_edge_date"] as! Bool {
                        self.tuesdayLabel.textColor = COLOR_APP_WHITE
                        self.tuesdayBackView.backgroundColor = COLOR_APP_BLUE
                        self.tuesdayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if tuesday["is_edit_date"] as! Bool {
                        self.tuesdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.tuesdayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.tuesdayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if tuesday["is_edit_edge_date"] as! Bool {
                        self.tuesdayLabel.textColor = COLOR_APP_WHITE
                        self.tuesdayBackView.backgroundColor = COLOR_APP_GREEN
                        self.tuesdayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if tuesday["is_edit_date"] as! Bool {
                        self.tuesdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.tuesdayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.tuesdayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })
        
        // Среда
        let wednesday: [String: Any] = self.field!["wednesday"] as! [String: Any]
        let wednesdayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: wednesday["label"] as! String)
        wednesdayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: wednesdayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.wednesdayLabel.attributedText = wednesdayAttributeString
            if (
                wednesday["label"] as! String == "" ||
                wednesday["before_today"] as! Bool
            ) {
                self.wednesdayButton.isHidden = true
            } else {
                self.wednesdayButton.isHidden = false
            }
            
            self.wednesdayLabel.textColor = COLOR_APP_TEXT_DARK
            if wednesday["before_today"] as! Bool {
                self.wednesdayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if wednesday["today"] as! Bool {
                self.wednesdayBackView.borderColor = COLOR_APP_BROWN
            }
            if wednesday["before_today"] as! Bool == false {
                if wednesday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: wednesday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.wednesdayLabel.attributedText = attributeString
                    self.wednesdayLabel.textColor = COLOR_APP_BLUE
                }
                if wednesday["is_blocking_date"] as! Bool {
                    self.wednesdayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if wednesday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: wednesday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.wednesdayLabel.attributedText = attributeString
                self.wednesdayLabel.textColor = COLOR_APP_RED
                self.wednesdayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.wednesdayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if wednesday["is_edit_edge_date"] as! Bool {
                        self.wednesdayLabel.textColor = COLOR_APP_WHITE
                        self.wednesdayBackView.backgroundColor = COLOR_APP_BLUE
                        self.wednesdayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if wednesday["is_edit_date"] as! Bool {
                        self.wednesdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.wednesdayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.wednesdayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if wednesday["is_edit_edge_date"] as! Bool {
                        self.wednesdayLabel.textColor = COLOR_APP_WHITE
                        self.wednesdayBackView.backgroundColor = COLOR_APP_GREEN
                        self.wednesdayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if wednesday["is_edit_date"] as! Bool {
                        self.wednesdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.wednesdayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.wednesdayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })
        
        // Четверг
        let thursday: [String: Any] = self.field!["thursday"] as! [String: Any]
        let thursdayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: thursday["label"] as! String)
        thursdayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: thursdayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.thursdayLabel.attributedText = thursdayAttributeString
            if (
                thursday["label"] as! String == "" ||
                thursday["before_today"] as! Bool
            ) {
                self.thursdayButton.isHidden = true
            } else {
                self.thursdayButton.isHidden = false
            }
            
            self.thursdayLabel.textColor = COLOR_APP_TEXT_DARK
            if thursday["before_today"] as! Bool {
                self.thursdayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if thursday["today"] as! Bool {
                self.thursdayBackView.borderColor = COLOR_APP_BROWN
            }
            if thursday["before_today"] as! Bool == false {
                if thursday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: thursday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.thursdayLabel.attributedText = attributeString
                    self.thursdayLabel.textColor = COLOR_APP_BLUE
                }
                if thursday["is_blocking_date"] as! Bool {
                    self.thursdayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if thursday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: thursday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.thursdayLabel.attributedText = attributeString
                self.thursdayLabel.textColor = COLOR_APP_RED
                self.thursdayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.thursdayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if thursday["is_edit_edge_date"] as! Bool {
                        self.thursdayLabel.textColor = COLOR_APP_WHITE
                        self.thursdayBackView.backgroundColor = COLOR_APP_BLUE
                        self.thursdayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if thursday["is_edit_date"] as! Bool {
                        self.thursdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.thursdayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.thursdayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if thursday["is_edit_edge_date"] as! Bool {
                        self.thursdayLabel.textColor = COLOR_APP_WHITE
                        self.thursdayBackView.backgroundColor = COLOR_APP_GREEN
                        self.thursdayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if thursday["is_edit_date"] as! Bool {
                        self.thursdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.thursdayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.thursdayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })
        
        // Пятница
        let friday: [String: Any] = self.field!["friday"] as! [String: Any]
        let fridayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: friday["label"] as! String)
        fridayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: fridayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.fridayLabel.attributedText = fridayAttributeString
            if (
                friday["label"] as! String == "" ||
                friday["before_today"] as! Bool
            ) {
                self.fridayButton.isHidden = true
            } else {
                self.fridayButton.isHidden = false
            }
            
            self.fridayLabel.textColor = COLOR_APP_TEXT_DARK
            if friday["before_today"] as! Bool {
                self.fridayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if friday["today"] as! Bool {
                self.fridayBackView.borderColor = COLOR_APP_BROWN
            }
            if friday["before_today"] as! Bool == false {
                if friday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: friday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.fridayLabel.attributedText = attributeString
                    self.fridayLabel.textColor = COLOR_APP_BLUE
                }
                if friday["is_blocking_date"] as! Bool {
                    self.fridayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if friday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: friday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.fridayLabel.attributedText = attributeString
                self.fridayLabel.textColor = COLOR_APP_RED
                self.fridayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.fridayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if friday["is_edit_edge_date"] as! Bool {
                        self.fridayLabel.textColor = COLOR_APP_WHITE
                        self.fridayBackView.backgroundColor = COLOR_APP_BLUE
                        self.fridayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if friday["is_edit_date"] as! Bool {
                        self.fridayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.fridayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.fridayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if friday["is_edit_edge_date"] as! Bool {
                        self.fridayLabel.textColor = COLOR_APP_WHITE
                        self.fridayBackView.backgroundColor = COLOR_APP_GREEN
                        self.fridayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if friday["is_edit_date"] as! Bool {
                        self.fridayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.fridayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.fridayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })
        
        // Суббота
        let saturday: [String: Any] = self.field!["saturday"] as! [String: Any]
        let saturdayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: saturday["label"] as! String)
        saturdayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: saturdayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.saturdayLabel.attributedText = saturdayAttributeString
            if (
                saturday["label"] as! String == "" ||
                saturday["before_today"] as! Bool
            ) {
                self.saturdayButton.isHidden = true
            } else {
                self.saturdayButton.isHidden = false
            }
            
            self.saturdayLabel.textColor = COLOR_APP_TEXT_DARK
            if saturday["before_today"] as! Bool {
                self.saturdayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if saturday["today"] as! Bool {
                self.saturdayBackView.borderColor = COLOR_APP_BROWN
            }
            if saturday["before_today"] as! Bool == false {
                if saturday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: saturday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.saturdayLabel.attributedText = attributeString
                    self.saturdayLabel.textColor = COLOR_APP_BLUE
                }
                if saturday["is_blocking_date"] as! Bool {
                    self.saturdayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if saturday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: saturday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.saturdayLabel.attributedText = attributeString
                self.saturdayLabel.textColor = COLOR_APP_RED
                self.saturdayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.saturdayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if saturday["is_edit_edge_date"] as! Bool {
                        self.saturdayLabel.textColor = COLOR_APP_WHITE
                        self.saturdayBackView.backgroundColor = COLOR_APP_BLUE
                        self.saturdayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if saturday["is_edit_date"] as! Bool {
                        self.saturdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.saturdayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.saturdayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if saturday["is_edit_edge_date"] as! Bool {
                        self.saturdayLabel.textColor = COLOR_APP_WHITE
                        self.saturdayBackView.backgroundColor = COLOR_APP_GREEN
                        self.saturdayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if saturday["is_edit_date"] as! Bool {
                        self.saturdayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.saturdayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.saturdayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })
        
        // Воскресенье
        let sunday: [String: Any] = self.field!["sunday"] as! [String: Any]
        let sundayAttributeString: NSMutableAttributedString = NSMutableAttributedString(string: sunday["label"] as! String)
        sundayAttributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSRange(location: 0, length: sundayAttributeString.length))
        DispatchQueue.main.async(execute: {
            self.sundayLabel.attributedText = sundayAttributeString
            if (
                sunday["label"] as! String == "" ||
                sunday["before_today"] as! Bool
            ) {
                self.sundayButton.isHidden = true
            } else {
                self.sundayButton.isHidden = false
            }
            
            self.sundayLabel.textColor = COLOR_APP_TEXT_DARK
            if sunday["before_today"] as! Bool {
                self.sundayLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            if sunday["today"] as! Bool {
                self.sundayBackView.borderColor = COLOR_APP_BROWN
            }
            if sunday["before_today"] as! Bool == false {
                if sunday["is_booking_date"] as! Bool {
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: sunday["label"] as! String)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    self.sundayLabel.attributedText = attributeString
                    self.sundayLabel.textColor = COLOR_APP_BLUE
                }
                if sunday["is_blocking_date"] as! Bool {
                    self.sundayLabel.textColor = COLOR_APP_PURPLE
                }
            }
            // Проверяем дни на редактируемость
            if sunday["has_error"] as! Bool {
                let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: sunday["label"] as! String)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                self.sundayLabel.attributedText = attributeString
                self.sundayLabel.textColor = COLOR_APP_RED
                self.sundayBackView.backgroundColor = COLOR_APP_RED_BACK
                self.sundayBackView.borderColor = COLOR_APP_RED
            } else {
                if self.vc!.edit_mode == "block" {
                    if sunday["is_edit_edge_date"] as! Bool {
                        self.sundayLabel.textColor = COLOR_APP_WHITE
                        self.sundayBackView.backgroundColor = COLOR_APP_BLUE
                        self.sundayBackView.borderColor = COLOR_APP_BLUE
                    }
                    if sunday["is_edit_date"] as! Bool {
                        self.sundayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.sundayBackView.backgroundColor = COLOR_APP_BACK_BLUE
                        self.sundayBackView.borderColor = COLOR_APP_BACK_BLUE
                    }
                }
                if self.vc!.edit_mode == "unblock" {
                    if sunday["is_edit_edge_date"] as! Bool {
                        self.sundayLabel.textColor = COLOR_APP_WHITE
                        self.sundayBackView.backgroundColor = COLOR_APP_GREEN
                        self.sundayBackView.borderColor = COLOR_APP_GREEN
                    }
                    if sunday["is_edit_date"] as! Bool {
                        self.sundayLabel.textColor = COLOR_APP_TEXT_DARK
                        self.sundayBackView.backgroundColor = COLOR_APP_GREEN_LIGHT
                        self.sundayBackView.borderColor = COLOR_APP_GREEN_LIGHT
                    }
                }
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateRentOutItemCalendarViewController?
}

class EstateRentOutItemCalendarViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemCalendarVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateToRentItemBookingAnketaViewController?
    var item_id: Int?
    var rent_type: String?
    var booking_dates: Array<[String: Any]>?
    var blocked_dates: Array<[String: Any]>?
    var month_list: Array<[String: Any]>?
    
    var click_day_count = 0
    
    var edit_mode = ""
    var edit_dates = Array<String>()

    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var headerMonday: UILabel!
    @IBOutlet weak var headerTuesday: UILabel!
    @IBOutlet weak var headerWednesday: UILabel!
    @IBOutlet weak var headerThursday: UILabel!
    @IBOutlet weak var headerFriday: UILabel!
    @IBOutlet weak var headerSaturday: UILabel!
    @IBOutlet weak var headerSunday: UILabel!
    
    @IBOutlet weak var resultLabel: UILabel!
    
    var can_refresh = true
    
    var MONTH_COUNT = 12
    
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
        
        DispatchQueue.main.async(execute: {
            self.cancelEditButton.isHidden = true
            
            let locale = GloVar.shared.getCurrentEstateLocale()
            self.headerMonday.text = self.getWeekDayNameByIndex(index: 1, format: "EEEEEE", locale: locale)
            self.headerTuesday.text = self.getWeekDayNameByIndex(index: 2, format: "EEEEEE", locale: locale)
            self.headerWednesday.text = self.getWeekDayNameByIndex(index: 3, format: "EEEEEE", locale: locale)
            self.headerThursday.text = self.getWeekDayNameByIndex(index: 4, format: "EEEEEE", locale: locale)
            self.headerFriday.text = self.getWeekDayNameByIndex(index: 5, format: "EEEEEE", locale: locale)
            self.headerSaturday.text = self.getWeekDayNameByIndex(index: 6, format: "EEEEEE", locale: locale)
            self.headerSunday.text = self.getWeekDayNameByIndex(index: 0, format: "EEEEEE", locale: locale)
        })
        
        self.refreshMonths()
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

    @IBOutlet weak var cancelEditButton: MKButton!
    @IBAction func cancelEditButton_Click(_ sender: Any) {
        GloVar.shared.delay(cancelEditButton.rippleDuration) {
            self.freeEditDates()
        }
    }
    
    func freeEditDates() {
        ProgressHUD.show()
        self.edit_dates = Array<String>()
        self.click_day_count = 0
        self.edit_mode = ""
        DispatchQueue.main.async(execute: {
            self.resultLabel.text = setEstateLocale(name: "SELECT_DATE")
            self.resultLabel.textColor = COLOR_APP_TEXT_DARK
            self.cancelEditButton.isHidden = true
            self.refreshMonths()
        })
    }

    func clickDay(field: [String: Any], index: Int, week_day_name: String) {
        let day_block = field[week_day_name] as! [String: Any]

        self.click_day_count = self.click_day_count + 1
        
        if self.click_day_count == 1 {
            // Начинается режим редактирования
            if day_block["is_blocking_date"] as! Bool {
                self.edit_mode = "unblock"
                DispatchQueue.main.async(execute: {
                    self.resultLabel.text = setEstateLocale(name: "SELECT_DATE")
                    self.resultLabel.textColor = COLOR_APP_TEXT_DARK
                })
            } else {
                if day_block["is_booking_date"] as! Bool {
                    self.edit_mode = ""
                    self.click_day_count = 0
                    DispatchQueue.main.async(execute: {
                        self.cancelEditButton.isHidden = true
                    })
                    return
                } else {
                    self.edit_mode = "block"
                    DispatchQueue.main.async(execute: {
                        self.resultLabel.text = setEstateLocale(name: "SELECT_DATE")
                        self.resultLabel.textColor = COLOR_APP_TEXT_DARK
                    })
                }
            }
            
            self.edit_dates.append(day_block["date"] as! String)
            
            DispatchQueue.main.async(execute: {
                self.cancelEditButton.isHidden = false
                self.refreshMonths()
            })
        } else if self.click_day_count == 2 {
            // Завершается режим редактирования
            if self.edit_mode == "unblock" {
                if day_block["is_blocking_date"] as! Bool {
                    // Помечаем промежуточные даты
                    self.addEditDates(day_block: day_block)
                } else {
                    DispatchQueue.main.async(execute: {
                        self.resultLabel.text = setEstateLocale(name: "CANNOT_SELECT_THIS_DATE")
                        self.resultLabel.textColor = COLOR_APP_RED
                        self.cancelEditButton.isHidden = false
                    })
                }
            } else {
                if (
                    day_block["is_blocking_date"] as! Bool == false &&
                    day_block["is_booking_date"] as! Bool == false
                ) {
                    // Помечаем промежуточные даты
                    self.addEditDates(day_block: day_block)
                } else {
                    DispatchQueue.main.async(execute: {
                        self.resultLabel.text = setEstateLocale(name: "CANNOT_SELECT_THIS_DATE")
                        self.resultLabel.textColor = COLOR_APP_RED
                        self.cancelEditButton.isHidden = false
                    })
                }
            }
        } else {
            // Заново начинается режим редактирования
            self.freeEditDates()
        }
    }
    
    func addEditDates(day_block: [String: Any]) {
        ProgressHUD.show()
        
        let language = Language()
        let locale = Locale(identifier: language.getCurrentLanguage(default_language: DEFAULT_LOCALE))
        
        let calendar = Calendar(identifier: .gregorian)
        
        let format_date_month_day = DateFormatter()
        format_date_month_day.locale = locale
        format_date_month_day.dateFormat = "dd.MM.yyyy"
        
        // Первая дата
        let first_date_str = self.edit_dates[0]
        let first_date = format_date_month_day.date(from: first_date_str)
        
        // Последняя дата
        let last_date_str = day_block["date"] as! String
        let last_date = format_date_month_day.date(from: last_date_str)
        
        if last_date! < first_date! {
            self.freeEditDates()
            DispatchQueue.main.async(execute: {
                self.resultLabel.text = setEstateLocale(name: "CANNOT_SELECT_THIS_DATE")
                self.resultLabel.textColor = COLOR_APP_RED
            })
            ProgressHUD.dismiss()
            return
        }
        
        if first_date_str != last_date_str {
            var between_date = first_date
            between_date = calendar.date(byAdding: .day, value: 1, to: between_date!)
            repeat {
                self.edit_dates.append(format_date_month_day.string(from: between_date!))
                between_date = calendar.date(byAdding: .day, value: 1, to: between_date!)
            } while between_date! <= last_date!
        }
        
        self.refreshMonths()
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "CALENDAR")
            self.resultLabel.text = setEstateLocale(name: "SELECT_DATE")
            
            self.cancelEditButton.setTitle(setEstateLocale(name: "TO_CANCEL"), for: .normal)
        })
    }
    
    func getWeekDayNameByIndex(
        index: Int,
        format: String,
        locale: String
    ) -> String {
        let today = Date()
        var week_day: Date {
            let gregorian = Calendar(identifier: .gregorian)
            let week_day = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))
            return gregorian.date(byAdding: .day, value: index, to: week_day!)!
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        dateFormatter.locale = Locale(identifier: locale)
        let day_name = dateFormatter.string(from: week_day)
        return day_name
    }

    func refreshMonths() {
        if self.can_refresh == false {
            return
        }
        self.can_refresh = false
        
        ProgressHUD.show()
        
        let now = Date()
        
        let language = Language()
        let locale = Locale(identifier: language.getCurrentLanguage(default_language: DEFAULT_LOCALE))
        
        let format_date_year_base = DateFormatter()
        format_date_year_base.locale = locale
        format_date_year_base.dateFormat = "yyyy"
        
        let format_date_month_digit = DateFormatter()
        format_date_month_digit.locale = locale
        format_date_month_digit.dateFormat = "M"
        
        let format_date_month_day_digit = DateFormatter()
        format_date_month_day_digit.locale = locale
        format_date_month_day_digit.dateFormat = "d"

        let format_date_month_day = DateFormatter()
        format_date_month_day.locale = locale
        format_date_month_day.dateFormat = "dd.MM.yyyy"
        
        let format_date_month_base = DateFormatter()
        format_date_month_base.locale = locale
        format_date_month_base.dateFormat = "MM.yyyy"
        
        let format_date_month_name = DateFormatter()
        format_date_month_name.locale = locale
        format_date_month_name.dateFormat = "MMMM yyyy"

        let calendar = Calendar(identifier: .gregorian)
        var dateComponents = calendar.dateComponents([], from: now)
        dateComponents.hour = 0
        dateComponents.minute = 0
        dateComponents.second = 0
        
        var current_year_int = Int(format_date_year_base.string(from: now))
        var current_month_int = Int(format_date_month_digit.string(from: now))
        let today_int = Int(format_date_month_day_digit.string(from: now))

        dateComponents.day = today_int
        dateComponents.month = current_month_int
        dateComponents.year = current_year_int
        let today = calendar.date(from: dateComponents)
        
        let estate = Estate()
        estate.getRentOutItemCalendarFromServer(
            activity: self,
            id: String(self.item_id!),
            params: "",
            success: { calendar_data in
                
                self.booking_dates = calendar_data["booking_dates"] as? Array<[String: Any]>
                self.blocked_dates = calendar_data["blocked_dates"] as? Array<[String: Any]>
                
                self.LIST = Array<[String: Any]>()
                
                var has_error = false
                for _ in 0...self.MONTH_COUNT - 1 {
                    
                    dateComponents.day = 1
                    dateComponents.month = current_month_int
                    dateComponents.year = current_year_int
                    // Текущая дата
                    var currentDate: Date?
                    // Первая дата месяца
                    let firstDate = calendar.date(from: dateComponents)
                    // Количество дней в месяце
                    let daysCount = calendar.range(of: .day, in: .month, for: firstDate!)!.count
                    // Последняя дата месяца
                    dateComponents.day = daysCount
                    dateComponents.month = current_month_int
                    dateComponents.year = current_year_int

                    // Месяц с сервера
                    let month_base = format_date_month_base.string(from: firstDate!)
                    // Заголовок месяца
                    let month_name = format_date_month_name.string(from: firstDate!)
                    var month_cell = [String: Any]()
                    month_cell["cell"] = "month_cell"
                    month_cell["height"] = CGFloat(0)
                    month_cell["name"] = month_name
                    month_cell["base"] = month_base
                    
                    self.LIST.append(month_cell)
                    
                    // Недели
                    var days_before: Int = 0
                    let week_day = calendar.component(.weekday, from: firstDate!) - 1
                    switch week_day {
                    case 1:
                        // 1 - Понедельник
                        days_before = 0
                        break
                    case 2:
                        // 2 - Вторник
                        days_before = 1
                        break
                    case 3:
                        // 3 - Среда
                        days_before = 2
                        break
                    case 4:
                        // 4 - Четверг
                        days_before = 3
                        break
                    case 5:
                        // 5 - Пятница
                        days_before = 4
                        break
                    case 6:
                        // 6 - Суббота
                        days_before = 5
                        break
                    case 0:
                        // 0 - Воскресенье
                        days_before = 6
                        break
                    default:
                        break
                    }
                    let div = Int((daysCount + days_before) / 7)
                    let mod = (daysCount + days_before) % 7
                    let week_count = mod > 0 ? div + 1 : div
                    
                    // Текущая дата
                    var current_month_day = 1
                    if week_count > 0 {
                        for i in 0...week_count - 1 {
                            var week_cell = [String: Any]()
                            week_cell["cell"] = "week_cell"
                            week_cell["height"] = CGFloat(0)
                            week_cell["month_int"] = current_month_int
                            week_cell["month_base"] = month_base
                            week_cell["month_name"] = month_name
                            week_cell["week_index"] = i
                            
                            // Понедельник
                            var monday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 1 {
                                monday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                monday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                monday["label"] = ""
                                monday["date"] = ""
                            }
                            if currentDate! < today! {
                                monday["before_today"] = true
                            } else {
                                monday["before_today"] = false
                            }
                            if currentDate! == today! {
                                monday["today"] = true
                            } else {
                                monday["today"] = false
                            }
                            monday["is_booking_date"] = false
                            monday["is_blocking_date"] = false
                            monday["is_edit_date"] = false
                            monday["is_edit_edge_date"] = false
                            monday["has_error"] = false
                            
                            // Вторник
                            var tuesday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 2 {
                                tuesday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                tuesday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                tuesday["label"] = ""
                                tuesday["date"] = ""
                            }
                            if currentDate! < today! {
                                tuesday["before_today"] = true
                            } else {
                                tuesday["before_today"] = false
                            }
                            if currentDate! == today! {
                                tuesday["today"] = true
                            } else {
                                tuesday["today"] = false
                            }
                            tuesday["is_booking_date"] = false
                            tuesday["is_blocking_date"] = false
                            tuesday["is_edit_date"] = false
                            tuesday["is_edit_edge_date"] = false
                            tuesday["has_error"] = false
                            
                            // Среда
                            var wednesday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 3 {
                                wednesday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                wednesday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                wednesday["label"] = ""
                                wednesday["date"] = ""
                            }
                            if currentDate! < today! {
                                wednesday["before_today"] = true
                            } else {
                                wednesday["before_today"] = false
                            }
                            if currentDate! == today! {
                                wednesday["today"] = true
                            } else {
                                wednesday["today"] = false
                            }
                            wednesday["is_booking_date"] = false
                            wednesday["is_blocking_date"] = false
                            wednesday["is_edit_date"] = false
                            wednesday["is_edit_edge_date"] = false
                            wednesday["has_error"] = false
                            
                            // Четверг
                            var thursday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 4 {
                                thursday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                thursday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                thursday["label"] = ""
                                thursday["date"] = ""
                            }
                            if currentDate! < today! {
                                thursday["before_today"] = true
                            } else {
                                thursday["before_today"] = false
                            }
                            if currentDate! == today! {
                                thursday["today"] = true
                            } else {
                                thursday["today"] = false
                            }
                            thursday["is_booking_date"] = false
                            thursday["is_blocking_date"] = false
                            thursday["is_edit_date"] = false
                            thursday["is_edit_edge_date"] = false
                            thursday["has_error"] = false
                            
                            // Пятница
                            var friday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 5 {
                                friday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                friday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                friday["label"] = ""
                                friday["date"] = ""
                            }
                            if currentDate! < today! {
                                friday["before_today"] = true
                            } else {
                                friday["before_today"] = false
                            }
                            if currentDate! == today! {
                                friday["today"] = true
                            } else {
                                friday["today"] = false
                            }
                            friday["is_booking_date"] = false
                            friday["is_blocking_date"] = false
                            friday["is_edit_date"] = false
                            friday["is_edit_edge_date"] = false
                            friday["has_error"] = false
                            
                            // Суббота
                            var saturday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 6 {
                                saturday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                saturday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                saturday["label"] = ""
                                saturday["date"] = ""
                            }
                            if currentDate! < today! {
                                saturday["before_today"] = true
                            } else {
                                saturday["before_today"] = false
                            }
                            if currentDate! == today! {
                                saturday["today"] = true
                            } else {
                                saturday["today"] = false
                            }
                            saturday["is_booking_date"] = false
                            saturday["is_blocking_date"] = false
                            saturday["is_edit_date"] = false
                            saturday["is_edit_edge_date"] = false
                            saturday["has_error"] = false
                            
                            // Воскресенье
                            var sunday = [String: Any]()
                            dateComponents.day = current_month_day
                            dateComponents.month = current_month_int
                            dateComponents.year = current_year_int
                            currentDate = calendar.date(from: dateComponents)
                            if calendar.component(.weekday, from: currentDate!) - 1 == 0 {
                                sunday["label"] = format_date_month_day_digit.string(from: currentDate!)
                                sunday["date"] = format_date_month_day.string(from: currentDate!)
                                if current_month_day < daysCount {
                                    current_month_day = current_month_day + 1
                                }
                            } else {
                                sunday["label"] = ""
                                sunday["date"] = ""
                            }
                            if currentDate! < today! {
                                sunday["before_today"] = true
                            } else {
                                sunday["before_today"] = false
                            }
                            if currentDate! == today! {
                                sunday["today"] = true
                            } else {
                                sunday["today"] = false
                            }
                            sunday["is_booking_date"] = false
                            sunday["is_blocking_date"] = false
                            sunday["is_edit_date"] = false
                            sunday["is_edit_edge_date"] = false
                            sunday["has_error"] = false
                            
                            // Проверяем дни на забронированность
                            if self.booking_dates!.count > 0 {
                                for i in 0...self.booking_dates!.count - 1 {
                                    if month_base == self.booking_dates![i]["month"] as! String {
                                        let days = self.booking_dates![i]["days"] as! Array<String>
                                        if days.count > 0 {
                                            for j in 0...days.count - 1 {
                                                if monday["date"] as! String == days[j] {
                                                    monday["is_booking_date"] = true
                                                }
                                                if tuesday["date"] as! String == days[j] {
                                                    tuesday["is_booking_date"] = true
                                                }
                                                if wednesday["date"] as! String == days[j] {
                                                    wednesday["is_booking_date"] = true
                                                }
                                                if thursday["date"] as! String == days[j] {
                                                    thursday["is_booking_date"] = true
                                                }
                                                if friday["date"] as! String == days[j] {
                                                    friday["is_booking_date"] = true
                                                }
                                                if saturday["date"] as! String == days[j] {
                                                    saturday["is_booking_date"] = true
                                                }
                                                if sunday["date"] as! String == days[j] {
                                                    sunday["is_booking_date"] = true
                                                }
                                            }
                                        }
                                        
                                        break
                                    }
                                }
                            }
                            
                            // Проверяем дни на заблокированность
                            if self.blocked_dates!.count > 0 {
                                for i in 0...self.blocked_dates!.count - 1 {
                                    if month_base == self.blocked_dates![i]["month"] as! String {
                                        let days = self.blocked_dates![i]["days"] as! Array<String>
                                        if days.count > 0 {
                                            for j in 0...days.count - 1 {
                                                if monday["date"] as! String == days[j] {
                                                    monday["is_blocking_date"] = true
                                                }
                                                if tuesday["date"] as! String == days[j] {
                                                    tuesday["is_blocking_date"] = true
                                                }
                                                if wednesday["date"] as! String == days[j] {
                                                    wednesday["is_blocking_date"] = true
                                                }
                                                if thursday["date"] as! String == days[j] {
                                                    thursday["is_blocking_date"] = true
                                                }
                                                if friday["date"] as! String == days[j] {
                                                    friday["is_blocking_date"] = true
                                                }
                                                if saturday["date"] as! String == days[j] {
                                                    saturday["is_blocking_date"] = true
                                                }
                                                if sunday["date"] as! String == days[j] {
                                                    sunday["is_blocking_date"] = true
                                                }
                                            }
                                        }
                                        break
                                    }
                                }
                            }
                            
                            // Проверяем дни на редактируемость
                            if self.edit_dates.count > 0 {
                                for i in 0...self.edit_dates.count - 1 {
                                    if (
                                        i == 0 ||
                                        i == self.edit_dates.count - 1
                                    ) {
                                        if monday["date"] as! String == self.edit_dates[i] {
                                            monday["is_edit_edge_date"] = true
                                        }
                                        if tuesday["date"] as! String == self.edit_dates[i] {
                                            tuesday["is_edit_edge_date"] = true
                                        }
                                        if wednesday["date"] as! String == self.edit_dates[i] {
                                            wednesday["is_edit_edge_date"] = true
                                        }
                                        if thursday["date"] as! String == self.edit_dates[i] {
                                            thursday["is_edit_edge_date"] = true
                                        }
                                        if friday["date"] as! String == self.edit_dates[i] {
                                            friday["is_edit_edge_date"] = true
                                        }
                                        if saturday["date"] as! String == self.edit_dates[i] {
                                            saturday["is_edit_edge_date"] = true
                                        }
                                        if sunday["date"] as! String == self.edit_dates[i] {
                                            sunday["is_edit_edge_date"] = true
                                        }
                                    } else {
                                        if monday["date"] as! String == self.edit_dates[i] {
                                            monday["is_edit_date"] = true
                                        }
                                        if tuesday["date"] as! String == self.edit_dates[i] {
                                            tuesday["is_edit_date"] = true
                                        }
                                        if wednesday["date"] as! String == self.edit_dates[i] {
                                            wednesday["is_edit_date"] = true
                                        }
                                        if thursday["date"] as! String == self.edit_dates[i] {
                                            thursday["is_edit_date"] = true
                                        }
                                        if friday["date"] as! String == self.edit_dates[i] {
                                            friday["is_edit_date"] = true
                                        }
                                        if saturday["date"] as! String == self.edit_dates[i] {
                                            saturday["is_edit_date"] = true
                                        }
                                        if sunday["date"] as! String == self.edit_dates[i] {
                                            sunday["is_edit_date"] = true
                                        }
                                    }
                                }
                            }

                            if self.edit_dates.count > 0 {
                                for i in 0...self.edit_dates.count - 1 {
                                    if monday["date"] as! String == self.edit_dates[i] {
                                        
                                        if self.edit_mode == "block" {
                                            if (
                                                monday["is_blocking_date"] as! Bool ||
                                                monday["is_booking_date"] as! Bool
                                            ) {
                                                monday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if monday["is_blocking_date"] as! Bool == false {
                                                monday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                    if tuesday["date"] as! String == self.edit_dates[i] {
                                        if self.edit_mode == "block" {
                                            if (
                                                tuesday["is_blocking_date"] as! Bool ||
                                                tuesday["is_booking_date"] as! Bool
                                            ) {
                                                tuesday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if tuesday["is_blocking_date"] as! Bool == false {
                                                tuesday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                    if wednesday["date"] as! String == self.edit_dates[i] {
                                        if self.edit_mode == "block" {
                                            if (
                                                wednesday["is_blocking_date"] as! Bool ||
                                                wednesday["is_booking_date"] as! Bool
                                            ) {
                                                wednesday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if wednesday["is_blocking_date"] as! Bool == false {
                                                wednesday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                    if thursday["date"] as! String == self.edit_dates[i] {
                                        if self.edit_mode == "block" {
                                            if (
                                                thursday["is_blocking_date"] as! Bool ||
                                                thursday["is_booking_date"] as! Bool
                                            ) {
                                                thursday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if thursday["is_blocking_date"] as! Bool == false {
                                                thursday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                    if friday["date"] as! String == self.edit_dates[i] {
                                        if self.edit_mode == "block" {
                                            if (
                                                friday["is_blocking_date"] as! Bool ||
                                                friday["is_booking_date"] as! Bool
                                            ) {
                                                friday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if friday["is_blocking_date"] as! Bool == false {
                                                friday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                    if saturday["date"] as! String == self.edit_dates[i] {
                                        if self.edit_mode == "block" {
                                            if (
                                                saturday["is_blocking_date"] as! Bool ||
                                                saturday["is_booking_date"] as! Bool
                                            ) {
                                                saturday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if saturday["is_blocking_date"] as! Bool == false {
                                                saturday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                    if sunday["date"] as! String == self.edit_dates[i] {
                                        if self.edit_mode == "block" {
                                            if (
                                                sunday["is_blocking_date"] as! Bool ||
                                                sunday["is_booking_date"] as! Bool
                                            ) {
                                                sunday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                        if self.edit_mode == "unblock" {
                                            if sunday["is_blocking_date"] as! Bool == false {
                                                sunday["has_error"] = true
                                                has_error = true
                                            }
                                        }
                                    }
                                }
                            }
                            
                            week_cell["monday"] = monday
                            week_cell["tuesday"] = tuesday
                            week_cell["wednesday"] = wednesday
                            week_cell["thursday"] = thursday
                            week_cell["friday"] = friday
                            week_cell["saturday"] = saturday
                            week_cell["sunday"] = sunday

                            self.LIST.append(week_cell)
                        }
                    }
                    
                    current_month_int = current_month_int! + 1
                    if current_month_int! > 12 {
                        current_month_int = 1
                        current_year_int = current_year_int! + 1
                    }
                }
                
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                })
                
                if (
                    self.edit_mode != "" &&
                    self.click_day_count == 2
                ) {
                    DispatchQueue.main.async(execute: {
                        if has_error {
                            self.resultLabel.text = setEstateLocale(name: "CANNOT_SELECT_THIS_DATE")
                            self.resultLabel.textColor = COLOR_APP_RED
                            self.cancelEditButton.isHidden = false
                        } else {
                            var result = ""
                            if self.edit_dates.count > 0 {
                                result = self.edit_dates[0] + " - " + self.edit_dates[self.edit_dates.count - 1]
                            }
                            
                            if self.edit_dates.count > 0 {
                                self.resultLabel.text = result
                                self.resultLabel.textColor = COLOR_APP_TEXT_DARK
                                self.cancelEditButton.isHidden = true
                                
                                var alert_text = ""
                                if self.edit_mode == "block" {
                                    alert_text = setEstateLocale(name: "ALERT_CALENDAR_LOCK")
                                } else {
                                    alert_text = setEstateLocale(name: "ALERT_CALENDAR_UNLOCK")
                                }
                                
                                let alert = UIAlertController(
                                    title: setEstateLocale(name: "WARNING"),
                                    message: alert_text,
                                    preferredStyle: .alert
                                )
                                let yesAction = UIAlertAction(
                                    title: setEstateLocale(name: "YES"),
                                    style: .default,
                                    handler: { _ in
                                        alert.dismiss(animated: true)
                                        
                                        if self.edit_mode == "block" {
                                            self.sendLockEditDates()
                                        } else {
                                            self.sendUnlockEditDates()
                                        }
                                    }
                                )
                                let noAction = UIAlertAction(
                                    title: setEstateLocale(name: "NO"),
                                    style: .cancel,
                                    handler: { _ in
                                        alert.dismiss(animated: true)
                                        self.freeEditDates()
                                    }
                                )
                                alert.addAction(yesAction)
                                alert.addAction(noAction)
                                self.present(alert, animated: true, completion: nil)
                            }
                        }
                    })
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
                self.can_refresh = true
            }
        )
    }
    
    func sendLockEditDates() {
        var json_request = [String: Any]()
        json_request["dates"] = self.edit_dates
        let estate = Estate()
        estate.getRentOutItemCalendarLockFromServer(
            activity: self,
            id: String(self.item_id!),
            params: json_request,
            success: { lock_data in
                self.freeEditDates()
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func sendUnlockEditDates() {
        var json_request = [String: Any]()
        json_request["dates"] = self.edit_dates
        let estate = Estate()
        estate.getRentOutItemCalendarUnlockFromServer(
            activity: self,
            id: String(self.item_id!),
            params: json_request,
            success: { unlock_data in
                self.freeEditDates()
            },
            error: { error in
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
        case "month_cell":
            (cell as! EstateRentOutCalendarMonthNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "week_cell":
            (cell as! EstateRentOutCalendarWeekCell).refreshField(field: row, index: indexPath.row, vc: self)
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
