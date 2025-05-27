//
//  RealtyMainSectionWithPointCell.swift
//  client
//
//  Created by Ualikhan Sabden on 26.12.2023.
//

import UIKit
import RippleEffect
import ProgressHUD

class RealtyMainSectionWithPointCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    var filters_short: [[String : Any]] = []
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var sectionNameLabel: UILabel!
    @IBOutlet weak var sectionButton: MKButton!
    @IBAction func sectionButton_Click(_ sender: Any) {
        GloVar.shared.delay(sectionButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                print(self.realtyType)
                
                GloVar.shared.estate_back_active = true
                
                if self.realtyType == .sales {
                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "RealtyMainVC") as? RealtyMainViewController
                    
                    
                    vc!.loadToBuyPage()
                    
                    let value = self.realtyType == .daily ? 10 : 11
                    
                    
                    do {
                        self.filters_short = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_REALTY_TO_BUY_FILTER_SHORT, def: "[]"))
                    } catch {
                        self.filters_short = Array<[String: Any]>()
                    }
                    
                    if self.filters_short.count > 0 {
                        for i in 0...self.filters_short.count - 1 {
                            if let key = self.filters_short[i]["key"] as? String, key == "rent" {
                                self.filters_short[i]["value"] = value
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
                } else {
                    
                    
                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                    
                    
                    vc!.loadToRentPage()
                    
                    let value = self.realtyType == .daily ? 10 : 11
                    
                    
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
                }
            })
        }
    }

    
    func refreshField(field: [String: Any], index: Int, vc: UIViewController) {

        DispatchQueue.main.async(execute: {
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            self.collectionView.register(UINib(nibName: "RealtyPointItemCell", bundle: nil), forCellWithReuseIdentifier: "realty_point_item_cell")
            self.collectionView.register(UINib(nibName: "RealtyShowAllCell", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "realty_show_all_cell")
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
            }
            
            self.field = field["section"] as? [String : Any]
            self.index = index
            self.vc = vc
            
//            self.realtyType = field["type"] as! RealtyType
            
            //  Мурат    недвижимость
            
            
            
            self.POINT_LIST = field["point_list"] as! [MainRealtyItem]
            //self.collectionView.reloadData()
            
            self.sectionNameLabel.text = "Недвижимость"//self.realtyType.localizedString Мурат
            self.collectionView.reloadData()
            
        })
        
    }
    
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: UIViewController?
    var POINT_LIST = [MainRealtyItem]()
    var can_refresh = true
    var realtyType: RealtyType = .daily
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.POINT_LIST.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 300, height: 206)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        return CGSize(width: 130, height: 206)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "realty_point_item_cell", for: indexPath) as? RealtyPointItemCell
        
        cell?.refreshField(
            field: self.POINT_LIST[indexPath.item],
            index: indexPath.item,
            vc: self.vc!,
            type: realtyType
        )

        return cell!

    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionFooter {
            guard !self.POINT_LIST.isEmpty else {
                        return UICollectionReusableView()
                    }
            
            let footerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "realty_show_all_cell", for: indexPath) as! RealtyShowAllCell
            footerView.refreshField(field: self.POINT_LIST[indexPath.item],
                                    index: indexPath.item,
                                    vc: self.vc!,
                                    type: realtyType)
            return footerView
        }
        return UICollectionReusableView()
        
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }

        let currentOffset = self.collectionView.contentOffset.x
        let maximumOffset = self.collectionView.contentSize.width - self.collectionView.frame.size.width
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.collectionView.contentOffset.x > 0 {
        }
    }
}
