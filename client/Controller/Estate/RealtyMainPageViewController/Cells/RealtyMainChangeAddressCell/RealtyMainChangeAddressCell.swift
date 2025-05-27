//
//  RealtyMainChangeAddressCell.swift
//  client
//
//  Created by Ualikhan Sabden on 26.12.2023.
//

import UIKit
import RippleEffect
import ProgressHUD

class RealtyMainChangeAddressCell: UITableViewCell {
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var addressTextLabel: UILabel!
    @IBOutlet weak var showAddressBottomSheetButton: MKButton!
    @IBAction func showAddressBottomSheetButton_Click(_ sender: Any) {
        GloVar.shared.delay(showAddressBottomSheetButton.rippleDuration) {
            self.vc!.showAddressBottomSheet()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyMainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.addressTextLabel.text = self.field!["address"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
        
        self.flagImage.downloaded(
            from: self.field!["flag"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_offer.png"
        )
    }
    
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyMainPageViewController?
}
