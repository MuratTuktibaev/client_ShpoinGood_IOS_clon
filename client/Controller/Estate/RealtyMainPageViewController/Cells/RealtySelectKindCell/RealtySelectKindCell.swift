//
//  RealtySelectKindCell.swift
//  client
//
//  Created by Ualikhan Sabden on 27.12.2023.
//

import UIKit
import RippleEffect
import ProgressHUD

class RealtySelectKindCell: UITableViewCell {
    @IBOutlet weak var rentTitleLabel: UILabel!
    @IBOutlet weak var saleTitleLabel: UILabel!
    
    var filters_short: [[String : Any]] = []
    @IBOutlet weak var rentClickButton: MKButton!
    @IBAction func rentClickButton_Click(_ sender: Any) {
        GloVar.shared.delay(rentClickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Раздел аренды
                GloVar.shared.estate_back_active = true
                
                
                if self.vc!.current_country["has_estate"] as! Bool {
                    let vc = self.vc!.myStoryboard.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                    
                    
                    vc!.loadToRentPage()
                    
                    do {
                        self.filters_short = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, def: "[]"))
                    } catch {
                        self.filters_short = Array<[String: Any]>()
                    }
                    
                    if self.filters_short.count > 0 {
                        for i in 0...self.filters_short.count - 1 {
                            if let key = self.filters_short[i]["key"] as? String, key == "rent" {
                                GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: array_to_json_str(from: self.filters_short)!)
                                break
                            }
                        }
                    }
                    
                    
                    self.vc!.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        
                        }
                    )
                }
            })
        }
    }
    
    @IBOutlet weak var saleClickButton: MKButton!
    @IBAction func saleClickButton_Click(_ sender: Any) {
        GloVar.shared.delay(saleClickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Раздел Продажи
                GloVar.shared.estate_back_active = true
                
                if self.vc!.current_country["has_estate"] as! Bool {
                    let vc = self.vc!.myStoryboard.instantiateViewController(withIdentifier: "RealtyMainVC") as? RealtyMainViewController
                    
                    
                    vc!.loadToBuyPage()
                    

                    do {
                        self.filters_short = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_REALTY_TO_BUY_FILTER_SHORT, def: "[]"))
                    } catch {
                        self.filters_short = Array<[String: Any]>()
                    }
                    
                    if self.filters_short.count > 0 {
                        for i in 0...self.filters_short.count - 1 {
                            if let key = self.filters_short[i]["key"] as? String, key == "rent" {
                                GloVar.shared.setPref(key: PREF_REALTY_TO_BUY_FILTER_SHORT, value: array_to_json_str(from: self.filters_short)!)
                                break
                            }
                        }
                    }
                    
                    
                    self.vc!.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        }
    }
    
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyMainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.rentTitleLabel.text = setEstateLocale(name: "RENT")
            self.saleTitleLabel.text = setEstateLocale(name: "SALE")
        })
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyMainPageViewController?
}

