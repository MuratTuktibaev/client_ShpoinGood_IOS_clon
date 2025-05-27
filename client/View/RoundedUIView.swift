//
//  RoundedUIView.swift
//  admin
//
//  Created by Nurlan on 16/2/2019.
//  Copyright © 2019 nbk. All rights reserved.
//

import UIKit

@IBDesignable class RoundedUIView: UIView {
    
    @IBInspectable var borderColor: UIColor = UIColor.white {
        didSet {
            self.layer.borderColor = borderColor.cgColor
        }
    }
    
    @IBInspectable var borderWidth: CGFloat = 2.0 {
        didSet {
            self.layer.borderWidth = borderWidth
        }
    }

    @IBInspectable var cornerRadius: CGFloat = 0.0 {
        didSet {
            self.layer.cornerRadius = cornerRadius
        }
    }
}
