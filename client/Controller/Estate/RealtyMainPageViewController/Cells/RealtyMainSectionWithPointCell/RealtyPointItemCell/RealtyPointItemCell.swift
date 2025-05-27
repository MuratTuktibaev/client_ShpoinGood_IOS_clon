//
//  RealtyPointItemCell.swift
//  client
//
//  Created by Ualikhan Sabden on 27.12.2023.
//

import UIKit
import RippleEffect
import ProgressHUD
import InfiniteScrolling
import BonsaiController


class RealtyPointItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.pointImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var pointImage: DownloadableImageView!
    @IBOutlet weak var verifiedBackView: RoundedUIView!
    @IBOutlet weak var verifiedLabel: UILabel!
    @IBOutlet weak var premiumImageView: UIImageView!
    @IBOutlet weak var priceLabel: UILabel!

    @IBOutlet weak var propertiesLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var pointButton: MKButton!
    
    @IBAction func pointButton_Click(_ sender: Any) {
        GloVar.shared.delay(pointButton.rippleDuration) {
            if self.realtyType == .sales {
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "RealtyToBuyItemVC") as? RealtyToBuyItemViewController
                vc!.item_id = self.realtyData?.id
                vc!.secParentVC = self.vc as? RealtyMainPageViewController
                self.vc!.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            } else {
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "EstateToRentItemVC") as? EstateToRentItemViewController
                vc!.item_id = self.realtyData?.id
                vc!.thirdParentVC = self.vc as? MainPageViewController
                    vc!.secParentVC = self.vc as? RealtyMainPageViewController
                    vc!.parentVC = self.vc as? EstateToRentPageViewController
                self.vc!.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            }
        }
    }
    
    @IBOutlet weak var favoriteImage: UIImageView!
    @IBOutlet weak var favoriteButton: MKButton!
    @IBAction func favoriteButton_Click(_ sender: Any) {
        
        GloVar.shared.delay(favoriteButton.rippleDuration) {
            
            var favorite: FavoriteProtocol = FavoriteEstate()
            var favorite_list = favorite.getSavedFavoriteList()
            if self.realtyType == .sales {
                favorite = FavoriteRealty()
                favorite_list = favorite.getSavedFavoriteList()
            }
            
            var in_favorite = false
            var in_favorite_index = -1
            if favorite_list.count > 0 {
                for i in 0...favorite_list.count - 1 {
                    if (
                        favorite_list[i]["id"] as! Int == self.realtyData?.id ?? 0 &&
                        favorite_list[i]["country_id"] as! Int == self.realtyData?.countryId ?? 0
                    ) {
                        in_favorite = true
                        in_favorite_index = i
                        break
                    }
                }
            }
            
            var new_favorite_list = Array<[String: Any]>()
            if in_favorite {
                self.realtyData!.favorite = false
                for j in 0...favorite_list.count - 1 {
                    if j != in_favorite_index {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                DispatchQueue.main.async(execute: {
                    self.favoriteImage.image = UIImage(named: "icon_favorite_unactive.png")
                })
            } else {
                self.realtyData!.favorite = true
                
                if favorite_list.count > 0 {
                    for j in 0...favorite_list.count - 1 {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                new_favorite_list.append(self.realtyData!.toDictionary()!)
                DispatchQueue.main.async(execute: {
                    self.favoriteImage.image = UIImage(named: "icon_favorite_active.png")
                })
            }
            favorite.saveFavoriteList(favorite_list: new_favorite_list)
            if let vc = self.vc as? EstateToRentPageViewController {
                    vc.refreshList(clear: false)
                } else if let vc = self.vc as? RealtyMainPageViewController {
                    vc.refreshPage()
                } else if let vc = self.vc as? MainPageViewController {
                    vc.refreshPage()
                }
            //self.vc!.refreshPage()
        }
    }

    
    func refreshField(field: MainRealtyItem, index: Int, vc: UIViewController, type: RealtyType) {
        self.realtyData = field
        self.vc = vc
        self.realtyType = type
        DispatchQueue.main.async(execute: {
            self.pointImage.layer.cornerRadius = 12
            self.pointImage.layer.masksToBounds = true

            // Картинка
            self.prepareForReuse()
            let frame = CGRect(x: 10, y: 0, width: 280, height: 140)
            if let firstImage = field.images.first {
                self.pointImage.downloadToCollectionView(
                    at: self,
                    urlStr: firstImage!,
                    contentMode: .scaleAspectFill,// Растягивает картинку по ширине contentMode: .scaleAspectFit, сохраняет пропорции
                    no_photo: "no_photo_point",
                    image_frame: frame
                )
            }
            // Цена
            self.priceLabel.text = field.priceLabel

            // Информация
            self.propertiesLabel.text = field.properties.compactMap({ $0 }).joined(separator: " • ")
           
            self.addressLabel.text = field.address
            
            var favorite: FavoriteProtocol = FavoriteEstate()
            var favorite_list = favorite.getSavedFavoriteList()
            if self.realtyType == .sales {
                favorite = FavoriteRealty()
                favorite_list = favorite.getSavedFavoriteList()
            }
            
            var in_favorite = false
            if favorite_list.count > 0 {
                for i in 0...favorite_list.count - 1 {
                    if (
                        favorite_list[i]["id"] as! Int == self.realtyData?.id ?? 0 &&
                        favorite_list[i]["country_id"] as! Int == self.realtyData?.countryId ?? 0
                    ) {
                        in_favorite = true
                        break
                    }
                }
            }
            
            // Проверено
            self.verifiedLabel.text = setEstateLocale(name: "CHECKED")
            if field.verified {
                self.verifiedBackView.isHidden = false
            } else {
                self.verifiedBackView.isHidden = true
            }
            
            // Премиум
            if field.premium {
                self.premiumImageView.isHidden = false
            } else {
                self.premiumImageView.isHidden = true
            }
            
            
            // Избранные
            if in_favorite {
                self.favoriteImage!.image = UIImage(named: "icon_favorite_active.png")
            } else {
                self.favoriteImage!.image = UIImage(named: "icon_favorite_unactive.png")
            }
        })
    }
    
    var index: Int = -1
    
    var realtyData: MainRealtyItem?
    var realtyType: RealtyType = .daily
    weak var vc: UIViewController?
}
