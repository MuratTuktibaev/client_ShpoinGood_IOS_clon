//
//  MainVelosharingVC.swift
//  client
//
//  Created by Ualikhan Sabden on 21.09.2024.
//

import UIKit
import SnapKit

class MainVelosharingVC: UIViewController {
    
    let ACTIVITY_NAME = "MainVelosharingVC"
    var searchText: String = ""
    private weak var nBarView: NavBarView!
    
    private weak var collectionView: UICollectionView!
    
    private var velosharingMain: VelosharingMain?
    private var selectedID: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        hideKeyboardWhenTappedAround()
        
        GloVar.shared.FOREGROUND_VC = self
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
            object: nil
        )
    }
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.dismiss(animated: true)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
        getVelosharingData()
    }
    
    private func getVelosharingData() {
        
        let velosharing = Velosharing()
        var params = [String: Any]()
        params["q"] = searchText
        params["catalog"] = (selectedID == 0) ? "" : "\(selectedID)" //?? "1"
        params["page_size"] = 10
        params["page"] = 1
        velosharing.postVelosharingFromServer(activity: self, params: params) { [weak self] main in
            guard let self = self else { return }
            self.velosharingMain = VelosharingMain(dictionary: main)
            
            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        } error: { [weak self] error in
            guard let self = self else { return }
            self.showErrorAlert(error: error)
        }
    }
    
    
    func showErrorAlert(error: String) {
        DispatchQueue.main.async(execute: {
            let alert = UIAlertController(
                title: setEstateLocale(name: "WARNING"),
                message: error,
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: "OK",
                style: .default,
                handler: nil
            )
            alert.addAction(okAction)
            self.present(alert, animated: true, completion: nil)
        })
    }
}

extension MainVelosharingVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch indexPath.item {
        case 0:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MainVelosharingSearchCell", for: indexPath) as! MainVelosharingSearchCell
            cell.needSearch = { [weak self] text in
                self?.searchText = text
                self?.getVelosharingData()
            }
            cell.sharePressed = { [weak self] in
                if let shareLink = self?.velosharingMain?.share_link {
                    let items = [shareLink]
                    let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                    self?.present(activity, animated: true, completion: nil)
                }
            }
            return cell
        case 1:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MainVelosharingBannersCell", for: indexPath) as! MainVelosharingBannersCell
            if let bannersItems = velosharingMain?.banners.items {
                cell.configure(bannersItems: bannersItems)
            }
            return cell
        case 2:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MainVelosharingCategoriesCell", for: indexPath) as! MainVelosharingCategoriesCell
            if let catalogs = velosharingMain?.catalogs {
                cell.configure(catalogs: catalogs, selectedID: selectedID)
            }
            
            cell.didSelectedItemHandler = {[weak self] catalog in
                self?.selectedID = catalog.id
                self?.getVelosharingData()
            }
            
            return cell
        default:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MainVelosharingItemsCell", for: indexPath) as! MainVelosharingItemsCell
            if let products = velosharingMain?.products.items {
                let catalogName = velosharingMain?.catalogs.first(where: { $0.id == selectedID })?.name ?? setLocale(name: "ALL")
                cell.configure(products: products, catalogName: catalogName)
            }
            cell.didSelectedItem = { [weak self] product in
                let vc = VelosharingItemDetailVC(product: product)
                let navVC = UINavigationController(rootViewController: vc)
                navVC.modalPresentationStyle = .overFullScreen
                self?.navigationController?.present(
                    navVC,
                    animated: true)
            }
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch indexPath.item {
        case 0:
            return .init(width: collectionView.frame.width, height: 56)
        case 1:
            if (velosharingMain?.banners.items.count ?? 0) > 0 {
                return .init(width: collectionView.frame.width, height: 172)
            } else {
                return .zero
            }
        case 2:
            if (velosharingMain?.catalogs.count ?? 0) > 0 {
                return .init(width: collectionView.frame.width, height: 49)
            } else {
                return .zero
            }
        default:
            let itemCount = velosharingMain?.products.items.count ?? 1
            let itemHeight: CGFloat = 271.0 // высота каждой ячейки
            let spacing: CGFloat = 16.0 // расстояние между ячейками
            let rows = ceil(CGFloat(itemCount) / 2.0)
            let contentHeight = (rows * itemHeight + (rows - 1) * spacing) + 72.0
            return CGSize(width: collectionView.bounds.width, height: contentHeight)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}

//UI
extension MainVelosharingVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeCollectionView()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "VELOSHARING"),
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
        nBarView.right = { [weak self] in
            if let shareLink = self?.velosharingMain?.share_link {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self?.present(activity, animated: true, completion: nil)
            }
        }
        self.nBarView = nBarView
    }
    
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(MainVelosharingSearchCell.self, forCellWithReuseIdentifier: "MainVelosharingSearchCell")
        collectionView.register(MainVelosharingBannersCell.self, forCellWithReuseIdentifier: "MainVelosharingBannersCell")
        collectionView.register(MainVelosharingCategoriesCell.self, forCellWithReuseIdentifier: "MainVelosharingCategoriesCell")
        collectionView.register(MainVelosharingItemsCell.self, forCellWithReuseIdentifier: "MainVelosharingItemsCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 0, bottom: 110, right: 0)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        self.collectionView = collectionView
    }
}

//import SwiftUI
//@available(iOS 13.0, *)
//struct MainVelosharingVC_Previews: PreviewProvider {
//    @preconcurrency
//    static var previews: some View {
//        MainVelosharingVC().toPreview()
//    }
//}


