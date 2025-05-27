//
//  VerificationPageVC.swift
//  client
//
//  Created by Ualikhan Sabden on 08.10.2024.
//

import UIKit

enum VerificationIdentitySteps {
    case welcome
    case userPhoto
    case passport
    case addressPassport
    case userWithPassport
    case checkStatus
    
    func placeholderImage() -> UIImage? {
        switch self {
        case .welcome, .checkStatus:
            return UIImage(resource: .identityVerification)
        default:
            return UIImage(resource: .addPhotoPlaceholder)
        }
    }
    
    func titleLabelText() -> String? {
        switch self {
        case .welcome:
            return setLocale(name: "IDENTITY_VERIFICATION_DESC")
        case .checkStatus:
            return setLocale(name: "CHECKING_DETAILS_WAIT")
        default:
            return nil
        }
    }
    
    func descLabelText() -> String? {
        switch self {
        case .welcome:
            return nil
        case .userPhoto:
            return setLocale(name: "IDENTITY_VERIFICATION_PHOTO")
        case .passport:
            return setLocale(name: "IDENTITY_VERIFICATION_PASSPORT_FRONT")
        case .addressPassport:
            return setLocale(name: "IDENTITY_VERIFICATION_PASSPORT_BACK")
        case .userWithPassport:
            return setLocale(name: "IDENTITY_VERIFICATION_PHOTO_AND_PASSPORT")
        case .checkStatus:
            return nil
        }
    }
    
    func descImage() -> UIImage? {
        switch self {
        case .welcome:
            return nil
        case .userPhoto:
            return UIImage(resource: .idVerUser)
        case .passport:
            return UIImage(resource: .idVerPassport)
        case .addressPassport:
            return UIImage(resource: .idVerPassportAddress)
        case .userWithPassport:
            return UIImage(resource: .idVerUserWithPassport)
        case .checkStatus:
            return nil
        }
    }
    
    func continueButtonText() -> String {
        switch self {
        case .welcome:
            return setLocale(name: "TO_IDENTITY_VERIFICATION")
        case .checkStatus:
            return setLocale(name: "CHECKING_STATUS")
        default:
            return setLocale(name: "TO_CONTINUE")
        }
    }
    
    func cancelButtonText() -> String {
        switch self {
        case .checkStatus:
            return setLocale(name: "TO_MAIN")
        default:
            return setLocale(name: "TO_CANCEL")
        }
    }
    
    func getPath() -> String {
        switch self {
        case .welcome:
            return ""
        case .userPhoto:
            return "face"
        case .passport:
            return "passport"
        case .addressPassport:
            return "address"
        case .userWithPassport:
            return "selfies"
        case .checkStatus:
            return ""
        }
    }
}

protocol VerificationIdentityViewModelDelegate: AnyObject {
    func didFailToMoveToNextStep(with message: String)
}
struct ServerUploadedImages {
    var id: String
    var type: String
    
    func toDictionary() -> [String: Any] {
        return ["id": id, "type": type]
    }
}
class VerificationIdentityViewModel {
    weak var vc: VerificationPageVC?
    weak var delegate: VerificationIdentityViewModelDelegate?
    
    private var steps: [VerificationIdentitySteps] = [.welcome, .userPhoto, .passport, .addressPassport, .userWithPassport, .checkStatus]
    private var stepsUploadedImages = [VerificationIdentitySteps: UIImage?]()
    private var serverUploadedImages = [ServerUploadedImages]()
    private var currentStepIndex: Int = 0
    
    var isSendedConfirm: Bool = false
    
    private var stepsRequiringImage: [VerificationIdentitySteps] = [.userPhoto, .passport, .addressPassport, .userWithPassport]
       
    // Свойство для текущего шага
    var currentStep: VerificationIdentitySteps {
        return steps[currentStepIndex]
    }
    
    var currentStepImage: UIImage? {
        return stepsUploadedImages[currentStep] ?? nil
    }
    
    // Переход к следующему шагу
    func moveToNextStep() {
        // Если текущий шаг требует загруженное изображение, проверяем его наличие
        if stepsRequiringImage.contains(currentStep), currentStepImage == nil {
            // Если изображения нет, возвращаем ошибку
            delegate?.didFailToMoveToNextStep(with: setLocale(name: "SELECT_PHOTO_OR_GALLERY"))
            return
        }
        
        if (currentStepIndex == steps.count - 2) && serverUploadedImages.count == 4 {
            confirmVerification()
        }
        
        // Переход на следующий шаг, если изображения достаточно
        if currentStepIndex < steps.count - 1 {
            currentStepIndex += 1
        }
        
        
        
    }
    
    // Переход к предыдущему шагу
    func moveToPreviousStep() {
        if currentStepIndex > 0 {
            currentStepIndex -= 1
        }
    }
    
    var didNeedUpdate: (() -> ())?
    var didSendConfirmation: (() -> ())?
    func uploadImageToDict(image: UIImage) {
    
        let mutableImage = imageWithImage(
            image: image,
            scaledToSize: CGSize(width: 300.0, height: 300.0)
        )
        
        //Загрузка лица - face, Загрузка паспорта - passport,  Загрузка прописки address, Фото с паспортом - selfies
        let image_item = [
            "key": "file",
            "image": mutableImage,
            "name": currentStep.getPath() + "_file.jpg"
        ] as [String: Any]
        
        let velosharing = VelosharingVerification()
        velosharing.getLoadImageFromServer(activity: self.vc!,
                                           image: image_item) { [weak self] success in
            guard let self = self else { return }
            self.stepsUploadedImages[self.currentStep] = image
            self.serverUploadedImages.append(ServerUploadedImages(id: success["id"] as! String, type: currentStep.getPath()))
            self.didNeedUpdate?()
        } error: { [weak self] error in
            guard let self = self else { return }
            self.showErrorAlert(error: error)
        }
        
    }
    
    func confirmVerification() {
        let velosharing = VelosharingVerification()
        let params: [String: Any] = ["images": serverUploadedImages.map { $0.toDictionary() } ] as! [String: Any]
        velosharing.postConfirmFromServer(activity: self.vc!, params: params) { [weak self] success in
            guard let self = self else { return }
            self.didSendConfirmation?()
            self.isSendedConfirm = true
        } error: { [weak self] error in
            guard let self = self else { return }
            self.showErrorAlert(error: error)
        }

    }
    
    func showErrorAlert(error: String) {
        DispatchQueue.main.async(execute: {
            let alert = UIAlertController(
                title: setLocale(name: "WARNING"),
                message: error,
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: "OK",
                style: .default,
                handler: nil
            )
            alert.addAction(okAction)
            self.vc!.present(alert, animated: true, completion: nil)
        })
    }
    
    func deleteImageToDict() {
        stepsUploadedImages[currentStep] = nil
        if let index = self.serverUploadedImages.firstIndex(where: { $0.type == currentStep.getPath()}) {
            self.serverUploadedImages.remove(at: index)
        }
    }
}


class VerificationPageVC: UIViewController {
    
    private let viewModel = VerificationIdentityViewModel()
    
    private weak var nBarView: NavBarView!
    
    // STEP 0
    private weak var zeroStepView: UIView!
    private weak var welcomeImageView: UIImageView!
    private weak var welcomeLabel: UILabel!
    private weak var welcomePolicyLabel: UILabel!
    
    // STEPS
    private weak var stepsView: UIView!
    private weak var addPhotoImageView: UIImageView!
    private weak var deleteButton: UIButton!
    private weak var descLabel: UILabel!
    private weak var descImageView: UIImageView!
    
    private weak var continueButton: UIButton!
    private weak var cancelButton: UIButton!
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel.delegate = self
        viewModel.vc = self
        
//        viewModel.didSendConfirmation = {
//        }
        
        setupUIForView()
        updateUIForCurrentStep()
        
        continueButton.addTarget(self, action: #selector(handleContinuePressed), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(handleCancelPressed), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(handleDeletePressed), for: .touchUpInside)
        
        let policyTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleOpenPolicy))
        welcomePolicyLabel.isUserInteractionEnabled = true
        welcomePolicyLabel.addGestureRecognizer(policyTapGesture)
        
        let uploadImageTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleUploadImageTapped))
        addPhotoImageView.isUserInteractionEnabled = true
        addPhotoImageView.addGestureRecognizer(uploadImageTapGesture)
    }
    
    @objc private func handleOpenPolicy() {
        guard let url = URL(string: GloVar.shared.SETTINGS_ESTATE["link_privacy_policy"] as! String) else {
            return
        }
        UIApplication.shared.open(url)
    }
    
    @objc private func handleContinuePressed() {
        if viewModel.currentStep == .checkStatus {
            self.dismiss(animated: true) {
                NotificationCenter.default.post(name: NSNotification.Name(BROADCAST_OPEN_PROFILE_PERSONAL_PAGE), object: nil, userInfo: nil)
            }
        }
        viewModel.moveToNextStep()
        updateUIForCurrentStep()
    }
    
    @objc private func handleCancelPressed() {
        self.dismiss(animated: true)
    }
    
    @objc private func handleDeletePressed() {
        
        DispatchQueue.main.async(execute: {
            let alert = UIAlertController(
                title: setLocale(name: "WARNING"),
                message: setLocale(name: "DELETE_PHOTO_ALERT"),
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: "OK",
                style: .default) { [weak self] _ in
                    self?.viewModel.deleteImageToDict()
                    self?.updateUIForCurrentStep()
                }
            let cancelAction = UIAlertAction(
                title: setLocale(name: "TO_CANCEL"),
                style: .default,
                handler: nil
            )
            alert.addAction(okAction)
            alert.addAction(cancelAction)
            self.present(alert, animated: true, completion: nil)
        })
        
        
    }
    
    @objc private func handleUploadImageTapped() {
        let actionSheet = UIAlertController(title: setLocale(name: "SELECT_PHOTO_OR_GALLERY"), message: nil, preferredStyle: .actionSheet)
        
        actionSheet.addAction(UIAlertAction(title: setLocale(name: "CAMERA"), style: .default, handler: { _ in
            self.presentImagePicker(sourceType: .camera)
        }))
        
        actionSheet.addAction(UIAlertAction(title: setLocale(name: "GALLERY"), style: .default, handler: { _ in
            self.presentImagePicker(sourceType: .photoLibrary)
        }))
        
        actionSheet.addAction(UIAlertAction(title: setLocale(name: "TO_CANCEL"), style: .cancel, handler: nil))
        
        self.present(actionSheet, animated: true, completion: nil)
    }
    
    private func presentImagePicker(sourceType: UIImagePickerController.SourceType) {
        if UIImagePickerController.isSourceTypeAvailable(sourceType) {
            let imagePicker = UIImagePickerController()
            imagePicker.delegate = self
            imagePicker.sourceType = sourceType
            imagePicker.allowsEditing = true
            self.present(imagePicker, animated: true, completion: nil)
        }
    }
}

extension VerificationPageVC: VerificationIdentityViewModelDelegate {
    func didFailToMoveToNextStep(with message: String) {
        let alert = UIAlertController(
            title: setLocale(name: "WARNING"),
            message: message,
            preferredStyle: .alert
        )
        let okAction = UIAlertAction(
            title: "OK",
            style: .default,
            handler: nil
        )
        alert.addAction(okAction)
        self.present(alert, animated: true, completion: nil)
    }
    
    
}

// MARK: - UIImagePickerControllerDelegate Methods
extension VerificationPageVC: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            self.viewModel.uploadImageToDict(image: editedImage)
        } else if let originalImage = info[.originalImage] as? UIImage {
            self.viewModel.uploadImageToDict(image: originalImage)
        }
        
        self.viewModel.didNeedUpdate = { [weak self] in
            DispatchQueue.main.async {
                self?.updateUIForCurrentStep()
            }
        }
        
        picker.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

extension VerificationPageVC {
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        
        makeCancelButton()
        makeContinueButton()
        
        makeZeroStepView()
        makeWelcomeImageView()
        makeWelcomeLabel()
        makeWelcomePolicyLabel()
        
        makeStepsView()
        makeAddPhotoImageView()
        makeDeleteButton()
        makeDescLabel()
        makeDescImageView()
    }
    
    private func updateUIForCurrentStep() {
        let currentStep = viewModel.currentStep
        
        continueButton.setTitle(currentStep.continueButtonText(), for: .normal)
        cancelButton.setTitle(currentStep.cancelButtonText(), for: .normal)
        welcomeLabel.text = currentStep.titleLabelText()
        deleteButton.isHidden = true
        
        if currentStep == .welcome {
            zeroStepView.isHidden = false
            stepsView.isHidden = true
            return
        } else if currentStep == .checkStatus {
            zeroStepView.isHidden = false
            stepsView.isHidden = true
            welcomePolicyLabel.isHidden = true
            return
        }
        
        stepsView.isHidden = false
        if let uploadedImage = viewModel.currentStepImage {
            addPhotoImageView.image = uploadedImage
            addPhotoImageView.isUserInteractionEnabled = false
            deleteButton.isHidden = false
        } else {
            addPhotoImageView.image = currentStep.placeholderImage()
            addPhotoImageView.isUserInteractionEnabled = true
        }
        
        descLabel.text = currentStep.descLabelText()
        descImageView.image = currentStep.descImage()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "IDENTITY_VERIFICATION"),
            leftImage: .iconArrowLeftBlackMini,
            rightImage: nil)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        
        nBarView.left = { [weak self] in
            guard let self = self else { return }
            
            if self.viewModel.currentStep == .welcome {
                self.dismiss(animated: true)
                return
            }
            if self.viewModel.isSendedConfirm {
                self.dismiss(animated: true)
                return
            }
            
            self.viewModel.moveToPreviousStep()
            self.updateUIForCurrentStep()
        }
        
        self.nBarView = nBarView
    }
    
    private func makeCancelButton() {
        let cancelButton = UIButton()
        cancelButton.setTitleColor(UIColor.appColorTextMiddle, for: .normal)
        cancelButton.setTitle(setLocale(name: "TO_CANCEL"), for: .normal)
        cancelButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        cancelButton.backgroundColor = .clear
        cancelButton.clipsToBounds = true
        cancelButton.layer.cornerRadius = 12
        cancelButton.layer.borderColor = UIColor.appColorPurple.cgColor
        cancelButton.layer.borderWidth = 1
        
        view.addSubview(cancelButton)
        cancelButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(51)
        }
        
        self.cancelButton = cancelButton
    }
    
    private func makeContinueButton() {
        let continueButton = UIButton()
        continueButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        continueButton.setTitle(setLocale(name: "TO_IDENTITY_VERIFICATION"), for: .normal)
        continueButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        continueButton.backgroundColor = .appColorPurple
        continueButton.clipsToBounds = true
        continueButton.layer.cornerRadius = 12
        
        view.addSubview(continueButton)
        continueButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(cancelButton.snp.top).offset(-8)
            $0.height.equalTo(51)
        }
        
        self.continueButton = continueButton
    }
    
    // STEP 0
    private func makeZeroStepView() {
        let backView = UIView()
        backView.backgroundColor = .appColorWhite
        
        view.addSubview(backView)
        backView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(continueButton.snp.top).offset(-8)
        }
        
        self.zeroStepView = backView
    }
    
    private func makeWelcomeImageView() {
        let welcomeImageView = UIImageView()
        welcomeImageView.contentMode = .scaleAspectFit
        welcomeImageView.image = UIImage(resource: .identityVerification)
        
        zeroStepView.addSubview(welcomeImageView)
        
        welcomeImageView.snp.makeConstraints {
            $0.top.equalTo(zeroStepView.snp.top).offset(160)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(203.01)
            $0.width.equalTo(185.49)
        }
        
        self.welcomeImageView = welcomeImageView
    }
    
    private func makeWelcomeLabel() {
        let welcomeLabel = UILabel()
        welcomeLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        welcomeLabel.textColor = .appColorTextDark
        welcomeLabel.numberOfLines = 0
        welcomeLabel.textAlignment = .center
        welcomeLabel.text = setLocale(name: "IDENTITY_VERIFICATION_DESC")
        
        zeroStepView.addSubview(welcomeLabel)
        
        welcomeLabel.snp.makeConstraints {
            $0.top.lessThanOrEqualTo(welcomeImageView.snp.bottom).offset(40)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.welcomeLabel = welcomeLabel
    }
    
    private func makeWelcomePolicyLabel() {
        let welcomePolicyLabel = UILabel()
        welcomePolicyLabel.font = UIFont(name: "Rubik-Regular", size: 12)
        welcomePolicyLabel.textColor = .appColorTextDark
        welcomePolicyLabel.numberOfLines = 0
        welcomePolicyLabel.textAlignment = .center
        
        let fullText = setLocale(name: "IDENTITY_VERIFICATION_BUTTON")
        let highlightText = setLocale(name: "TO_IDENTITY_VERIFICATION")
        
        let attributedString = NSMutableAttributedString(string: fullText)
        
        if let range = fullText.range(of: highlightText) {
            let nsRange = NSRange(range, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: UIColor.appColorPurple, range: nsRange)
        }
        
        welcomePolicyLabel.attributedText = attributedString
        
        zeroStepView.addSubview(welcomePolicyLabel)
        
        welcomePolicyLabel.snp.makeConstraints {
            $0.top.equalTo(welcomeLabel.snp.bottom).offset(40)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview()
        }
        
        self.welcomePolicyLabel = welcomePolicyLabel
    }
    
    
    private func makeStepsView() {
        let backView = UIView()
        backView.backgroundColor = .appColorWhite
        
        view.addSubview(backView)
        backView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(continueButton.snp.top).offset(-8)
        }
        
        self.stepsView = backView
    }
    
    private func makeAddPhotoImageView() {
        let addPhotoImageView = UIImageView()
        addPhotoImageView.contentMode = .scaleAspectFill
        addPhotoImageView.image = UIImage(resource: .addPhotoPlaceholder)
        addPhotoImageView.clipsToBounds = true
        addPhotoImageView.layer.cornerRadius = 12
        addPhotoImageView.layer.masksToBounds = true
        
        stepsView.addSubview(addPhotoImageView)
        
        addPhotoImageView.snp.makeConstraints {
            $0.top.equalTo(stepsView.snp.top).offset(20)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(UIScreen.main.bounds.width - 40)
            $0.height.equalTo(addPhotoImageView.snp.width)
        }
        
        self.addPhotoImageView = addPhotoImageView
    }
    
    private func makeDeleteButton() {
        let deleteButton = UIButton()
        deleteButton.setBackgroundImage(UIImage(resource: .idVerDeleteIcon), for: .normal)
        
        addPhotoImageView.addSubview(deleteButton)
        deleteButton.snp.makeConstraints {
            $0.top.trailing.equalToSuperview().inset(8)
            $0.size.equalTo(28)
        }
        
        self.deleteButton = deleteButton
    }
    
    private func makeDescLabel() {
        let descLabel = UILabel()
        descLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        descLabel.textColor = .appColorTextDark
        descLabel.numberOfLines = 0
        descLabel.textAlignment = .center
        descLabel.text = setLocale(name: "IDENTITY_VERIFICATION_PHOTO_AND_PASSPORT")
        
        stepsView.addSubview(descLabel)
        
        descLabel.snp.makeConstraints {
            $0.top.lessThanOrEqualTo(addPhotoImageView.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.descLabel = descLabel
    }
    
    private func makeDescImageView() {
        let descImageView = UIImageView()
        descImageView.contentMode = .scaleAspectFit
        descImageView.image = UIImage(resource: .idVerUser)
        
        stepsView.addSubview(descImageView)
        
        descImageView.snp.makeConstraints {
            $0.top.equalTo(descLabel.snp.bottom).offset(16)
            $0.centerX.equalToSuperview()
            $0.bottom.equalToSuperview().offset(-14)
        }
        
        self.descImageView = descImageView
    }
}

