//
//  VelosharingCancelWithReasonVC.swift
//  client
//
//  Created by Ualikhan Sabden on 13.10.2024.
//

import UIKit
import SnapKit
import PanModal
class VelosharingCancelWithReasonVC: UIViewController, UITextViewDelegate {
    
    var didNeedCancel: ((String) -> ())?
    
    var panScrollable: UIScrollView?
    
    var height: CGFloat = 350
    
    weak var textView: CustomTextInputView!
    weak var cancelButton: UIButton!
    weak var yesButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        hideKeyboardWhenTappedAround()
        setupUIForView()
        textView.textView.delegate = self
        cancelButton.addAction { [ weak self ] in
            self?.dismiss(animated: true)
        }
        
        yesButton.addAction { [weak self] in
            self?.dismiss(animated: true)
            self?.didNeedCancel?(self?.textView.textView.text ?? "")
        }
    }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: text)
        
        return newText.count <= 250
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        self.textView.tfPlaceHolderLabel.isHidden = true
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        self.textView.tfPlaceHolderLabel.isHidden = textView.text.count > 0
    }
}

//UI
extension VelosharingCancelWithReasonVC {
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeAlertView()
    }
    
    private func makeAlertView() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        titleLabel.textColor = .appColorTextDark
        titleLabel.numberOfLines = 0
        titleLabel.text = setLocale(name: "WARNING")
        
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        let subtitleLabel = UILabel()
        subtitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        subtitleLabel.textColor = .appColorTextMiddle
        subtitleLabel.numberOfLines = 0
        subtitleLabel.text = setLocale(name: "ALERT_CANCEL")
        
        view.addSubview(subtitleLabel)
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        let textView = CustomTextInputView()
        textView.placeHolderText = setLocale(name: "REASON_FOR_CANCELLATION")
        
        view.addSubview(textView)
        textView.snp.makeConstraints { make in
            make.top.equalTo(subtitleLabel.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(130)
        }
        self.textView = textView
        
        let yesButton = UIButton()
        yesButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        yesButton.setTitle(setLocale(name: "YES"), for: .normal)
        yesButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        yesButton.backgroundColor = .appColorPurple
        yesButton.clipsToBounds = true
        yesButton.layer.cornerRadius = 12
        
        view.addSubview(yesButton)
        yesButton.snp.makeConstraints { make in
            make.top.equalTo(textView.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(51)
        }
        self.yesButton = yesButton
        
        let cancelButton = UIButton()
        cancelButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        cancelButton.setTitle(setLocale(name: "TO_CANCEL"), for: .normal)
        cancelButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        cancelButton.backgroundColor = .appColorPurple
        cancelButton.clipsToBounds = true
        cancelButton.layer.cornerRadius = 12
        
        view.addSubview(cancelButton)
        cancelButton.snp.makeConstraints { make in
            make.top.equalTo(yesButton.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(51)
        }
        self.cancelButton = cancelButton
    }
    
}



extension VelosharingCancelWithReasonVC: PanModalPresentable {
    
    var allowsDragToDismiss: Bool {
        return true
    }
    
    var cornerRadius: CGFloat {
        return 12
    }
    
    var longFormHeight: PanModalHeight {
        return shortFormHeight
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(height)
    }
    
    var anchorModalToLongForm: Bool {
        return false
    }
    
    var showDragIndicator: Bool {
        return true
    }
    
    var isHapticFeedbackEnabled: Bool {
        return true
    }

    func update(size: CGFloat) {
        self.height = size
        panModalSetNeedsLayoutUpdate()
        panModalTransition(to: .longForm)
    }
    
}

import UIKit

class CustomTextInputView: UIView {
    
    var placeHolderText = ""
    var needPlaceHolder = true
    
    @IBInspectable var setPlaceholder: String {
        get{
            return placeHolderText
        }
        set(str){
            placeHolderText = str
        }
    }
    
    @IBInspectable var showPlaceholder: Bool {
        get{
            return needPlaceHolder
        }
        set(nph){
            needPlaceHolder = nph
        }
    }
    
    lazy var cornerView: UIView = {
        let v = UIView()
        v.clipsToBounds = true
        v.layer.masksToBounds = true
        v.layer.cornerRadius = 24
        v.layer.borderWidth = 0.5
        v.layer.borderColor = UIColor.appColorLightGrey.cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    lazy var tfPlaceHolderLabel: UILabel = {
        let l           = UILabel()
        l.text          = placeHolderText
        l.font          = UIFont(name: "Rubik-Regular", size: 16)
        l.textColor     = UIColor.appColorTextMiddle
        l.numberOfLines = 0
        l.isHidden = !needPlaceHolder
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    lazy var textView: UITextView = {
        let tv                   = UITextView()
        tv.textContainerInset    = UIEdgeInsets(top: 14, left: 0, bottom: 0, right: 0)
        tv.isScrollEnabled       = true
        tv.font                  = UIFont(name: "Rubik-Regular", size: 16)
        tv.textColor             = UIColor.appColorTextDark
        tv.textContainer.lineBreakMode = .byClipping
        tv.textContainer.maximumNumberOfLines = 250
        tv.textContainer.widthTracksTextView = true
        tv.textContainer.lineFragmentPadding = 0
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    override func layoutSubviews() {
        setupInputView()
    }

    private func setupInputView() {
        //MARK: Text Input Setup
        addSubview(cornerView)
        cornerView.snp.makeConstraints({ make in
            make.edges.equalToSuperview()
        })
        
        cornerView.addSubview(textView)
        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 10, left: 12, bottom: 8, right: 12))
        }
        
        cornerView.addSubview(tfPlaceHolderLabel)
        tfPlaceHolderLabel.snp.makeConstraints { make in
            make.top.equalTo(textView.snp.top).offset(12)
            make.leading.equalToSuperview().offset(12)
            make.trailing.greaterThanOrEqualToSuperview().offset(-12)
        }
        
        
    }
}
