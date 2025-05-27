//
//  RealtyMainNothingEstateCell.swift
//  client
//
//  Created by Ualikhan Sabden on 26.12.2023.
//

import UIKit
import RippleEffect
import ProgressHUD

class RealtyMainNothingEstateCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Раздел аренды
                GloVar.shared.estate_back_active = false
                
                if self.vc!.current_country["has_estate"] as! Bool {
                    
                    do {
                        let countryEstate = CountryEstate()
                        countryEstate.saveCountryList(country_list: array_to_json_str(from: self.vc!.country_list)!)
                        countryEstate.saveCurrentCountry(country: self.vc!.current_country)
                        
                        let language = Language()
                        let lang_str = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE)
                        let lang = try json_str_to_object(string: lang_str)
                        let languageEstate = Language()
                        languageEstate.setCurrentLanguage(language_json: lang)
                    } catch {
                        return
                    }
                    
                    let nc1 = NotificationCenter.default
                    nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)
                    
                    let nc2 = NotificationCenter.default
                    nc2.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN), object: nil, userInfo: nil)
                    
                } else {
                    /*
                    do {
                        let countryEstate = CountryEstate()
                        countryEstate.saveCountryList(country_list: array_to_json_str(from: self.vc!.country_list)!)
                        countryEstate.saveCurrentCountry(country: self.vc!.current_country)
                        
                        let language = Language()
                        let lang_str = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE)
                        let lang = try json_str_to_object(string: lang_str)
                        let languageEstate = Language()
                        languageEstate.setCurrentLanguage(language_json: lang)
                    } catch {
                        return
                    }
                    
                    let nc1 = NotificationCenter.default
                    nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)
                    
                    let nc2 = NotificationCenter.default
                    nc2.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN_PAGE), object: nil, userInfo: nil)
                    */
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ExtraCountryListVC") as! ExtraCountryListViewController
                        vc.mode_type = "estate"
                        vc.from_activity = self.vc!.ACTIVITY_NAME
                        vc.OLD_COUNTRY = self.vc!.current_country
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            })
        }
    }

    
    func refreshField(field: [String: Any], index: Int, vc: RealtyMainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "GO_TO_ESTATE_TITLE") // RENT
            self.descLabel.text = setLocale(name: "GO_TO_ESTATE_DESC") // BOOKING_ESTATE
            self.clickButton.setTitle(setLocale(name: "GO"), for: .normal)
        })
        self.field = field
        self.index = index
        self.estateMainVC = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
    weak var estateMainVC: RealtyMainPageViewController?
}
