//
//  NBKMaskTextField.swift
//  client
//
//  Created by Nurlan Baimbetov on 25.03.2023.
//

import UIKit

@IBDesignable class NBKMaskTextField: UITextField {
    
    private var maxNumberCount = 10
    private var regex: NSRegularExpression!
    
    public var regexOption: NSRegularExpression.Options = .caseInsensitive {
        didSet {
            self.regex = try! NSRegularExpression(pattern: self.regexString, options: self.regexOption)
        }
    }
    
    @IBInspectable var maskString: String = "{+7}([000])[000]-[00]-[00]" {
        didSet {
            self.regex = try! NSRegularExpression(pattern: self.regexString, options: self.regexOption)
        }
        
    }
    
    @IBInspectable var maskTemplate: String = "XXXXXXXXXX" {
        didSet {
            self.regex = try! NSRegularExpression(pattern: self.regexString, options: self.regexOption)
        }
    }
    
    @IBInspectable var regexString: String = "[\\+\\s-\\(\\)]" {
        didSet {
            self.regex = try! NSRegularExpression(pattern: self.regexString, options: self.regexOption)
        }
    }

    public func initMask() {
        
    }
    
    public func format(phoneNumber: String, shouldRemoveLastDigit: Bool) -> String {
        
        let range = NSString(string: phoneNumber).range(of: phoneNumber)
        var number = self.regex.stringByReplacingMatches(in: phoneNumber, options: [], range: range, withTemplate: "")
        
        if number.count > maxNumberCount {
            let maxIndex = number.index(number.startIndex, offsetBy: maxNumberCount)
            number = String(number[number.startIndex..<maxIndex])
        }
        
        if shouldRemoveLastDigit {
            let maxIndex = number.index(number.startIndex, offsetBy: number.count - 1)
            number = String(number[number.startIndex..<maxIndex])
        }
        
        //let maxIndex = number.index(number.startIndex, offsetBy: number.count)
        //let gerRange = number.startIndex..<maxIndex
        
        let prefix = self.maskString.slice(from: "{", to: "}")
        
        return prefix ?? "" + number
    }
}
