//
//  MainPageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import InfiniteScrolling
import BonsaiController
//import YandexMobileMetrica
import PanModal
import AppTrackingTransparency
import AdSupport
import FSPagerView

class MainBonusNotificationCell: UITableViewCell {
    @IBOutlet weak var bonusLabel: UILabel!
    @IBOutlet weak var notificationImage: UIImageView!
    @IBOutlet weak var notificationButton: MKButton!
    @IBAction func notificationButton_Click(_ sender: Any) {
        GloVar.shared.delay(notificationButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileNotificationListVC") as! ProfileNotificationListViewController
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        DispatchQueue.main.async(execute: {
            self.bonusLabel.text = String(format: "%g", self.field!["bonus"] as! Double)
            self.notificationImage.image = UIImage(named: "icon_bell_unactive_black.png")
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainBonusBannerCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var closeButton: MKButton!
    @IBAction func closeButton_Click(_ sender: Any) {
        GloVar.shared.delay(closeButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                GloVar.shared.setPref(key: PREF_SHOW_REFERRAL_BANNER, value: "1")
                self.vc!.refreshPage()
            })
        }
    }
    
    @IBOutlet weak var openBonusProgramButton: MKButton!
    @IBAction func openBonusProgramButton_Click(_ sender: Any) {
        GloVar.shared.delay(openBonusProgramButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Бонусная программа
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileBonusVC") as! ProfileBonusViewController
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "PAY_FOR_ORDERS_TEXT")
            self.descLabel.text = setLocale(name: "GET_LEVEL_CASHBACK_TEXT")
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainNothingCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "NOTHING_FOUND_TITLE")
            self.descLabel.text = setLocale(name: "NOTHING_FOUND_DESC")
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainNothingEstateCell: UITableViewCell {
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
                    nc2.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN), object: nil, userInfo: nil)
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

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "GO_TO_ESTATE_TITLE") // RENT
            self.descLabel.text = setLocale(name: "GO_TO_ESTATE_DESC") // BOOKING_ESTATE
            self.clickButton.setTitle(setLocale(name: "GO"), for: .normal)
        })
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainNothingPartnerCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Анкета стать партнером (город)
                let vc = BecomePartnerVC()
                vc.modalPresentationStyle = .overFullScreen
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "BECOME_PARTNER")
            self.descLabel.text = setLocale(name: "CONNECT_AND_INCREASE")
            self.clickButton.setTitle(setLocale(name: "BECOME_PARTNER"), for: .normal)
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainNothingVelosharingCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var clickButton: MKButton!
    @IBAction func clickButton_Click(_ sender: Any) {
        GloVar.shared.delay(clickButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = MainVelosharingVC()
                vc.modalPresentationStyle = .overFullScreen
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.titleLabel.text = setLocale(name: "VELOSHARING")
            self.descLabel.text = setLocale(name: "VELOSHARING_BUTTON_DESC")
            self.clickButton.setTitle(setLocale(name: "GO"), for: .normal)
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}
class MainChangeAddressCell: UITableViewCell {
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var cityTextLabel: UILabel!
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var addressTextLabel: UILabel!
    @IBOutlet weak var showAddressBottomSheetButton: MKButton!
    @IBAction func showAddressBottomSheetButton_Click(_ sender: Any) {
        GloVar.shared.delay(showAddressBottomSheetButton.rippleDuration) {
            let order = Order()
            let basket_order_list = order.getBasketOrderList()
            if basket_order_list.count > 0 {
                
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: setLocale(name: "ALERT_NO_EMPTY_BASKET"),
                    preferredStyle: .alert
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .default,
                    handler: nil
                )
                let clearBasketAction = UIAlertAction(
                    title: setLocale(name: "CLEAR_BASKET"),
                    style: .default,
                    handler: {_ in
                        order.clearBasket()
                    }
                )
                alert.addAction(cancelAction)
                alert.addAction(clearBasketAction)
                self.vc!.present(alert, animated: true, completion: nil)
                
                return
            }
            self.vc!.showAddressBottomSheet()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        DispatchQueue.main.async(execute: {
            self.addressLabel.text = setLocale(name: "DELIVERY_ADDRESS_LABEL")
            
            self.cityTextLabel.text = self.vc!.current_default_delivery_address["city"] as? String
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

        
        self.cityTextLabel.text = self.vc!.current_default_delivery_address["city"] as? String
        self.addressTextLabel.text = self.field!["address"] as? String
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainSearchTagsCell: UITableViewCell {
    @IBOutlet weak var searchTagsLabel: UILabel!
    @IBOutlet weak var searchTagsButton: MKButton!
    @IBAction func searchTagsButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTagsButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Поиск тега
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SearchHintVC") as! SearchHintViewController
                vc.parentVC = self.vc
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        DispatchQueue.main.async(execute: {
            self.searchTagsLabel.text = self.field!["label"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
}

class MainBannerItemCell: FSPagerViewCell {
    
    var bannerImage: DownloadableImageView!
    var bannerButton: MKButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // Отменяем загрузку изображения при reuse чтобы избежать бликов
        // НЕ сбрасываем image в nil - это вызывает блики
        // Вместо этого сразу загружаем новое изображение в refreshField
        bannerImage.cancelLoadingImage()
    }
    
    private func setupUI() {
        contentView.backgroundColor = .clear
        contentView.layer.shadowColor = nil
        contentView.layer.shadowRadius = 0
        contentView.layer.shadowOpacity = 0
        contentView.layer.shadowOffset = .zero
        
        bannerImage = DownloadableImageView()
        bannerImage.contentMode = .scaleAspectFill
        bannerImage.clipsToBounds = true
        bannerImage.layer.cornerRadius = 12
        bannerImage.layer.masksToBounds = true
        contentView.addSubview(bannerImage)
        bannerImage.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        bannerButton = MKButton()
        bannerButton.backgroundColor = .clear
        bannerButton.addTarget(self, action: #selector(bannerButton_Click(_:)), for: .touchUpInside)
        contentView.addSubview(bannerButton)
        bannerButton.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    @objc func bannerButton_Click(_ sender: Any) {
        GloVar.shared.delay(bannerButton.rippleDuration) { [weak self] in
            guard let self = self, let field = self.field else { return }
            
            if field["point"] is NSNull {
                if (
                    field["type_key"] as? String == "referral" &&
                    self.vc?.bonus_enabled == true
                ) {
                    let profile = Profile()
                    if profile.getCabinetToken() != "" {
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileBonusVC") as! ProfileBonusViewController
                            self.vc!.present(
                                vc,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    }
                }
                
                if let link = field["link"] as? String, let linkURL = URL(string: link) {
                    UIApplication.shared.open(linkURL)
                }
                return
            }
            let banner_point = field["point"] as! [String: Any]
            let point_id = banner_point["id"] as! Int
            if banner_point["level"] as! Int == 1 {
                if (
                    banner_point["offers_type"] as! String == "products" ||
                    banner_point["offers_type"] as! String == "events"
                ) {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as! PointOneLevelViewController
                        vc.point_id = point_id
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelCouponVC") as! PointOneLevelCouponViewController
                        vc.point_id = point_id
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            } else {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelVC") as! PointTwoLevelViewController
                    vc.point_id = point_id
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        self.index = index
        self.field = field
        self.vc = vc
        
        // Убран DispatchQueue.main.async - вызов и так на главном потоке
        // это уменьшает блики при скролле
        let horizontalPadding: CGFloat = 16
        let bannerWidth = UIScreen.main.bounds.width - (horizontalPadding * 2)
        let frame = CGRect(x: 0, y: 0, width: bannerWidth, height: 180)
        self.bannerImage.downloadToCollectionView(
            at: self,
            urlStr: vc.BANNER_LIST[index]["image"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_banner.png",
            image_frame: frame
        )
        
        // Принудительно обновляем layout для немедленного отображения
        self.contentView.setNeedsLayout()
        self.contentView.layoutIfNeeded()
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: MainPageViewController?
}
class MainBannerCell: UITableViewCell, FSPagerViewDelegate, FSPagerViewDataSource {
    
    // Dummy property to satisfy Storyboard KVC compliance (stale outlet reference)
    @IBOutlet var collectionView: UICollectionView?
    
    var pagerView: FSPagerView!
    
    private var isRefreshing = false
    private var lastBannerData: String = ""
    private var hasConfigured = false
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // Сбрасываем флаг конфигурации при reuse ячейки
        hasConfigured = false
        // Останавливаем автоскролл чтобы избежать бликов
        pagerView.automaticSlidingInterval = 0
    }
    
    private func setupUI() {
        contentView.backgroundColor = .appColorWhite
        backgroundColor = .appColorWhite
        
        contentView.layer.shadowColor = nil
        contentView.layer.shadowRadius = 0
        contentView.layer.shadowOpacity = 0
        contentView.layer.shadowOffset = .zero
        
        pagerView = FSPagerView()
        pagerView.delegate = self
        pagerView.dataSource = self
        pagerView.register(MainBannerItemCell.self, forCellWithReuseIdentifier: "banner_item_cell")
        pagerView.itemSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 180)
        pagerView.interitemSpacing = 16
        // isInfinite включается только когда все страницы загружены
        pagerView.isInfinite = false
        // automaticSlidingInterval включается только если баннеров больше одного
        pagerView.automaticSlidingInterval = 0
        pagerView.contentMode = .center
        pagerView.layer.shadowColor = nil
        pagerView.layer.shadowOpacity = 0
        pagerView.layer.shadowRadius = 0
        pagerView.layer.shadowOffset = .zero
        contentView.addSubview(pagerView)
        
        pagerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(180)
            make.bottom.equalToSuperview().offset(-8)
        }
        
    }
    
    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        if isRefreshing {
            return
        }
        
        // Проверяем, нужно ли обновлять - если данные те же и уже сконфигурировано
        let currentData = "\(field["total_count"] as? Int ?? 0)-\(field["page_current"] as? Int ?? 1)-\(vc.BANNER_LIST.count)"
        if hasConfigured && currentData == lastBannerData {
            return
        }
        
        lastBannerData = currentData
        isRefreshing = true
        
        self.field = field
        self.index = index
        self.vc = vc
        
        self.banner_page_current = 1
        
        self.banner_total_count = field["total_count"] as! Int
        self.banner_page_count = field["page_count"] as! Int
        self.banner_page_current = field["page_current"] as! Int
        self.banner_page_size = field["page_size"] as! Int
         
        self.pagerView.reloadData()
        
        // Включаем автоскролл только если баннеров больше одного
        let bannerCount = vc.BANNER_LIST.count
        self.pagerView.automaticSlidingInterval = bannerCount > 1 ? 5.0 : 0
        // Включаем бесконечный скролл только если баннеров больше одного и все страницы загружены
        self.pagerView.isInfinite = (bannerCount > 1 && banner_page_current >= banner_page_count)
        
        hasConfigured = true
        isRefreshing = false
    }
    
    var banner_total_count = 0
    var banner_page_count = 0
    var banner_page_current = 1
    var banner_page_size = BANNER_LIST_CNT
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
    
    var can_refresh = true
    
    func refreshBanner() {
        self.can_refresh = false
        
        let banner = Banner()
        var params = [String: Any]()
        params["city_id"] = self.vc!.current_default_delivery_address["city_id"] as Any
        params["type"] = ""
        params["point_id"] = ""
        params["page"] = self.banner_page_current
        params["page_size"] = self.banner_page_size
        banner.getBannerListFromServer(
            activity: self.vc!,
            params: params,
            success: { [weak self] banner_data in
                DispatchQueue.main.async(execute: {
                    guard let self = self else { return }
                    let banner_list = banner_data["items"] as! Array<[String: Any]>
                    
                    if banner_list.count > 0 {
                        for i in 0...banner_list.count - 1 {
                            let item = banner_list[i]
                            self.vc!.BANNER_LIST.append(item)
                        }
                        self.pagerView.reloadData()
                        // Включаем автоскролл только если баннеров больше одного
                        let bannerCount = self.vc?.BANNER_LIST.count ?? 0
                        self.pagerView.automaticSlidingInterval = bannerCount > 1 ? 5.0 : 0
                    }
                    self.can_refresh = true
                })
            },
            error: { [weak self] error in
                self?.vc?.showErrorAlert(error: error)
                self?.can_refresh = true
            }
        )
    }
    
    func numberOfItems(in pagerView: FSPagerView) -> Int {
        return self.vc?.BANNER_LIST.count ?? 0
    }
    
    func pagerView(_ pagerView: FSPagerView, cellForItemAt index: Int) -> FSPagerViewCell {
        let cell = pagerView.dequeueReusableCell(withReuseIdentifier: "banner_item_cell", at: index) as! MainBannerItemCell
        if let vc = self.vc, index < vc.BANNER_LIST.count {
            cell.refreshField(field: vc.BANNER_LIST[index], index: index, vc: vc)
        }
        return cell
    }
    
    func pagerView(_ pagerView: FSPagerView, willDisplay cell: FSPagerViewCell, forItemAt index: Int) {
        guard let vc = self.vc else { return }
        let totalLoaded = vc.BANNER_LIST.count
        let isLastItem = index == totalLoaded - 1
        
        // Если дошли до последнего загруженного баннера и есть ещё страницы
        if isLastItem && can_refresh && banner_page_current < banner_page_count {
            banner_page_current += 1
            refreshBanner()
        }
        
        // Когда все страницы загружены — включаем бесконечный скролл только если баннеров больше одного
        if banner_page_current >= banner_page_count && !pagerView.isInfinite {
            let bannerCount = vc.BANNER_LIST.count
            pagerView.isInfinite = bannerCount > 1
        }
    }
    
    func pagerView(_ pagerView: FSPagerView, didSelectItemAt index: Int) {
        pagerView.deselectItem(at: index, animated: true)
        pagerView.scrollToItem(at: index, animated: true)
        
        guard let vc = self.vc, index < vc.BANNER_LIST.count else { return }
        if let link = vc.BANNER_LIST[index]["link"] as? String, let linkURL = URL(string: link) {
            UIApplication.shared.open(linkURL)
        }
    }
    
}

struct MainInfiniteSection {
    
    var field: [String: Any]?
    var photo: String?
    weak var vc: MainPageViewController?
}
extension MainInfiniteSection: InfiniteScollingData {}
class MainInfinitySectionItemCell: UICollectionViewCell, UIViewControllerTransitioningDelegate {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.sectionImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var sectionImage: DownloadableImageView!
    @IBOutlet weak var sectionNameLabel: UILabel!
    @IBOutlet weak var sectionButton: MKButton!
    @IBAction func sectionButton_Click(_ sender: Any) {
        GloVar.shared.delay(sectionButton.rippleDuration) {
            // Аренда недвижимости - Если нажатый раздел
            if self.field!["key"] as! String == "rent" {
                
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as! EstateMainViewController
                    //vc.loadToRentPage()
//                    vc.parentVC = nil
                    vc.transitioningDelegate = self
                    vc.modalPresentationStyle = .custom
                    self.vc?.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                
                return
            }
            
            // Аренда недвижимости - Если нажатый раздел
            if self.field!["key"] as! String == "estate" {
                
                
                if self.field!["has_estate"] as! Bool {
                    DispatchQueue.main.async(execute: {
                        let vc = RealtyMainPageViewController(nibName: "RealtyMainPageViewController", bundle: nil)
                        vc.parentVC = nil
                        vc.transitioningDelegate = self
                        vc.modalPresentationStyle = .custom
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
                /*
                else {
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
                 */
                
                return
            }
            
            if self.field!["key"] as! String == "velosharing" {
                
//                if self.field!["has_estate"] as! Bool {
                    DispatchQueue.main.async(execute: {
                        let vc = MainVelosharingVC()
                        let navVC = UINavigationController(rootViewController: vc)
                        navVC.modalPresentationStyle = .overFullScreen
                        self.vc!.present(
                            navVC,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                
                return
            }
            
            if self.field!["tags_count"] as! Int == 0 {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                    vc.current_section = self.field
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            } else {
                if self.field!["tags_type"] as! String == "with_points" {
                    DispatchQueue.main.async(execute: {
                        // Поиск тега
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SectionTagsWithPointsVC") as! SectionTagsWithPointsViewController
                        vc.current_section = self.field
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        // Поиск тега
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SectionTagVC") as! SectionTagViewController
                        vc.current_section = self.field
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            if self.field!["image_small"] as! String != "" {
                self.prepareForReuse()
                let frame = CGRect(x: 10, y: 0, width: 76, height: 76)
                self.sectionImage.downloadToCollectionView(
                    at: self,
                    urlStr: self.field!["image_small"] as! String,
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_offer.png",
                    image_frame: frame
                )
            } else {
                self.sectionImage!.image = UIImage(named: "no_photo_offer.png")
            }
            self.sectionImage!.layer.cornerRadius = 12
            
            self.sectionNameLabel.text = self.field!["name"] as? String
        })
    }

    var index: Int = -1
    var field: [String: Any]?
    weak var vc: MainPageViewController?
}
class MainInfinitySectionCell: UITableViewCell, UICollectionViewDelegate, InfiniteScrollingBehaviourDelegate {
    @IBOutlet weak var collectionView: UICollectionView!
    var infiniteScrollingBehaviour: InfiniteScrollingBehaviour!
    var SECTION_LIST: Array<MainInfiniteSection> = Array<MainInfiniteSection>()
    
    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        self.collectionView.delegate = self
        
        DispatchQueue.main.async(execute: {
            self.initInfinitySection()
        
            let configuration = CollectionViewConfiguration(layoutType: .fixedSize(sizeValue: 90, lineSpacing: 0), scrollingDirection: .horizontal)
            self.infiniteScrollingBehaviour = InfiniteScrollingBehaviour(withCollectionView: self.collectionView, andData: self.SECTION_LIST, delegate: self, configuration: configuration)
            self.infiniteScrollingBehaviour.reload(withData: self.SECTION_LIST)
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
    
    func initInfinitySection() {
        self.SECTION_LIST = Array<MainInfiniteSection>()

        let data = self.field!["section_list"] as! Array<[String: Any]>
        if data.count > 0 {
            for i in 0...data.count - 1 {
                var section: MainInfiniteSection = MainInfiniteSection()
                section.photo = data[i]["image_small"] as? String
                section.field = data[i]
                self.SECTION_LIST.append(section)
            }
            
            self.collectionView.isHidden = false
        } else {
            var section: MainInfiniteSection = MainInfiniteSection()
            section.photo = ""
            section.field = [
                "id": 0,
                "name": "",
                "tags_type": "",
                "image": "",
                "image_small": "",
                "description": ""
            ]
            self.SECTION_LIST.append(section)
            self.collectionView.isHidden = true
        }
    }
    
    func configuredCell(forItemAtIndexPath indexPath: IndexPath, originalIndex: Int, andData data: InfiniteScollingData, forInfiniteScrollingBehaviour behaviour: InfiniteScrollingBehaviour) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "infinity_section_item_cell", for: indexPath) as? MainInfinitySectionItemCell
        
        cell?.refreshField(
            field: (data as! MainInfiniteSection).field!,
            index: indexPath.row,
            vc: self.vc!
        )

        return cell!
    }
}

class MainPointItemCell: UICollectionViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.pointImage.cancelLoadingImage()
    }
    
    @IBOutlet weak var pointImage: DownloadableImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var deliveryTimeLabel: UILabel!
    @IBOutlet weak var minCostLabel: UILabel!
    @IBOutlet weak var tagsLabel: UILabel!
    @IBOutlet weak var pointCloseView: RoundedUIView!
    @IBOutlet weak var pointCloseLabel: UILabel!
    @IBOutlet weak var pointButton: MKButton!
    @IBAction func pointButton_Click(_ sender: Any) {
        GloVar.shared.delay(pointButton.rippleDuration) {
            let point_id = self.field!["id"] as! Int
            if self.field!["level"] as! Int == 1 {
//                if (
//                    self.field!["offers_type"] as! String == "products" ||
//                    self.field!["offers_type"] as! String == "events"
//                ) {
                    /*
                    DispatchQueue.main.async() { [weak self] in
                                            weak var vc = self!.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as? PointOneLevelViewController
                                            vc!.point_id = point_id
                        self!.vc!.present(
                            vc!,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    }
                    */
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as! PointOneLevelViewController
                        vc.point_id = point_id
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
//                } else {
//                    DispatchQueue.main.async(execute: {
//                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelCouponVC") as! PointOneLevelCouponViewController
//                        vc.point_id = point_id
//                        self.vc!.present(
//                            vc,
//                            animated: true,
//                            completion: {
//                                ProgressHUD.dismiss()
//                            }
//                        )
//                    })
//                }
            } else {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelVC") as! PointTwoLevelViewController
                    vc.point_id = point_id
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            }
        }
    }
    
    @IBOutlet weak var favoriteImage: UIImageView!
    @IBOutlet weak var favoriteButton: MKButton!
    @IBAction func favoriteButton_Click(_ sender: Any) {
        GloVar.shared.delay(favoriteButton.rippleDuration) {
            let favorite = Favorite()
            let favorite_list = favorite.getSavedFavoriteList()
            
            var in_favorite = false
            var in_favorite_index = -1
            if favorite_list.count > 0 {
                for i in 0...favorite_list.count - 1 {
                    let country_block = self.field!["country"] as! [String: Any]
                    let city_block = self.field!["city"] as! [String: Any]
                    if (
                        favorite_list[i]["id"] as! Int == self.field!["id"] as! Int &&
                        (favorite_list[i]["country"] as! [String: Any])["iso"] as! String == country_block["iso"] as! String &&
                        (favorite_list[i]["city"] as! [String: Any])["id"] as! Int == city_block["id"] as! Int
                    ) {
                        in_favorite = true
                        in_favorite_index = i
                        break
                    }
                }
            }
            
            var new_favorite_list = Array<[String: Any]>()
            if in_favorite {
                self.field!["favorite"] = false
                for j in 0...favorite_list.count - 1 {
                    if j != in_favorite_index {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                DispatchQueue.main.async(execute: {
                    self.favoriteImage.image = UIImage(named: "icon_favorite_unactive.png")
                })
            } else {
                self.field!["favorite"] = true
                
                if favorite_list.count > 0 {
                    for j in 0...favorite_list.count - 1 {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                new_favorite_list.append(self.field!)
                DispatchQueue.main.async(execute: {
                    self.favoriteImage.image = UIImage(named: "icon_favorite_active.png")
                })
            }
            favorite.saveFavoriteList(favorite_list: new_favorite_list)
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.pointImage.layer.cornerRadius = 12
            self.pointImage.layer.masksToBounds = true
            
            // Открыто/закрыто
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED")
            if self.field!["working_status"] as! String == "open" {
                self.pointCloseView.isHidden = true
            } else {
                if let from = self.field!["next_working_from"] as? String,
                let to = self.field!["next_working_to"] as? String,
                let nextDay = self.field!["next_working_day"] as? String {
                    self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED") + "\n" + nextDay + " " + setLocale(name: "RENT_FROM") + " " + from + " " + setLocale(name: "RENT_TO") + " " + to
                }
                self.pointCloseView.isHidden = false
            }
            
            // Картинка
            self.prepareForReuse()
            let frame = CGRect(x: 10, y: 0, width: 280, height: 140)
            self.pointImage.downloadToCollectionView(
                at: self,
                urlStr: self.field!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_point.png",
                image_frame: frame
            )
            
            // Наименование
            self.nameLabel.text = self.field!["name"] as? String
            
            // Доставка
            if self.field!["has_delivery"] as! Bool {
                if self.field!.keys.contains("zone_status") {
                    if self.field!["zone_status"] is NSNull {
                        self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
                    } else {
                        if self.field!["zone_status"] as! String == "out" {
                            self.deliveryTimeLabel.text = setLocale(name: "DELIVERY_OUT")
                        } else {
                            let time_min = Int(self.field!["delivery_time_min"] as! String)
                            let time_max = Int(self.field!["delivery_time_max"] as! String)
                            let delivery = Int((time_min! + time_max!) / 2)
                            let delivery_text = "~" + String(delivery) + " мин"
                            self.deliveryTimeLabel.text = delivery_text
                            
                            /*
                            var delivery_text = setLocale(name: "DELIVERY_TIME")
                            delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: self.field!["delivery_time_min"] as! String)
                            delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: self.field!["delivery_time_max"] as! String)
                            self.deliveryTimeLabel.text = delivery_text
                            */
                        }
                    }
                } else {
                    self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
                }
            } else {
                self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
            }
            
            // Минимальная стоимость заказа
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let min_cost = self.field!["min_cost"] as! Double
            self.minCostLabel.text = String(format: "%g", min_cost) + " " + symbol

            // Оценка
            //self.ratingLabel.text = buildRatingText(str_rating: self.field!["rating"] as! String)
            self.ratingLabel.text = self.field!["rating"] as? String
            
            // Список тегов
            var tags = ""
            let tag_arr = self.field!["tags"] as! Array<[String: Any]>
            if tag_arr.count > 0 {
                for i in 0...tag_arr.count - 1 {
                    if i == 0 {
                        tags = tag_arr[i]["name"] as! String
                    } else {
                        tags = tags + ", " + (tag_arr[i]["name"] as! String)
                    }
                }
            }
            self.tagsLabel.text = tags
            
            // Избранные
            if self.field!["favorite"] as! Bool {
                self.favoriteImage!.image = UIImage(named: "icon_favorite_active.png")
            } else {
                self.favoriteImage!.image = UIImage(named: "icon_favorite_unactive.png")
            }
        })
    }
    
    func refreshField(field: MainRealtyItem, index: Int, vc: MainPageViewController) {
        self.realtyData = field
        self.vc = vc
        
//        DispatchQueue.main.async(execute: {
//            self.pointImage.layer.cornerRadius = 12
//            self.pointImage.layer.masksToBounds = true
//            
//            // Открыто/закрыто
//            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED")
//            if self.field!["working_status"] as! String == "open" {
//                self.pointCloseView.isHidden = true
//            } else {
//                if let from = self.field!["next_working_from"] as? String,
//                let to = self.field!["next_working_to"] as? String,
//                let nextDay = self.field!["next_working_day"] as? String {
//                    self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED") + "\n" + nextDay + " " + setLocale(name: "RENT_FROM") + " " + from + " " + setLocale(name: "RENT_TO") + " " + to
//                }
//                self.pointCloseView.isHidden = false
//            }
//            
//            // Картинка
//            self.prepareForReuse()
//            let frame = CGRect(x: 10, y: 0, width: 280, height: 140)
//            self.pointImage.downloadToCollectionView(
//                at: self,
//                urlStr: self.field!["image"] as! String,
//                contentMode: .scaleAspectFill,
//                no_photo: "no_photo_point.png",
//                image_frame: frame
//            )
//            
//            // Наименование
//            self.priceLabel.text = self.field!["name"] as? String
//            
//            // Доставка
//            if self.field!["has_delivery"] as! Bool {
//                if self.field!.keys.contains("zone_status") {
//                    if self.field!["zone_status"] is NSNull {
//                        self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
//                    } else {
//                        if self.field!["zone_status"] as! String == "out" {
//                            self.deliveryTimeLabel.text = setLocale(name: "DELIVERY_OUT")
//                        } else {
//                            let time_min = Int(self.field!["delivery_time_min"] as! String)
//                            let time_max = Int(self.field!["delivery_time_max"] as! String)
//                            let delivery = Int((time_min! + time_max!) / 2)
//                            let delivery_text = "~" + String(delivery) + " мин"
//                            self.deliveryTimeLabel.text = delivery_text
//                            
//                            /*
//                            var delivery_text = setLocale(name: "DELIVERY_TIME")
//                            delivery_text = delivery_text.replacingOccurrences(of: "{min}", with: self.field!["delivery_time_min"] as! String)
//                            delivery_text = delivery_text.replacingOccurrences(of: "{max}", with: self.field!["delivery_time_max"] as! String)
//                            self.deliveryTimeLabel.text = delivery_text
//                            */
//                        }
//                    }
//                } else {
//                    self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
//                }
//            } else {
//                self.deliveryTimeLabel.text = setLocale(name: "NO_DELIVERY")
//            }
//            
//            // Минимальная стоимость заказа
//            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
//            let min_cost = self.field!["min_cost"] as! Double
//            self.minCostLabel.text = String(format: "%g", min_cost) + symbol
//
//            // Оценка
//            //self.ratingLabel.text = buildRatingText(str_rating: self.field!["rating"] as! String)
//            self.ratingLabel.text = self.field!["rating"] as? String
//            
//            // Список тегов
//            var tags = ""
//            let tag_arr = self.field!["tags"] as! Array<[String: Any]>
//            if tag_arr.count > 0 {
//                for i in 0...tag_arr.count - 1 {
//                    if i == 0 {
//                        tags = tag_arr[i]["name"] as! String
//                    } else {
//                        tags = tags + ", " + (tag_arr[i]["name"] as! String)
//                    }
//                }
//            }
//            self.tagsLabel.text = tags
//            
//            // Избранные
//            if self.field!["favorite"] as! Bool {
//                self.favoriteImage!.image = UIImage(named: "icon_favorite_active.png")
//            } else {
//                self.favoriteImage!.image = UIImage(named: "icon_favorite_unactive.png")
//            }
//        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    
    var realtyData: MainRealtyItem?
    
    weak var vc: MainPageViewController?
}
class MainSectionWithPointCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    // Добавляем флаги для предотвращения множественных обновлений
    private var isRefreshing = false
    private var lastRefreshTime: TimeInterval = 0
    private let refreshTimeout: TimeInterval = 0.5 // 500ms между обновлениями
    private var lastSectionData: String = ""
    
    @IBOutlet weak var sectionNameLabel: UILabel!
    @IBOutlet weak var sectionButton: MKButton!
    @IBAction func sectionButton_Click(_ sender: Any) {
        GloVar.shared.delay(sectionButton.rippleDuration) {
            guard let field = self.field else { return }
            let tags_section = field["section"] as? [String: Any]
            let tagsCount = tags_section?["tags_count"] as? Int ?? 0  //section
            if tagsCount == 0 {
                DispatchQueue.main.async(execute: {
                    guard let vc = self.vc else { return }
                    let vc2 = vc.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                    vc2.current_section = tags_section
                    vc.present(
                        vc2,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            } else {
                let tagsType = tags_section?["tags_type"] as? String ?? ""
                if tagsType == "with_points" {
                    DispatchQueue.main.async(execute: {
                        guard let vc = self.vc else { return }
                        let vc2 = vc.storyboard?.instantiateViewController(withIdentifier: "SectionTagsWithPointsVC") as! SectionTagsWithPointsViewController
                        vc2.current_section = tags_section
                        vc.present(
                            vc2,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        guard let vc = self.vc else { return }
                        let vc2 = vc.storyboard?.instantiateViewController(withIdentifier: "SectionTagVC") as! SectionTagViewController
                        vc2.current_section = tags_section
                        vc.present(
                            vc2,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {

        // Проверяем таймаут между обновлениями
        let currentTime = Date().timeIntervalSince1970
        if currentTime - lastRefreshTime < refreshTimeout {
            return
        }
        
        // Проверяем, не обновляется ли ячейка
        if isRefreshing {
            return
        }
        
        // Проверяем, изменились ли данные
        guard let sectionData = field["section"] as? [String: Any] else { return }
        let currentData = "\(sectionData["id"] as? Int ?? 0)-\(sectionData["name"] as? String ?? "")-\(field["total_count"] as? Int ?? 0)"
        if currentData == lastSectionData && !collectionView.isHidden {
            return // Данные не изменились
        }
        
        lastSectionData = currentData
        lastRefreshTime = currentTime
        
        DispatchQueue.main.async(execute: {
            self.isRefreshing = true
            
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
            }
            
            self.field = field
            self.index = index
            self.vc = vc
            
            self.sectionNameLabel.text = sectionData["name"] as? String
            
            self.point_page_current = 1
            
            self.POINT_LIST = field["point_list"] as! Array<[String: Any]>
            self.point_total_count = field["total_count"] as! Int
            self.point_page_count = field["page_count"] as! Int
            self.point_page_current = field["page_current"] as! Int
            self.point_page_size = field["page_size"] as! Int
            
            self.collectionView.reloadData()
            
            // Небольшая задержка для завершения обновления
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.isRefreshing = false
            }
        })
    }
    
    var point_total_count = 0
    var point_page_count = 0
    var point_page_current = 1
    var point_page_size = POINT_LIST_CNT
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: MainPageViewController?
    
    var POINT_LIST = Array<[String: Any]>()
    var can_refresh = true

    func refreshPoint() {
        self.can_refresh = false

        let favorite = Favorite()
        let favorite_list = favorite.getSavedFavoriteList()
        
        let point = Point()
        
        var params = [String: Any]()
        params["tag_id"] = ""
        params["section_id"] = self.field!["id"]
        params["name"] = ""
        params["city_id"] = self.vc!.current_default_delivery_address["city_id"]
        params["page_size"] = self.point_page_size
        params["page"] = self.point_page_current
        params["lat"] = self.vc!.current_default_delivery_address["lat"]
        params["lng"] = self.vc!.current_default_delivery_address["lng"]
        point.getPointListFromServer(
            activity: self.vc!,
            params: params,
            success: { point_data in
                
                DispatchQueue.main.async(execute: {
                    let point_list = point_data["items"] as! Array<[String: Any]>
                    
                    if point_list.count > 0 {
                        var point_list_with_favorite = point_list
                        if favorite_list.count > 0 {
                            for i in 0...favorite_list.count - 1 {
                                for j in 0...point_list_with_favorite.count - 1 {
                                    if favorite_list[i]["id"] as! Int == point_list_with_favorite[j]["id"] as! Int {
                                        
                                        point_list_with_favorite[j]["favorite"] = true
                                    } else {
                                        point_list_with_favorite[j]["favorite"] = false
                                    }
                                }
                            }
                        } else {
                            for i in 0...point_list_with_favorite.count - 1 {
                                point_list_with_favorite[i]["favorite"] = false
                            }
                        }

                        for i in 0...point_list_with_favorite.count - 1 {
                            self.POINT_LIST.append(point_list_with_favorite[i])
                            let indexPath = IndexPath(row: self.POINT_LIST.count - 1, section: 0)
                            self.collectionView.performBatchUpdates({
                                    self.collectionView.insertItems(at: [indexPath])
                                }, completion: { result in
                                
                                }
                            )
                        }
                        //self.collectionView.reloadData()
                        self.can_refresh = true
                    }
                })
            },
            error: { error in
                self.vc?.showErrorAlert(error: error)
                self.can_refresh = true
            }
        )
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.POINT_LIST.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 300, height: 206)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "point_item_cell", for: indexPath) as? MainPointItemCell
        
        cell?.refreshField(
            field: self.POINT_LIST[indexPath.row],
            index: indexPath.row,
            vc: self.vc!
        )

        return cell!

    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }

        let currentOffset = self.collectionView.contentOffset.x
        let maximumOffset = self.collectionView.contentSize.width - self.collectionView.frame.size.width
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.collectionView.contentOffset.x > 0 {
            if self.point_page_current < self.point_page_count {
                self.point_page_current = self.point_page_current + 1
                self.refreshPoint()
            }
        }
    }
}

class MainSectionWithVelosharingCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {

    var velosharingProducts = [VelosharingProduct]()
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var sectionNameLabel: UILabel!
    @IBOutlet weak var sectionButton: MKButton!
    @IBAction func sectionButton_Click(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            let vc = MainVelosharingVC()
            let navVC = UINavigationController(rootViewController: vc)
            navVC.modalPresentationStyle = .overFullScreen
            self.vc!.present(
                navVC,
                animated: true)
        })
    }

    func refreshField(field: [String: Any], index: Int, vc: MainPageViewController) {

        DispatchQueue.main.async(execute: {
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            self.collectionView.register(VelosharingItemCell.self, forCellWithReuseIdentifier: "VelosharingItemCell")
            if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
                layout.sectionInset = .init(top: 0, left: 20, bottom: 0, right: 20)
            }
            
            self.velosharingProducts = field["velosharingProducts"] as! [VelosharingProduct]
            self.index = index
            self.vc = vc
            
            self.sectionNameLabel.text = setLocale(name: "VELOSHARING")
            
            
        
            self.collectionView.reloadData()
        })
    }
    
    
    var index: Int = -1
    weak var vc: MainPageViewController?
    
    var can_refresh = true

    func refreshPoint() {
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.velosharingProducts.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 160, height: 259.0)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "VelosharingItemCell", for: indexPath) as! VelosharingItemCell
        cell.configure(velosharingProduct: self.velosharingProducts[indexPath.item])
        cell.didButtonPressed = { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async(execute: {
                let vc = VelosharingItemDetailVC(product: self.velosharingProducts[indexPath.item])
                let navVC = UINavigationController(rootViewController: vc)
                navVC.modalPresentationStyle = .overFullScreen
                self.vc!.present(
                    navVC,
                    animated: true)
                
            })
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        DispatchQueue.main.async(execute: {
            let vc = VelosharingItemDetailVC(product: self.velosharingProducts[indexPath.item])
            let navVC = UINavigationController(rootViewController: vc)
            navVC.modalPresentationStyle = .overFullScreen
            self.vc!.present(
                navVC,
                animated: true)
            
        })
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
    }
}

var firstAppearBonusRegister = true

class MainPageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "MainPageVC"
    
    var IS_SHOWN = false
    
    var country_list = Array<[String: Any]>()
    var current_country = [String: Any]()
    var current_delivery_address_list = Array<[String: Any]>()
    var current_default_delivery_address = [String: Any]()
    var velosharingProducts: [VelosharingProduct] = [VelosharingProduct]()
    var can_refresh = true
    var bonus_enabled = false
    var referral_available = false
    var currentBalance: Double = 0.0
    
    // TableView переменные
//    @IBOutlet weak var table_view: UITableView!
//    var LIST = Array<[String: Any]>()
    var BANNER_LIST = Array<[String: Any]>()
    var ACTIVE_EVENTS_LIST = Array<[String: Any]>()
//    let refresh_control = UIRefreshControl()
    
    // Переменные для отслеживания асинхронной загрузки
    private var asyncLoadOperations = 0
    private var activeEventsSessionId: Int = 0
    
    // Serial queue for thread-safe LIST modifications (targets main queue for UIKit consistency)
    private let listUpdateQueue = DispatchQueue(label: "com.yaberry.mainpage.listupdates", target: DispatchQueue.main)
    
    // MARK: - State management for MainInfinitySectionCell
    private var infinitySectionCellStates: [String: CellState] = [:]
    
    private struct CellState {
        var isRefreshing: Bool = false
        var lastRefreshTime: TimeInterval = 0
        var lastSectionCount: Int = 0
        var lastSectionIds: String = ""
        let refreshTimeout: TimeInterval = 0.5
    }
    
    // MARK: - Helper methods for MainInfinitySectionCell state management
    
    private func getCellState(for indexPath: IndexPath) -> CellState {
        let key = "\(indexPath.section)-\(indexPath.row)"
        return infinitySectionCellStates[key] ?? CellState()
    }
    
    private func updateCellState(for indexPath: IndexPath, state: CellState) {
        let key = "\(indexPath.section)-\(indexPath.row)"
        infinitySectionCellStates[key] = state
    }
    
    func resetCellState(for indexPath: IndexPath) {
        let key = "\(indexPath.section)-\(indexPath.row)"
        infinitySectionCellStates.removeValue(forKey: key)
    }
    
    func shouldRefreshCell(for indexPath: IndexPath, field: [String: Any]) -> Bool {
        let state = getCellState(for: indexPath)
        let currentTime = Date().timeIntervalSince1970
        
        // Проверяем таймаут между обновлениями
        if currentTime - state.lastRefreshTime < state.refreshTimeout {
            return false
        }
        
        // Проверяем, не обновляется ли ячейка
        if state.isRefreshing {
            return false
        }
        
        // Проверяем, изменились ли данные section_list
        if let sectionList = field["section_list"] as? Array<[String: Any]> {
            let currentCount = sectionList.count
            let currentIds = sectionList.compactMap { $0["id"] as? Int }.sorted().map(String.init).joined(separator: ",")
            
            if currentCount == state.lastSectionCount && currentIds == state.lastSectionIds {
                return false // Данные не изменились
            }
        }
        
        return true
    }
    
    func updateCellStateBeforeRefresh(for indexPath: IndexPath, field: [String: Any]) {
        var state = getCellState(for: indexPath)
        
        if let sectionList = field["section_list"] as? Array<[String: Any]> {
            state.lastSectionCount = sectionList.count
            state.lastSectionIds = sectionList.compactMap { $0["id"] as? Int }.sorted().map(String.init).joined(separator: ",")
        }
        
        state.lastRefreshTime = Date().timeIntervalSince1970
        state.isRefreshing = true
        
        updateCellState(for: indexPath, state: state)
    }
    
    func resetCellStateAfterRefresh(for indexPath: IndexPath) {
        var state = getCellState(for: indexPath)
        state.isRefreshing = false
        updateCellState(for: indexPath, state: state)
    }
    
    // MARK: - Методы для управления асинхронной загрузкой
    
    private func startAsyncOperation() {
        asyncLoadOperations += 1
    }
    
    private func completeAsyncOperation() {
        asyncLoadOperations -= 1
        checkAndReloadTable()
    }
    
    private func checkAndReloadTable() {
        // Обновляем таблицу только когда все операции завершены
        if asyncLoadOperations == 0 {
            DispatchQueue.main.async {
                self.table_view.reloadData()
                self.refresh_control.endRefreshing()
                self.can_refresh = true
                ProgressHUD.dismiss()
            }
        }
    }
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .appColorWhite
        table_view.backgroundColor = .appColorWhite
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 110, right: 0)
        table_view.contentOffset = CGPoint(x: 0, y: 0)
        table_view.register(UITableViewCell.self, forCellReuseIdentifier: "nothing_space_cell")
        
        if #available(iOS 11.0, *) {
            table_view.contentInsetAdjustmentBehavior = .never
        }
        
//        self.table_view.register(MainNavAddressCell.self, forCellReuseIdentifier: "change_address_cell")
//        self.table_view.register(MainTechnicalSupportCell.self, forCellReuseIdentifier: "technical_support_cell")
//        self.table_view.register(MainActiveEventsCell.self, forCellReuseIdentifier: "active_events_cell")
        
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        // Tracking link
        self.getAppMetricaTrackingId()
        
        // Проверка на показ сторисов
        self.checkStories()

        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.backgroundColor = .appColorWhite
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
        
        
        // Fix for refresh control going under iPhone Dynamic Island when contentInsetAdjustmentBehavior is .never
                self.refresh_control.bounds = CGRect(x: self.refresh_control.bounds.origin.x,
                                                     y: -50,
                                                     width: self.refresh_control.bounds.size.width,
                                                     height: self.refresh_control.bounds.size.height)
                
                let is_authorized_notification = permissionNotificationIsAuthorized()
                if (!is_authorized_notification) {
                    requestPermissionNotification(activity: self)
                }
        
                self.table_view.register(UINib(nibName: "RealtyMainSectionWithPointCell", bundle: nil), forCellReuseIdentifier: "realty_section_with_point_list_cell")

            }
            
            func registerBonus() {
                let country = Country()
                self.current_country = country.getCurrentCountry()
                
                if let currentCountryISO = self.current_country["iso"] as? String {
                    if currentCountryISO == "tr" { //currentCountryISO == "kz" ||
                        let profile = Profile()
                        let cabinet_token = profile.getCabinetToken()
                        if cabinet_token == "" {
                            let vc = MainPageRegisterBonusVC()
                            vc.modalTransitionStyle = .crossDissolve
                            vc.modalPresentationStyle = .overFullScreen
                            self.present(vc, animated: true)
                        }
                    }
                }
            }
            
        //    func getAppMetricaTrackingId() {
        //        if (GloVar.shared.getPref(key: PREF_APP_METRICA_ID_IS_NEW, def: "") == "") {
        //            var app_metrica_id = ""
        //            YMMYandexMetrica.requestAppMetricaDeviceID(withCompletionQueue: .main) { id, error in
        //                app_metrica_id = id ?? ""
        //                if app_metrica_id != "" {
        //
        //                    let dt_str = getFormatStringFromDate(date: Date(), format_string: "yyyy-dd-MM HH:mm:ss")
        //
        //                    let geo = Geo()
        //                    self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
        //                    var city_id: Any?
        //                    if self.current_default_delivery_address["city_id"] is NSNull {
        //                        city_id = NSNull()
        //                    } else {
        //                        city_id = self.current_default_delivery_address["city_id"] as! Int
        //                    }
        //
        //                    let device = Device()
        //                    let appMetricTracking = AppMetricTracking()
        //                    var params = [String: Any]()
        //                    params["device_id"] = device.getDeviceId()
        //                    params["city_id"] = city_id
        //                    params["package_name"] = Bundle.main.bundleIdentifier
        //                    params["click_time"] = dt_str
        //                    params["reqid"] = NSNull()
        //                    params["ip"] = NSNull()
        //                    params["ua"] = NSNull()
        //                    params["engagement_time"] = dt_str
        //                    params["device_model"] = UIDevice.current.model
        //                    params["device_type"] = UIDevice.current.userInterfaceIdiom == .pad ? "TABLET" : "PHONE"
        //                    params["gps_adid"] = NSNull()
        //                    params["installed_at"] = dt_str
        //                    params["idfa"] = appMetricTracking.getIDFA()
        //                    params["match_type"] = "identifier"
        //                    params["os"] = "ios"
        //                    params["os_version"] = UIDevice.current.systemVersion
        //                    params["win_adid"] = NSNull()
        //                    params["tracker"] = "appmetrica"
        //                    params["transaction_id"] = NSNull()
        //                    params["tracker_device_id"] = app_metrica_id
        //                    params["event_link_type"] = "install"
        //                    appMetricTracking.sendAppMetricToServer(
        //                        activity: self,
        //                        params: params,
        //                        success: { tracking_data in
        //                            GloVar.shared.setPref(key: PREF_APP_METRICA_ID_IS_NEW, value: "1")
        //                        },
        //                        error: { error in
        //                            self.showErrorAlert(error: error)
        //                        }
        //                    )
        //                }
        //            }
        //        }
        //    }
    
//    func getAdvertisingId() -> String? {
//        if #available(iOS 14, *) {
//            if ATTrackingManager.trackingAuthorizationStatus == .authorized {
//                return ASIdentifierManager.shared().advertisingIdentifier.uuidString
//            } else {
//                return nil
//            }
//        } else {
//            if ASIdentifierManager.shared().isAdvertisingTrackingEnabled {
//                return ASIdentifierManager.shared().advertisingIdentifier.uuidString
//            } else {
//                return nil
//            }
//        }
//    }
    
    func getAppMetricaTrackingId() {
//        if (GloVar.shared.getPref(key: PREF_APP_METRICA_ID_IS_NEW, def: "") == "") {
//            var app_metrica_id = ""
//            YMMYandexMetrica.requestAppMetricaDeviceID(withCompletionQueue: .main) { id, error in
//                // Получаем или генерируем уникальный ID для трекера
//                app_metrica_id = id ?? UUID().uuidString
//                if app_metrica_id != "" {
//                    
//                    let dt_str = getFormatStringFromDate(date: Date(), format_string: "yyyy-dd-MM HH:mm:ss")
//                    
//                    let geo = Geo()
//                    self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
//                    var city_id: Any?
//                    if self.current_default_delivery_address["city_id"] is NSNull {
//                        city_id = NSNull()
//                    } else {
//                        city_id = self.current_default_delivery_address["city_id"] as! Int
//                    }
//                    
//                    let device = Device()
//                    let appMetricTracking = AppMetricTracking()
//                    var params = [String: Any]()
//                    params["device_id"] = device.getDeviceId()
//                    params["city_id"] = city_id
//                    params["package_name"] = Bundle.main.bundleIdentifier
//                    params["click_time"] = dt_str
//                    params["reqid"] = NSNull()
//                    params["ip"] = NSNull()
//                    params["ua"] = NSNull()
//                    params["engagement_time"] = dt_str
//                    params["device_model"] = UIDevice.current.model
//                    params["device_type"] = UIDevice.current.userInterfaceIdiom == .pad ? "TABLET" : "PHONE"
//                    params["gps_adid"] = NSNull()
//                    params["installed_at"] = dt_str
//                    params["idfa"] = appMetricTracking.getIDFA()
//                    params["match_type"] = "identifier"
//                    params["os"] = "ios"
//                    params["os_version"] = UIDevice.current.systemVersion
//                    params["win_adid"] = self.getAdvertisingId() ?? NSNull()
//                    params["tracker"] = "custom-tracker"
//                    params["transaction_id"] = NSNull()
//                    params["tracker_device_id"] = app_metrica_id
//                    params["event_link_type"] = "install"
//                    appMetricTracking.sendAppMetricToServer(
//                        activity: self,
//                        params: params,
//                        success: { tracking_data in
//                            GloVar.shared.setPref(key: PREF_APP_METRICA_ID_IS_NEW, value: "1")
//                        },
//                        error: { error in
//                            self.showErrorAlert(error: error)
//                        }
//                    )
//                }
//            }
//        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            GloVar.shared.go_to_main_from_basket = false
        }

        IS_SHOWN = true
        //GloVar.shared.FOREGROUND_VC = self
        
        // Отправляем FCM токен
        self.sendDevice()
        
        // Проверяем на обновление
        self.checkAppVersion()
        
        ProgressHUD.show()
        self.view.frame = GloVar.shared.main_frame!
        DispatchQueue.main.async(execute: {
            self.view.layoutIfNeeded()
        })
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()
            
            self.BANNER_LIST = Array<[String: Any]>()
            //APP_IMAGE_CACHE.removeAllObjects()
            
            self.table_view.reloadData()
        })
        
        // GloVar.shared.FOREGROUND_VC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // BROADCAST (НАЧАЛО)
    // ******************************************
    func registerBroadcast() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.notificationResult(notification:)),
            name: Notification.Name(rawValue: NOTIFICATION_RESULT),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.showNotification(notification:)),
            name: Notification.Name(rawValue: SHOW_NOTIFICATION),
            object: nil
        )
        
        // *******************************
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.resetLanguage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CHANGE_LANGUAGE),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.refreshMainPage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_REFRESH_MAIN_PAGE),
            object: nil
        )
    }

    // Закрытие формы
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.dismiss(animated: true, completion: nil)
        }
    }

    // Для обработки уведомлений
    @objc func notificationResult(notification: NSNotification) {
        /*
        let state: UIApplication.State = UIApplication.shared.applicationState
        if state != .active {
            self.dismiss(animated: true, completion: nil)
        }
        */
    }

    // Для показа уведомлений
    @objc func showNotification(notification: NSNotification) {
        /*
        let answer: String = notification.userInfo?["answer"] as! String
        let text: String = notification.userInfo?["text"] as! String
        
        let notif = try! JSONSerialization.jsonObject(
            with: answer.data(using: .utf8)!,
            options: []
            ) as! [String : Any]
        
        if self.IS_SHOWN {
            GloVar.shared.showNotificatonOnActiveApp(activity: self, text: text, notif: notif)
        }
         */
    }
    
    @objc func resetLanguage(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            // Устанавливает тексты заново с текущим языком
            self.setCurrentText()
            
            ProgressHUD.dismiss()
        }
    }
    
    @objc func refreshMainPage(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            self.refreshPage()
            
            // Отправляем FCM токен
            self.sendDevice()

            
            ProgressHUD.dismiss()
        }
    }
    // ******************************************
    // BROADCAST (КОНЕЦ)
    // ******************************************

    // ******************************************
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    func showAddressBottomSheet() {

        DispatchQueue.main.async(execute: {
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetAddressListVC") as! BottomSheetAddressListViewController
            smallVC.parentVC = self
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        //if segue.destination is BottomSheetCountryListViewController {
            segue.destination.transitioningDelegate = self
            segue.destination.modalPresentationStyle = .custom
        //}
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {

    }

    func sendDevice() {
        var send = false
        if GloVar.shared.getPref(key: PREF_DEVICE_ID_IS_NEW, def: "") == "1" {
            send = true
        } else {
            if GloVar.shared.getPref(key: PREF_DEVICE_CABINET_ID, def: "") != GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: "") {
                send = true
            }
        }
        if send {
            
            let device = Device()
            let device_id = device.getDeviceId()
            let geo = Geo()
            
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                params["country"] = geo.getDefaultDeliveryAddress()["country"] as? String
                params["city"] = geo.getDefaultDeliveryAddress()["city"] as? String
                device.sendDeviceToServer(
                    activity: self,
                    params: params,
                    success: { result in
                        GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
        }
    }
    
    func checkStories() {
        let first = GloVar.shared.getPref(key: PREF_STORIES_IS_NEW, def: "") == ""
        GloVar.shared.setPref(key: PREF_STORIES_IS_NEW, value: "no")
        
        let stories = Stories()
        var params = [String: Any]()
        params["first"] = first
        params["type"] = "main"
        params["platform"] = "ios"
        stories.getStoriesFromServer(
            activity: self,
            params: params,
            type: "main",
            success: { stories_data in
                if stories_data["link"] is NSNull {
                    return
                }
                
                DispatchQueue.main.async(execute: {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "StoriesVC") as! StoriesViewController
                    vc.link = stories_data["link"] as! String
                    vc.parentVC = self
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }

    func correctVersion(ver: String) -> String {
        var ver_str = ver
        let separated: [String] = ver_str.components(separatedBy: ".")
        if separated.count == 1 {
            ver_str = "1.0.000"
        } else if separated.count == 2 {
            var two = ""
            if separated[1].count == 1 {
                two = "00" + separated[1]
            } else if separated[1].count == 2 {
                two = "0" + separated[1]
            } else {
                two = separated[1]
            }
            ver_str = separated[0] + "." + two + "." + "000"
        } else {
            var two = ""
            if separated[1].count == 1 {
                two = "00" + separated[1]
            } else if separated[1].count == 2 {
                two = "0" + separated[1]
            } else {
                two = separated[1]
            }
            
            var three = ""
            if separated[2].count == 1 {
                three = "00" + separated[2]
            } else if separated[2].count == 2 {
                three = "0" + separated[2]
            } else {
                three = separated[2]
            }
            
            
            ver_str = separated[0] + "." + two + "." + three
        }
        
        return ver_str
    }

    func checkAppVersion() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: { settings_data in
                
                let app_version = Int(self.correctVersion(ver: FULL_APP_VERSION).replacingOccurrences(of: ".", with: ""))!
                let server_app_version = Int(self.correctVersion(ver: (settings_data["ios_version"] as! String)).replacingOccurrences(of: ".", with: ""))!
                
                GloVar.shared.SETTINGS = settings_data
                self.refreshPage()

                if server_app_version > app_version {
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: setLocale(name: "ALERT_APP_UPDATE"),
                            preferredStyle: .alert
                        )
                        let laterAction = UIAlertAction(
                            title: setLocale(name: "LATER"),
                            style: .default,
                            handler: { _ in
                                
                            }
                        )
                        let settingsAction = UIAlertAction(
                            title: setLocale(name: "TO_UPDATE"),
                            style: .default,
                            handler: { _ in
                                if let url = URL(string: settings_data["ios_link"] as! String) {
                                    
                                    DispatchQueue.main.async(execute: {
                                        UIApplication.shared.open(url)
                                    })
                                }
                            }
                        )
                        alert.addAction(laterAction)
                        alert.addAction(settingsAction)
                        self.present(alert, animated: true, completion: nil)
                    })
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func requestMapLocation() {
        DispatchQueue.main.async(execute: {
            self.openMapAddress(old_country: self.current_country)
        })
    }
    
    func openMap() {
        DispatchQueue.main.async(execute: {
            ProgressHUD.dismiss()
            var alert_text = ""
            let locationManager = CLLocationManager()
            
            // This method can cause UI unresponsiveness if invoked on the main thread
            //if CLLocationManager.locationServicesEnabled() {
                switch CLLocationManager.authorizationStatus() {
                case .notDetermined:
                    locationManager.requestAlwaysAuthorization()
                    
                    break
                case .restricted, .denied:
                    alert_text = setLocale(name: "NO_LOCATION_ACCESS")
                    self.openSearchAddress()

                    break
                case .authorizedAlways, .authorizedWhenInUse:
                    
                    /*
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "MapAddressVC") as! MapAddressViewController
                    vc.FROM_ACTIVITY = "MainPageVC"
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            
                        }
                    )
                    */
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "ExtraCountryListVC") as! ExtraCountryListViewController
                    vc.mode_type = "map"
                    vc.from_activity = self.ACTIVITY_NAME
                    vc.OLD_COUNTRY = self.current_country
                    vc.parentVC = self
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                    
                    break
                @unknown default:
                    print("Location services are not enabled")
                    ProgressHUD.dismiss()
                    self.openSearchAddress()
                }
            //} else {
            //    print("Location services are not enabled")
            //    ProgressHUD.dismiss()
            //    self.openSearchAddress()
            //}
            
            if alert_text != "" {
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                let settingsAction = UIAlertAction(
                    title: setLocale(name: "SETTINGS"),
                    style: .default,
                    handler: { _ in
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                    }
                )
                let continueAction = UIAlertAction(
                    title: setLocale(name: "TO_CONTINUE"),
                    style: .default,
                    handler: { _ in
                        self.openSearchAddress()
                    }
                )
                alert.addAction(cancelAction)
                alert.addAction(settingsAction)
                alert.addAction(continueAction)
                self.present(
                    alert,
                    animated: true,
                    completion: {
                        
                    }
                )
            }
        })
    }
    
    func openMapAddress(old_country: [String: Any]) {
        DispatchQueue.main.async(execute: {
            let vc = WelcomeMapVC()
            vc.modalPresentationStyle = .overFullScreen
            vc.FROM_ACTIVITY = "MainPageVC"
            vc.OLD_COUNTRY = old_country
            self.present(
                vc,
                animated: true,
                completion: {
                    
                }
            )
        })
    }
    
    func openSearchAddress() {
        DispatchQueue.main.async(execute: {
            let vc = WelcomeMapVC()
            vc.modalPresentationStyle = .overFullScreen
            vc.FROM_ACTIVITY = "MainPageVC"
            vc.OLD_COUNTRY = self.current_country
            self.present(
                vc,
                animated: true,
                completion: {
                    ProgressHUD.dismiss()
                }
            )
        })
    }

    func refreshPage() {
        DispatchQueue.main.async(execute: {
            if self.can_refresh == false {
                return
            }
            self.can_refresh = false
            
            self.LIST = Array<[String: Any]>()
            self.BANNER_LIST = Array<[String: Any]>()
            self.ACTIVE_EVENTS_LIST = Array<[String: Any]>()
            //APP_IMAGE_CACHE.removeAllObjects()
            
            self.table_view.reloadData()
            self.sendDevice()
            
            // Бонусы и уведомления
            self.loadBonusNotification()
        })
    }
    
    func loadNothing() {
        let nothing_row = [
            "cell": "nothing_cell",
            "height": CGFloat(0)
        ] as! [String: Any]
        self.LIST.append(nothing_row)
        
        let section = Section()
        section.getSectionListFromServer(
            activity: self,
            params: "",
            success: { section_data in
                
                if section_data.count > 0 {
                    var has_estate = false
                    for j in 0...section_data.count - 1 {
                        if section_data[j]["key"] as! String == "estate" {
                            has_estate = true
                            break
                        }
                    }
                    GloVar.shared.estate_back_active = has_estate && section_data.count > 1

                    // Аренда недвижимости - Автоматический перевод
                    /*
                    if (
                        section_data.count == 1 &&
                        section_data[0]["key"] as! String == "estate"
                    ) {
                        GloVar.shared.estate_back_active = false
                        
                        let nothing_estate_row = [
                            "cell": "nothing_estate_cell",
                            "height": CGFloat(0)
                        ] as! [String: Any]
                        self.LIST.append(nothing_estate_row)
                    }
                    */
                    let nothing_estate_row = [
                        "cell": "nothing_estate_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(nothing_estate_row)
                    
                    let nothing_partner_row = [
                        "cell": "nothing_partner_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(nothing_partner_row)
                    
                    if let has_velosharing = self.current_country["has_velosharing"] as? Bool, has_velosharing {
                        let nothing_velosharing_row = [
                            "cell": "nothing_velosharing_cell",
                            "height": CGFloat(0)
                        ] as! [String: Any]
                        self.LIST.append(nothing_velosharing_row)
                    }
                    
                    DispatchQueue.main.async(execute: {
                        ProgressHUD.dismiss()
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                        // Загружаем активные события ПОСЛЕ reloadData, чтобы избежать краша
                        // (performBatchUpdates/insertRows должны видеть актуальное состояние tableView)
                        self.loadActiveEvents()
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        ProgressHUD.dismiss()
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                        // Загружаем активные события ПОСЛЕ reloadData, чтобы избежать краша
                        self.loadActiveEvents()
                    })
                }
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    ProgressHUD.dismiss()
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func loadBonusNotification() {
        // Проверка разрешения показа
        let profile = Profile()
        if profile.getCabinetToken() == "" {
            self.bonus_enabled = false
            self.currentBalance = 0.0
            //Сделать пустую строку Мурат
            let nothing_row = [
                "cell": "nothing_space_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(nothing_row)
            //Сделать пустую строку Мурат
            self.loadLater()
        } else {
            profile.getProfilePersonalDataFromServer(
                activity: self,
                params: "",
                success: { personal_data in
                    self.bonus_enabled = personal_data["bonus_enabled"] as! Bool
                    self.referral_available = personal_data["referral_available"] as! Bool
                    
                    self.bonus_enabled = false
                    self.currentBalance = 0.0
                    //Сделать пустую строку Мурат
                    let nothing_row = [
                        "cell": "nothing_space_cell",
                        "height": CGFloat(0)
                    ] as! [String: Any]
                    self.LIST.append(nothing_row)
                    //Сделать пустую строку Мурат
                    
                    if self.bonus_enabled {
                        profile.getProfileBonusFromServer(
                            activity: self,
                            params: "",
                            success: { bonus_data in
                                let balance = bonus_data["balance"] as? [String: Any] ?? [:]
                                self.currentBalance = balance["current"] as? Double ?? 0.0
                                //Сделать пустую строку Мурат
                                let nothing_row = [
                                    "cell": "nothing_space_cell",
                                    "height": CGFloat(0)
                                ] as! [String: Any]
                                self.LIST.append(nothing_row)
                                //Сделать пустую строку Мурат
                               
                                self.loadLater()
                            },
                            error: { error in
                                self.showErrorAlert(error: error)
                                self.can_refresh = true
                                self.loadLater()
                            }
                        )
                        
                    } else {
                        self.loadLater()
                    }
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    self.can_refresh = true
                }
            )
        }
    }
    
    func loadLater() {
        DispatchQueue.main.async(execute: {
            // Поиск по адресу
            self.loadCountryAndAddress()
            
            // Ничего не найдено (стать партнером в городе)
            if self.current_default_delivery_address["city_id"] is NSNull {
                self.loadNothing()
                ProgressHUD.dismiss()
                return
            } else if self.current_default_delivery_address["city_id"] is String {
                if self.current_default_delivery_address["city_id"] as! String == "" {
                    self.loadNothing()
                    ProgressHUD.dismiss()
                    return
                }
            } else if self.current_default_delivery_address["city_id"] is Int {
                // Что ищем?
                self.loadSearchTags()
                //Мурат сохранить айди города
                GloVar.shared.city_id = self.current_default_delivery_address["city_id"] as! Int
            }
            
            // Загрузка баннеров
            self.loadBanner()
            
            // Если пришло уведомление но приложение
            // было принудительно завершено
            if GloVar.shared.NOTIFICATION_BODY != nil {
                switch GloVar.shared.NOTIFICATION_BODY!["category"] as! String {
                case "shop.yaberry.client.estate_open_my_booking_item":
                    if self.current_country["has_estate"] as! Bool {
                        let vc = RealtyMainPageViewController(nibName: "RealtyMainPageViewController", bundle: nil)
                        vc.parentVC = nil
                        vc.transitioningDelegate = self
                        vc.modalPresentationStyle = .custom
                        self.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    }
                    break
                case "shop.yaberry.client.estate_open_rent_out_item":
                    if self.current_country["has_estate"] as! Bool {
                        let vc = RealtyMainPageViewController(nibName: "RealtyMainPageViewController", bundle: nil)
                        vc.parentVC = nil
                        vc.transitioningDelegate = self
                        vc.modalPresentationStyle = .custom
                        self.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    }
                    break
                default:
                    break
                }
            }
        })
    }
    
    func loadCountryAndAddress() {
        let country = Country()
                self.country_list = country.getSavedCountryList()
                self.current_country = country.getCurrentCountry()
                let deepLink = GloVar.shared.getPref(key: PREF_DEEP_LINK, def: "")
                
                DispatchQueue.main.async(execute: {
                    // Deep link
                    if !deepLink.isEmpty,
                       let url = URL(string: deepLink) {
                        let components = url.pathComponents
                        guard components.count > 5 else { return }
                        
                        let linkType = components[1].lowercased() // "point", "offer", "velosharing"
                        let countryISO = components[2].lowercased()
                        
                        if let currentCountryISO = self.current_country["iso"] as? String, currentCountryISO == countryISO {
                            let deliveryAddress = self.current_default_delivery_address
                            let pointID = components[5].uppercased()
                            
                            if linkType == "point" || linkType == "offer" {
                                var offerID: String? = nil
                                if linkType == "offer", components.count > 7 {
                                    offerID = components[7].uppercased()
                                }
                                
                                let params = [
                                    "lat": deliveryAddress["lat"] as? String ?? "",
                                    "lng": deliveryAddress["lng"] as? String ?? ""
                                ]
                                
                                let point = Point()
                                point.getPointItemFromServer(
                                    activity: self,
                                    id: pointID,
                                    params: params,
                                    success: { pointData in
                                        DispatchQueue.main.async {
                                            if pointData["status"] as? String == "soon" { return }
                                            
                                            let level = pointData["level"] as? String ?? "1"
                                            let offersType = pointData["offers_type"] as? String ?? ""
                                            let vcIdentifier = (level == "1") ? (offersType == "products" ? "PointOneLevelVC" : "PointOneLevelCouponVC") : "PointTwoLevelVC"
                                            if let vc = self.storyboard?.instantiateViewController(withIdentifier: vcIdentifier) {
                                                if let pointVC = vc as? PointOneLevelViewController {
                                                    pointVC.point_id = Int(pointID)
                                                    pointVC.offerId = offerID ?? ""
                                                } else if let pointCouponVC = vc as? PointOneLevelCouponViewController {
                                                    pointCouponVC.point_id = Int(pointID)
                                                } else if let pointTwoLevelVC = vc as? PointTwoLevelViewController {
                                                    pointTwoLevelVC.point_id = Int(pointID)
                                                }
                                                
                                                vc.modalPresentationStyle = .fullScreen
                                                self.present(vc, animated: true,completion: {
                                                    GloVar.shared.setPref(key: PREF_DEEP_LINK, value: "")
                                                    // Аналитика
                                                    GloVar.shared.sendAppMetrica(activity: self, event_name: "Show point", point: pointData, offer: [:], order: [:])
                                                    GloVar.shared.sendFacebook(activity: self, event_name: "Show point", point: pointData, offer: [:], order: [:])
                                                })
                                                                                        
                                            }
                                        }
                                    },
                                    error: { errorMsg in
                                        DispatchQueue.main.async {
                                            self.showErrorAlert(error: errorMsg)
                                        }
                                    }
                                )
                            }
//                            else if linkType == "velosharing" {
//                                let productID = components.count > 2 ? components[2] : ""
//                                
//                                DispatchQueue.main.async {
//                                    let vc = productID == "" ? VelosharingMainVC() : VelosharingProductVC(product: VelosharingProduct(dictionary: ["offerId": productID]))
//                                    
//                                    let navVC = UINavigationController(rootViewController: vc)
//                                    navVC.modalPresentationStyle = .overFullScreen
//                                    self.present(
//                                        navVC,
//                                        animated: true,
//                                        completion: {
//                                            ProgressHUD.dismiss()
//                                        }
//                                    )
//                                    GloVar.shared.setPref(key: PREF_DEEP_LINK, value: "")
//                                }
//                            }
                        } else {
                            DispatchQueue.main.async {
                                if self.current_default_delivery_address["iso"] as? String == countryISO {
                                    let alert = UIAlertController(
                                        title: setLocale(name: "WARNING"),
                                        message: "SHARE_DESC_CHANGE_ADDRESS",
                                        preferredStyle: .alert
                                    )
                                    let okAction = UIAlertAction(
                                        title: setLocale(name: "OK"),
                                        style: .default,
                                        handler: { _ in
                                            
                                            DispatchQueue.main.async(execute: {
                                                if firstAppearBonusRegister {
                                                    firstAppearBonusRegister = false
                                                    self.registerBonus()
                                                }
                                            })
                                            
                                        }
                                    )
                                    let addressAction = UIAlertAction(
                                        title: setLocale(name: "NEW_ADDRESS"),
                                        style: .default,
                                        handler: { _ in
                                            
                                            DispatchQueue.main.async(execute: {
        //                                        let order = Order()
        //                                        let basket_order_list = order.getBasketOrderList()
        //                                        if basket_order_list.count > 0 {
        //
        //                                            let alert = UIAlertController(
        //                                                title: setLocale(name: "WARNING"),
        //                                                message: setLocale(name: "ALERT_NO_EMPTY_BASKET"),
        //                                                preferredStyle: .alert
        //                                            )
        //                                            let cancelAction = UIAlertAction(
        //                                                title: setLocale(name: "CANCEL"),
        //                                                style: .default,
        //                                                handler: nil
        //                                            )
        //                                            let clearBasketAction = UIAlertAction(
        //                                                title: setLocale(name: "CLEAR_BASKET"),
        //                                                style: .default,
        //                                                handler: {_ in
        //                                                    order.clearBasket()
        //                                                }
        //                                            )
        //                                            alert.addAction(cancelAction)
        //                                            alert.addAction(clearBasketAction)
        //                                            self.present(alert, animated: true, completion: nil)
        //
        //                                            return
        //                                        }
                                                self.showAddressBottomSheet()
                                            })
                                        }
                                    )
                                    alert.addAction(addressAction)
                                    alert.addAction(okAction)
                                    self.present(alert, animated: true, completion: nil)
                                } else {
                                    let currentCountryListName = self.country_list.first(where: { $0["iso"] as? String == countryISO })?["name"] as? String ?? ""
                                    let desc_text = setLocale(name: "SHARE_DESC_CHANGE_COUNTRY").replacingOccurrences(of: "{country0}", with: String(self.current_country["name"] as? String ?? "")).replacingOccurrences(of: "{country1}", with: String(currentCountryListName))
                                    
                                    let alert = UIAlertController(
                                        title: setLocale(name: "WARNING"),
                                        message: desc_text,
                                        preferredStyle: .alert
                                    )
                                    let okAction = UIAlertAction(
                                        title: setLocale(name: "OK"),
                                        style: .default,
                                        handler: { _ in
                                            
                                            DispatchQueue.main.async(execute: {
                                                if firstAppearBonusRegister {
                                                    firstAppearBonusRegister = false
                                                    self.registerBonus()
                                                }
                                            })
                                            
                                        }
                                    )
                                    let addressAction = UIAlertAction(
                                        title: setLocale(name: "NEW_ADDRESS"),
                                        style: .default,
                                        handler: { _ in
                                            
                                            DispatchQueue.main.async(execute: {
        //                                        let order = Order()
        //                                        let basket_order_list = order.getBasketOrderList()
        //                                        if basket_order_list.count > 0 {
        //
        //                                            let alert = UIAlertController(
        //                                                title: setLocale(name: "WARNING"),
        //                                                message: setLocale(name: "ALERT_NO_EMPTY_BASKET"),
        //                                                preferredStyle: .alert
        //                                            )
        //                                            let cancelAction = UIAlertAction(
        //                                                title: setLocale(name: "CANCEL"),
        //                                                style: .default,
        //                                                handler: nil
        //                                            )
        //                                            let clearBasketAction = UIAlertAction(
        //                                                title: setLocale(name: "CLEAR_BASKET"),
        //                                                style: .default,
        //                                                handler: {_ in
        //                                                    order.clearBasket()
        //                                                }
        //                                            )
        //                                            alert.addAction(cancelAction)
        //                                            alert.addAction(clearBasketAction)
        //                                            self.present(alert, animated: true, completion: nil)
        //
        //                                            return
        //                                        }
                                                self.showAddressBottomSheet()
                                            })
                                        }
                                    )
                                    alert.addAction(addressAction)
                                    alert.addAction(okAction)
                                    self.present(alert, animated: true, completion: nil)
                                }
                                
                            }
                        }
                    }
                })
        
        let geo = Geo()
        self.current_delivery_address_list = geo.getDeliveryAddressList()
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
        let current_address_text = self.current_default_delivery_address["short"] as? String
        
        let change_address_row = [
            "cell": "change_address_cell",
            "height": CGFloat(0),
            "label": setLocale(name: "DELIVERY_ADDRESS_LABEL"),
            "flag": self.current_country["flag"] as! String,
            "address": current_address_text,
            "bonus_enabled": self.bonus_enabled,
            "currentBalance": self.currentBalance
        ] as! [String: Any]
        // Все модификации LIST через serial queue для потокобезопасности
        self.listUpdateQueue.async {
            self.LIST.append(change_address_row)
        }
        
        DispatchQueue.main.async(execute: {
            if firstAppearBonusRegister {
                firstAppearBonusRegister = false
                self.registerBonus()
            }
        })
        
//        if GloVar.shared.getPref(key: PREF_SHOW_ADDRESS_ALERT, def: "") == "1" {
//            
//            GloVar.shared.setPref(key: PREF_SHOW_ADDRESS_ALERT, value: "")
//            
//            var alert_text = setLocale(name: "MAIN_ADDRESS_ALERT")
//            let current_city_text = self.current_default_delivery_address["city"] as! String
//            let address_text = current_city_text + ",\n" + (current_address_text ?? "")
//            alert_text = alert_text.replacingOccurrences(of: "{address}", with: address_text)
//            
//            DispatchQueue.main.async(execute: {
//                let alert = UIAlertController(
//                    title: setLocale(name: "WARNING"),
//                    message: alert_text,
//                    preferredStyle: .alert
//                )
//                let addressAction = UIAlertAction(
//                    title: setLocale(name: "NEW_ADDRESS"),
//                    style: .default,
//                    handler: {_ in
//                        
//                        DispatchQueue.main.async(execute: {
//                            let order = Order()
//                            let basket_order_list = order.getBasketOrderList()
//                            if basket_order_list.count > 0 {
//                                
//                                let alert = UIAlertController(
//                                    title: setLocale(name: "WARNING"),
//                                    message: setLocale(name: "ALERT_NO_EMPTY_BASKET"),
//                                    preferredStyle: .alert
//                                )
//                                let cancelAction = UIAlertAction(
//                                    title: setLocale(name: "CANCEL"),
//                                    style: .default,
//                                    handler: nil
//                                )
//                                let clearBasketAction = UIAlertAction(
//                                    title: setLocale(name: "CLEAR_BASKET"),
//                                    style: .default,
//                                    handler: {_ in
//                                        order.clearBasket()
//                                    }
//                                )
//                                alert.addAction(cancelAction)
//                                alert.addAction(clearBasketAction)
//                                self.present(alert, animated: true, completion: nil)
//                                
//                                return
//                            }
//                            self.showAddressBottomSheet()
//                        })
//                    }
//                )
//                let okAction = UIAlertAction(
//                    title: "OK",
//                    style: .default,
//                    handler: nil
//                )
//                alert.addAction(addressAction)
//                alert.addAction(okAction)
//                self.present(alert, animated: true, completion: nil)
//            })
//        }
    }
    
    func loadSearchTags() {
        let country = Country()
        self.current_country = country.getCurrentCountry()
        
        let search_tags_row = [
            "cell": "search_tags_cell",
            "height": CGFloat(0),
            "label": setLocale(name: "WHAT_YOU_LOOKING_FOR")
        ] as! [String: Any]
        // Все модификации LIST через serial queue для потокобезопасности
        self.listUpdateQueue.async {
            self.LIST.append(search_tags_row)
        }
    }
    
    func loadActiveEvents() {
        let profile = Profile()
        if profile.getCabinetToken() == "" {
            print("ActiveEvents: No cabinet token, skipping")
            return
        }
        
        let currentSessionId = self.activeEventsSessionId
        
        print("ActiveEvents: Starting API call")
        profile.getActiveEventsFromServer(
            activity: self,
            params: "",
            success: { [weak self] events_data in
                guard let self = self else { return }
                guard self.activeEventsSessionId == currentSessionId else {
                    print("ActiveEvents: Ignoring stale response from older session")
                    return
                }
                print("ActiveEvents: Success, count = \(events_data.count)")
                if events_data.count > 0 {
                    print("ActiveEvents: First event = \(events_data[0])")
                    DispatchQueue.main.async {
                        self.ACTIVE_EVENTS_LIST = events_data
                        
                        // Если уже есть active_events_cell — не добавляем повторно
                        if self.LIST.contains(where: { $0["cell"] as? String == "active_events_cell" }) {
                            print("ActiveEvents: Cell already in LIST, just reloading")
                            self.table_view.reloadData()
                            return
                        }
                        
                        let active_events_row = [
                            "cell": "active_events_cell",
                            "height": CGFloat(0)
                        ] as! [String : Any]
                        
                        // Находим индекс для вставки
                        var insertIndex: Int = 0
                        if let searchTagsIndex = self.LIST.firstIndex(where: { $0["cell"] as? String == "search_tags_cell" }) {
                            insertIndex = searchTagsIndex + 1
                            print("ActiveEvents: Will insert at index \(insertIndex)")
                        } else if let nothingIndex = self.LIST.firstIndex(where: { $0["cell"] as? String == "nothing_cell" }) {
                            insertIndex = nothingIndex
                            print("ActiveEvents: Will insert before nothing_cell at index \(insertIndex)")
                        } else {
                            if let addressIndex = self.LIST.firstIndex(where: { $0["cell"] as? String == "change_address_cell" }) {
                                insertIndex = addressIndex + 1
                                print("ActiveEvents: Will insert after change_address_cell at index \(insertIndex)")
                            } else {
                                insertIndex = 0
                                print("ActiveEvents: Will insert at 0 index fallback")
                            }
                        }
                        
                        // Используем batch updates для консистентности
                        // Все операции с LIST выполняем на serial queue для потокобезопасности
                        self.listUpdateQueue.async {
                            DispatchQueue.main.async {
                                // Пересчитываем индекс внутри batch updates для консистентности
                                self.table_view.performBatchUpdates({
                                    // Пересчитываем индекс прямо перед вставкой
                                    var currentInsertIndex: Int = 0
                                    if let searchTagsIndex = self.LIST.firstIndex(where: { $0["cell"] as? String == "search_tags_cell" }) {
                                        currentInsertIndex = searchTagsIndex + 1
                                    } else if let nothingIndex = self.LIST.firstIndex(where: { $0["cell"] as? String == "nothing_cell" }) {
                                        currentInsertIndex = nothingIndex
                                    } else if let addressIndex = self.LIST.firstIndex(where: { $0["cell"] as? String == "change_address_cell" }) {
                                        currentInsertIndex = addressIndex + 1
                                    }
                                    self.LIST.insert(active_events_row, at: currentInsertIndex)
                                    self.table_view.insertRows(at: [IndexPath(row: currentInsertIndex, section: 0)], with: .fade)
                                }, completion: { _ in
                                    print("ActiveEvents: LIST count = \(self.LIST.count)")
                                })
                            }
                        }
                    }
                } else {
                    print("ActiveEvents: Empty events_data")
                }
            },
            error: { [weak self] error in
                print("ActiveEvents ERROR: \(error)")
            }
        )
    }
    
    func loadBanner() {
        // Начальная загрузка баннеров
        let banner = Banner()
        var params = [String: Any]()
        params["city_id"] = self.current_default_delivery_address["city_id"] as Any
        params["type"] = ""
        params["point_id"] = ""
        params["page"] = 1
        params["page_size"] = BANNER_LIST_CNT
        banner.getBannerListFromServer(
            activity: self,
            params: params,
            success: { banner_data in
                let banner_list = banner_data["items"] as! Array<[String: Any]>
                
                if banner_list.count > 0 {
                    // Баннер
                    let banner_row = [
                        "cell": "banner_cell",
                        "height": CGFloat(0),
                        "total_count": banner_data["total_count"],
                        "page_count": banner_data["page_count"],
                        "page_current": banner_data["page_current"],
                        "page_size": banner_data["page_size"]
                    ] as! [String: Any]
                    self.LIST.append(banner_row)
                    
                    self.BANNER_LIST = banner_list
                }
                
                self.loadSection()
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.can_refresh = true
            }
        )

    }
    
    func loadSection() {
        var params = [String: Any]()
        params["city_id"] = self.current_default_delivery_address["city_id"] as! Int
        let section = Section()
        section.getSectionListMobileFromServer(
            activity: self,
            params: params,
            success: { section_data in
                if section_data.count > 0 {
                    
                    var points_count = 0
                    for i in 0...section_data.count - 1 {
                        let section = section_data[i]
                        let points = section["points_count"] as! Int
                        points_count = points_count + points
                    }
                    
                    // Аренда недвижимости - Автоматический прееод
                    if (
                        points_count == 0 ||
                        section_data.count == 1 &&
                        section_data[0]["key"] as! String == "estate"
                    ) {
                        /*
                        GloVar.shared.estate_back_active = false
                        
                        let nc1 = NotificationCenter.default
                        nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)

                        let nc2 = NotificationCenter.default
                        nc2.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN), object: nil, userInfo: nil)
                        */
                        
                        // Очищаем запись поиска тегов и баннеры
                        var NEW_LIST = Array<[String: Any]>()
                        for i in 0...self.LIST.count - 1 {
                            if (
                                self.LIST[i]["cell"] as! String != "banner_cell" &&
                                self.LIST[i]["cell"] as! String != "search_tags_cell"
                            ) {
                                NEW_LIST.append(self.LIST[i])
                            }
                        }
                        self.LIST = NEW_LIST
                        
                        self.loadNothing()
                        
                        return
                    }
                    
                    // Разделы (бесконечный скролл)
                    let infinity_section_row = [
                        "cell": "infinity_section_cell",
                        "height": CGFloat(100),
                        "section_list": section_data
                    ] as! [String: Any]
                    self.LIST.append(infinity_section_row)
                    
                    // Показ баннера бонусов
//                    if self.bonus_enabled {
//                        if GloVar.shared.getPref(key: PREF_SHOW_REFERRAL_BANNER, def: "") == "" {
//                            let bonus_banner_row = [
//                                "cell": "bonus_banner_cell",
//                                "height": CGFloat(0)
//                            ] as! [String: Any]
//                            self.LIST.append(bonus_banner_row)
//                        }
//                    }

//                    // Велошеринг
                    if let has_velosharing = self.current_country["has_velosharing"] as? Bool,
                       has_velosharing {
                        let velosharing = Velosharing()
                        velosharing.getVelosharingProductsFromServer(activity: self, params: "") { [weak self] velosharingProducts in
                            guard let self = self else { return }
                            self.velosharingProducts = velosharingProducts.map({ VelosharingProduct(dictionary: $0) })
                            
                            let section_with_velosharing_list_row = [
                                "cell": "section_with_velosharing_list_cell",
                                "height": CGFloat(0),
                                "velosharingProducts": self.velosharingProducts
                            ] as! [String: Any]
                            
                            self.LIST.append(section_with_velosharing_list_row)
                            
                            
                            DispatchQueue.main.async(execute: {
                                self.table_view.reloadData()
                            })
                            
                        } error: { [weak self] error in
                            guard let self = self else { return }
                            self.showErrorAlert(error: error)
                        }

                        
                    }
                    
                    // Список разделов с горизонтальным список заведений (первая)
                    self.loadSectionWithPointList(section_list: section_data, index: 0)
                } else {

                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func loadSectionWithPointList(section_list: Array<[String: Any]>, index: Int) {
        
        let favorite = Favorite()
        let favorite_list = favorite.getSavedFavoriteList()
        
        let point = Point()
        
        if section_list.count > index {
            //        //Мурат добавление по недвижимости
            if  section_list[index]["key"] as! String == "rent"{
                            let estate = Estate()
                            var params2 = [String: Any]()
                            params2["page_size"] = 20
                            params2["page"] = 1
                            params2["city_id"] = self.current_default_delivery_address["city_id"]
                            //params["ids"] = ids
                            estate.getToRent2ListFromServer(
                                activity: self,
                                params: params2,
                                success: { point_data in
                                    
//                                    let point_list = point_data["items"] as! Array<[String: Any]>
                                    
//                                    if point_list.count > 0 {
//                                        var point_list_with_favorite = point_list
//                                        if favorite_list.count > 0 {
//                                            for i in 0...point_list_with_favorite.count - 1 {
//                                                for j in 0...favorite_list.count - 1 {
//                                                    point_list_with_favorite[i]["favorite"] = false
//                                                    if point_list_with_favorite[i]["id"] as! Int == favorite_list[j]["id"] as! Int {
//                                                        point_list_with_favorite[i]["favorite"] = true
//                                                        break
//                                                    }
//                                                }
//                                            }
//                                        } else {
//                                            for i in 0...point_list_with_favorite.count - 1 {
//                                                point_list_with_favorite[i]["favorite"] = false
////                                                point_list_with_favorite[i]["working_status"] = "open"
////                                                point_list_with_favorite[i]["has_delivery"] = false
////                                                
////                                                if let images = point_list_with_favorite[i]["images"] as? Array<Any> {
////                                                    if let firstImage = images.first {
////                                                        point_list_with_favorite[i]["image"] = firstImage
////                                                    } else {
////                                                        point_list_with_favorite[i]["image"] = ""
////                                                    }
////                                                } else {
////                                                    point_list_with_favorite[i]["image"] = ""
////                                                }
////                                                
////                                                point_list_with_favorite[i]["min_cost"] = 0.0
////                                                point_list_with_favorite[i]["rating"] = ""
////                                                point_list_with_favorite[i]["tags"] = []
//                                                
//                                            }
//                                        }
                                        
                                        let section_with_point_list_row = [
                                                    "cell": "realty_section_with_point_list_cell",
                                                    "height": CGFloat(0),
                                                    //"type": type,
                                                    "section": point_data.items,
                                                    "point_list": point_data.items
                                                ] as! [String: Any]
                                    if (!point_data.items.isEmpty)  {
                                        self.LIST.append(section_with_point_list_row)
                                    }
                                    self.loadSectionWithPointList(section_list: section_list, index: index + 1)
                                    
                                    
                                }, errorMessage: { error in
                                    self.showErrorAlert(error: error)
                                }
                            )
            } else {
            var params = [String: Any]()
            params["tag_id"] = ""
            params["section_id"] = section_list[index]["id"]
            params["name"] = ""
            params["city_id"] = self.current_default_delivery_address["city_id"]
            params["page_size"] = POINT_LIST_CNT
            params["page"] = 1
            params["lat"] = self.current_default_delivery_address["lat"]
            params["lng"] = self.current_default_delivery_address["lng"]
            point.getPointListFromServer(
                activity: self,
                params: params,
                success: { point_data in
                    
                    let point_list = point_data["items"] as! Array<[String: Any]>
                    
                    if point_list.count > 0 {
                        var point_list_with_favorite = point_list
                        if favorite_list.count > 0 {
                            for i in 0...point_list_with_favorite.count - 1 {
                                for j in 0...favorite_list.count - 1 {
                                    point_list_with_favorite[i]["favorite"] = false
                                    if point_list_with_favorite[i]["id"] as! Int == favorite_list[j]["id"] as! Int {
                                        point_list_with_favorite[i]["favorite"] = true
                                        break
                                    }
                                }
                            }
                        } else {
                            for i in 0...point_list_with_favorite.count - 1 {
                                point_list_with_favorite[i]["favorite"] = false
                            }
                        }
                        
                        let section_with_point_list_row = [
                            "cell": "section_with_point_list_cell",
                            "height": CGFloat(0),
                            "section": section_list[index],
                            "point_list": point_list_with_favorite,
                            "total_count": point_data["total_count"],
                            "page_count": point_data["page_count"],
                            "page_current": point_data["page_current"],
                            "page_size": point_data["page_size"]
                        ] as! [String: Any]
                        self.LIST.append(section_with_point_list_row)
                    }
                    
                    self.loadSectionWithPointList(section_list: section_list, index: index + 1)
                    
                }, error: { error in
                    self.showErrorAlert(error: error)
                }
            )
        }
//            DispatchQueue.main.async(execute: {
//                self.table_view.reloadData()
//                self.refresh_control.endRefreshing()
//                self.can_refresh = true
//                ProgressHUD.dismiss()
//            })
        } else {

            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
                self.refresh_control.endRefreshing()
                self.can_refresh = true
                ProgressHUD.dismiss()
                // Загружаем активные события ПОСЛЕ того как таблица стабилизирована
                self.loadActiveEvents()
            })
        }
    }

//    var BANNER_LIST = Array<[String: Any]>()
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    
    let refresh_control = UIRefreshControl()

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.LIST.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        // Проверка bounds для предотвращения краша
        guard indexPath.row < self.LIST.count else {
            return UITableView.automaticDimension
        }
        if self.LIST[indexPath.row]["height"] as? CGFloat ?? 0 > 0 {
            return self.LIST[indexPath.row]["height"] as! CGFloat
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard indexPath.row < self.LIST.count else {
            let cell = UITableViewCell()
            cell.selectionStyle = .none
            return cell
        }
        
        let row = self.LIST[indexPath.row]
        
        guard let cellIdentifier = row["cell"] as? String else {
            let cell = UITableViewCell()
            cell.selectionStyle = .none
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: cellIdentifier,
            for: indexPath
        )
        
        switch cellIdentifier {

//        case "bonus_notification_cell":
//            (cell as! MainBonusNotificationCell).refreshField(field: row, index: indexPath.row, vc: self)
//            break
        case "nothing_space_cell":
            cell.backgroundColor = .clear
            cell.selectionStyle = .none
            break
        case "bonus_banner_cell":
            (cell as! MainBonusBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "nothing_cell":
            (cell as! MainNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "nothing_estate_cell":
            (cell as! MainNothingEstateCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "nothing_partner_cell":
            (cell as! MainNothingPartnerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "nothing_velosharing_cell":
            (cell as! MainNothingVelosharingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "change_address_cell":
            (cell as! MainChangeAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "search_tags_cell":
            (cell as! MainSearchTagsCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "banner_cell":
            (cell as! MainBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "infinity_section_cell":
            (cell as! MainInfinitySectionCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "section_with_point_list_cell":
            (cell as! MainSectionWithPointCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "section_with_velosharing_list_cell":
            (cell as! MainSectionWithVelosharingCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "realty_section_with_point_list_cell":
            (cell as! RealtyMainSectionWithPointCell).refreshField(field: row, index: indexPath.row, vc: self)
                
            break
        default:
            break
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }

        self.refreshPage()
    }
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (НАЧАЛО)
    // ******************************************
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
            self.present(alert, animated: true, completion: nil)
        })
    }
    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (КОНЕЦ)
    // ******************************************
}

extension MainPageViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 280 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 280 /* containerViewFrame.height / (4/3) */
            )
        )
    }
    
    // return a Bonsai Controller with SlideIn or Bubble transition animator
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
    
        /// With Background Color ///
    
        // Slide animation from .left, .right, .top, .bottom
        return BonsaiController(fromDirection: .bottom, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
    
    
        /// With Blur Style ///
        
        // Slide animation from .left, .right, .top, .bottom
        //return BonsaiController(fromDirection: .bottom, blurEffectStyle: .light, presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, blurEffectStyle: .dark,  presentedViewController: presented, delegate: self)
    }
}
