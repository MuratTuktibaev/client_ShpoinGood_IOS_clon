//
//  SunatVC.swift
//  client
//
//  Created by Ualikhan Sabden on 14.06.2024.
//

import UIKit
import SnapKit

class SunatVC: UIViewController {
    
    var sunatData: SunatData?
    
    var didAddSunat: ((SunatData)->())?
    
    private weak var nBarView: NavBarView!
    
    private weak var companyNameLabel: UILabel!
    private weak var companyNameTextField: UITextField!
    
    private weak var dniNameLabel: UILabel!
    private weak var dniNameTextField: UITextField!
    
    private weak var saveButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        self.companyNameTextField.text = sunatData?.name
        self.dniNameTextField.text = sunatData?.number
        
        saveButton.addAction { [weak self] in
            guard let self = self else { return }
            let name = self.companyNameTextField.text ?? ""
            let number = self.dniNameTextField.text ?? ""
            self.didAddSunat?(SunatData(name: name, number: number))
            self.dismiss(animated: true)
        }
    }
    
    
}

//MARK: - UI
extension SunatVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeCompanyNameLabel()
        makeCompanyNameTextField()
        makeDniNameLabel()
        makeDniNameTextField()
        makeSaveButton()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "INVOICE_DATA"),
            leftImage: .iconArrowLeftBlackMini,
            rightImage: nil)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        nBarView.left = { [weak self] in
            self?.dismiss(animated: true)
        }
        
        self.nBarView = nBarView
    }
    
    private func makeCompanyNameLabel() {
        let companyNameLabel = UILabel()
        companyNameLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        companyNameLabel.textColor = UIColor.appColorTextDark
        companyNameLabel.text = setLocale(name: "NAME_OR_ORGANIZATION")
        companyNameLabel.textAlignment = .left
        
        view.addSubview(companyNameLabel)
        companyNameLabel.snp.makeConstraints { make in
            make.top.equalTo(nBarView.snp.bottom).offset(32)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.companyNameLabel = companyNameLabel
    }
    
    private func makeCompanyNameTextField() {
        let companyNameTextField = UITextField()
        companyNameTextField.backgroundColor = UIColor.appColorBack
        companyNameTextField.layer.cornerRadius = 12
        companyNameTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        companyNameTextField.layer.borderWidth = 0.5
        companyNameTextField.clipsToBounds = true

        companyNameTextField.placeholder = setLocale(name: "ENTER_VALUE")
        companyNameTextField.font = UIFont.init(name: "Rubik-Regular", size: 16)
        companyNameTextField.setLeftPaddingPoints(16)
        
        view.addSubview(companyNameTextField)
        companyNameTextField.snp.makeConstraints {
            $0.top.equalTo(companyNameLabel.snp.bottom).offset(15)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(40)
        }
        
        self.companyNameTextField = companyNameTextField
    }
    
    private func makeDniNameLabel() {
        let dniNameLabel = UILabel()
        dniNameLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        dniNameLabel.textColor = UIColor.appColorTextDark
        dniNameLabel.text = setLocale(name: "DNI/RUC")
        dniNameLabel.textAlignment = .left
        
        view.addSubview(dniNameLabel)
        dniNameLabel.snp.makeConstraints {
            $0.top.equalTo(companyNameTextField.snp.bottom).offset(23)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.dniNameLabel = dniNameLabel
    }
    
    private func makeDniNameTextField() {
        let dniNameTextField = UITextField()
        dniNameTextField.backgroundColor = UIColor.appColorBack
        dniNameTextField.layer.cornerRadius = 12
        dniNameTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        dniNameTextField.layer.borderWidth = 0.5
        dniNameTextField.clipsToBounds = true
        
        dniNameTextField.placeholder = setLocale(name: "ENTER_VALUE")
        dniNameTextField.font = UIFont.init(name: "Rubik-Regular", size: 16)
        dniNameTextField.setLeftPaddingPoints(16)
        
        view.addSubview(dniNameTextField)
        dniNameTextField.snp.makeConstraints {
            $0.top.equalTo(dniNameLabel.snp.bottom).offset(15)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(40)
        }
        
        self.dniNameTextField = dniNameTextField
    }
    
    private func makeSaveButton() {
        let saveButton = UIButton()
        saveButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        saveButton.setTitle(setLocale(name: "SAVE"), for: .normal)
        saveButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        saveButton.backgroundColor = .appColorPurple
        saveButton.clipsToBounds = true
        saveButton.layer.cornerRadius = 12
        
        view.addSubview(saveButton)
        saveButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(50)
        }
        
        self.saveButton = saveButton
    }
    
}

class NavBarView: UIView {
    
    private weak var containerView: UIView!
    private weak var leftButton: UIButton!
    private weak var rightButton: UIButton!
    private weak var rightSecondButton: UIButton!
    private weak var titleLabel: UILabel!
    
    var left: (() -> ())?
    var right: (() -> ())?
    var rightSecond: (() -> ())?
    
    private var leftImageSize: CGFloat = 0
    private var rightImageSize: CGFloat = 0
    private var rightSecondImageSize: CGFloat = 0
    
    var leftImage: UIImage? {
        didSet {
            makeLeftButton(image: leftImage, size: leftImageSize)
        }
    }
    
    var rightImage: UIImage? {
        didSet {
            makeRightButton(image: rightImage, size: rightImageSize)
        }
    }
    
    var rightSecondImage: UIImage? {
        didSet {
            makeSecondRightButton(image: rightSecondImage, size: rightSecondImageSize)
        }
    }
    
    var titleText: String? {
        didSet {
            titleLabel.text = titleText
        }
    }
    
    required init(title: String,
                  leftImage: UIImage?,
                  rightImage: UIImage?,
                  rightSecondImage: UIImage? = nil,
                  leftImageSize: CGFloat = 24,
                  rightImageSize: CGFloat = 24,
                  rightSecondImageSize: CGFloat = 24) {
        super.init(frame: .zero)
        
        self.leftImageSize = leftImageSize
        self.rightImageSize = rightImageSize
        
        self.leftImage = leftImage
        self.rightImage = rightImage
        
        setupUIForView(title)
        
        makeLeftButton(image: leftImage, size: leftImageSize)
        makeRightButton(image: rightImage, size: rightImageSize)
        makeSecondRightButton(image: rightSecondImage, size: rightSecondImageSize)
        
        
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

// MARK: - UI
extension NavBarView {
    
    private func setupUIForView(_ title: String, alignment: NSTextAlignment = .left) {
        backgroundColor = UIColor.appColorWhite
        makeContainerView()
        makeTitleLabel(title, alignment: alignment)
    }
    
    private func setupActions() {
        leftButton?.addAction { [weak self] in
            self?.left?()
        }
        
        rightSecondButton?.addAction { [weak self] in
            self?.rightSecond?()
        }
        
        rightButton?.addAction { [weak self] in
            self?.right?()
        }
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        
        addSubview(containerView)
        containerView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.height.equalTo(56)
        }
        
        containerView.backgroundColor = .clear
        self.containerView = containerView
    }
    
    private func makeTitleLabel(_ title: String, alignment: NSTextAlignment) {
        let titleLabel = UILabel()
        
        containerView.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            if rightImage == nil {
                $0.trailing.equalToSuperview().inset(20)
            } else {
                $0.trailing.equalToSuperview().inset(60)
            }
            
            if leftImage == nil {
                $0.leading.equalToSuperview().inset(20)
            } else {
                $0.leading.equalToSuperview().inset(60)
            }
        }
        
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = title
        titleLabel.textAlignment = alignment
        self.titleLabel = titleLabel
    }
    
    private func makeLeftButton(image: UIImage?, size: CGFloat) {
        guard let image = image else { return }
        if let leftButton = leftButton {
            leftButton.setBackgroundImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
            leftButton.imageView?.contentMode = .scaleAspectFit
            return
        }
        let leftButton = UIButton()
        containerView.addSubview(leftButton)
        
        leftButton.snp.makeConstraints {
            $0.height.width.equalTo(size)
            $0.leading.equalToSuperview().inset(20)
            $0.centerY.equalToSuperview()
        }
        
        leftButton.setBackgroundImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
        leftButton.imageView?.contentMode = .scaleAspectFit
        self.leftButton = leftButton
    }
    
    private func makeSecondRightButton(image: UIImage?, size: CGFloat) {
        guard let image = image else { return }
        if let rightSecondButton = rightSecondButton {
            rightSecondButton.setBackgroundImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
            rightSecondButton.imageView?.contentMode = .scaleAspectFit
            return
        }
        let rightSecondButton = UIButton()
        containerView.addSubview(rightSecondButton)
        
        rightSecondButton.snp.makeConstraints {
            $0.height.width.equalTo(size)
            $0.trailing.equalTo(rightButton.snp.leading).offset(-16)
            $0.centerY.equalToSuperview()
        }
        
        rightSecondButton.setBackgroundImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
        rightSecondButton.imageView?.contentMode = .scaleAspectFit

        self.rightSecondButton = rightSecondButton
    }
    
    private func makeRightButton(image: UIImage?, size: CGFloat) {
        guard let image = image else { return }
        if let rightButton = rightButton {
            rightButton.setBackgroundImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
            rightButton.imageView?.contentMode = .scaleAspectFit
            return
        }
        let rightButton = UIButton()
        containerView.addSubview(rightButton)
        
        rightButton.snp.makeConstraints {
            $0.height.width.equalTo(size)
            $0.trailing.equalToSuperview().inset(20)
            $0.centerY.equalToSuperview()
        }
        
        rightButton.setBackgroundImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
        rightButton.imageView?.contentMode = .scaleAspectFit
        
        
        self.rightButton = rightButton
    }
}


extension UITextField {
    func setLeftPaddingPoints(_ amount:CGFloat){
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
    func setRightPaddingPoints(_ amount:CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.rightView = paddingView
        self.rightViewMode = .always
    }
    
    func setPaddingsPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
        self.rightView = paddingView
        self.rightViewMode = .always
    }
    
}

extension UIControl {
    func addAction(for controlEvents: UIControl.Event = .touchUpInside, _ closure: @escaping()->()) {
        @objc class ClosureSleeve: NSObject {
            let closure:()->()
            init(_ closure: @escaping()->()) { self.closure = closure }
            @objc func invoke() { closure() }
        }
        let sleeve = ClosureSleeve(closure)
        addTarget(sleeve, action: #selector(ClosureSleeve.invoke), for: controlEvents)
        objc_setAssociatedObject(self, "\(UUID())", sleeve, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN)
    }
}

extension UIView {
    
    class CustomTapGestureRecognizer: UITapGestureRecognizer {
        var action: (()->Void)? = nil
    }
    
    func addTapGesture(action : @escaping () -> Void) {
        let tap = CustomTapGestureRecognizer(target: self, action: #selector(self.handleCustomTap(_:)))
        tap.action = action
        tap.numberOfTapsRequired = 1
        self.addGestureRecognizer(tap)
        self.isUserInteractionEnabled = true
    }
    
    @objc func handleCustomTap(_ sender: CustomTapGestureRecognizer) {
        sender.action!()
    }
    
}
