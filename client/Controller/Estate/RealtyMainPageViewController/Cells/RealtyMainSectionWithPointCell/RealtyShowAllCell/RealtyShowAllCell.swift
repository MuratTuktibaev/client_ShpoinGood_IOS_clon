//
//  RealtyShowAllCell.swift
//  client
//
//  Created by Ualikhan Sabden on 28.12.2023.
//

import UIKit
import RippleEffect
import ProgressHUD

class RealtyShowAllCell: UICollectionReusableView {
    
    var filters_short: [[String : Any]] = []
    
    @IBOutlet weak var showAllLabel: UILabel!
    
    @IBOutlet weak var showButton: MKButton!
    @IBAction func showButton_clicked(_ sender: Any) {
        GloVar.shared.delay(showButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.type == .sales {
                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "RealtyMainVC") as? RealtyMainViewController
                    
                    
                    vc!.loadToBuyPage()
                    
                    self.vc!.present(
                        vc!,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                    return
                }
                
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                
                
                vc!.loadToRentPage()
                
                let value = self.type == .daily ? 10 : 11
                

                do {
                    self.filters_short = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, def: "[]"))
                } catch {
                    self.filters_short = Array<[String: Any]>()
                }
                
                if self.filters_short.count > 0 {
                    for i in 0...self.filters_short.count - 1 {
                        if let key = self.filters_short[i]["key"] as? String, key == "rent" {
                            self.filters_short[i]["value"] = value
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
            })
        }
    }
    
    func refreshField(field: MainRealtyItem, index: Int, vc: UIViewController, type: RealtyType) {
        DispatchQueue.main.async(execute: {
            self.showAllLabel.text = setEstateLocale(name: "SHOW_ALL")
            self.type = type
        })
        self.field = field
        self.index = index
        self.vc = vc
        
    }
    
    var type: RealtyType?
    var field: MainRealtyItem?
    var index: Int = -1
    weak var vc: UIViewController?
}


enum RealtyType {
    case daily
    case longTerm
    case sales
    
    var localizedString: String {
            switch self {
            case .daily:
                return setEstateLocale(name: "DAILY")
            case .longTerm:
                return setEstateLocale(name: "LONG_TERM")
            case .sales:
                return setEstateLocale(name: "SALE")
            }
        }
}
