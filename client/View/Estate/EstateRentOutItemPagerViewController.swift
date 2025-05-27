//
//  EstateRentOutItemPagerViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 04.08.2023.
//

import UIKit

class EstateRentOutItemPagerViewController: UIPageViewController {
    
    var item_id: Int?
    weak var parentVC: EstateRentOutItemViewController?
    
    fileprivate var items: [UIViewController] = []
    var currentIndex = 0
    let controllerIdentifierArray = [
        "EstateRentOutItemAdsVC",
        "EstateRentOutItemBookingVC"
    ]
    private(set) lazy var orderedViewControllers: [UIViewController] = {
        return [
            self.newChildViewController(controllerIdentifier: controllerIdentifierArray[0]),
            self.newChildViewController(controllerIdentifier: controllerIdentifierArray[1])
        ]}()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        dataSource = self
        delegate = self
        
        if let firstViewController = orderedViewControllers.first {
            setViewControllers([firstViewController], direction: .forward, animated: true, completion: nil)
        }
    }
    
    private func newChildViewController(controllerIdentifier: String) -> UIViewController {
        let vc = UIStoryboard(name: "Main", bundle: nil) .
            instantiateViewController(withIdentifier: controllerIdentifier)
        switch controllerIdentifier {
        case "EstateRentOutItemAdsVC":
            (vc as! EstateRentOutItemAdsViewController).item_id = self.item_id
            (vc as! EstateRentOutItemAdsViewController).parentVC = self.parentVC
        case "EstateRentOutItemBookingVC":
            (vc as! EstateRentOutItemBookingViewController).item_id = self.item_id
            (vc as! EstateRentOutItemBookingViewController).parentVC = self.parentVC
        default:
            break
        }
        return vc
    }
    
    
    // Обновляем контроллер страницы, передав индекс текущей вкладки
    // - Параметры:
    // - index: вкладка, на которую мы переходим
    // - direction: направление свайпа
    func setControllerWithIndex(index: Int,direction: UIPageViewController.NavigationDirection ){
        setViewControllers([orderedViewControllers[index]], direction: direction, animated: true, completion: nil)
    }
    
    // Сравниваем текущий индекс со следующим индексом, к которому пользователь пролистнул, и решаем, следует ли использовать forward или backwords
    // - Параметры:
    //  - currentIndex: индекс вкладки, на которой мы сейчас находимся
    //  - nextIndex: индекс вкладки, на которую мы переходим
    func changeViewController(currentIndex: Int, nextIndex: Int){
        switch nextIndex {
        case 0:
            if nextIndex > currentIndex {
                setControllerWithIndex(index: 0, direction: .forward)
            } else {
                setControllerWithIndex(index: 0, direction: .reverse)
            }
        case 1:
            if nextIndex > currentIndex{
                setControllerWithIndex(index: 1, direction: .forward)
            } else {
                setControllerWithIndex(index: 1, direction: .reverse)
            }
        case 2:
            if nextIndex > currentIndex{
                setControllerWithIndex(index: 2, direction: .forward)
            } else {
                setControllerWithIndex(index: 2, direction: .reverse)
            }
        default:
            if nextIndex > currentIndex{
                setControllerWithIndex(index: 0, direction: .forward)
            }else{
                setControllerWithIndex(index: 0, direction: .reverse)
            }
        }
    }
}
extension EstateRentOutItemPagerViewController: UIPageViewControllerDataSource {
    
    func pageViewController(_: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        
        guard let viewControllerIndex = orderedViewControllers.firstIndex(of: viewController) else {
            return nil
        }
        let previousIndex = viewControllerIndex - 1
        
        guard previousIndex >= 0 else {
            return nil
        }
        
        guard orderedViewControllers.count > previousIndex else {
            return nil
        }
        
        return orderedViewControllers[previousIndex]
    }
    
    func pageViewController(_: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let viewControllerIndex = orderedViewControllers.firstIndex(of: viewController) else {
            return nil
        }
        
        let nextIndex = viewControllerIndex + 1
        let orderedViewControllersCount = orderedViewControllers.count
        
        guard orderedViewControllersCount != nextIndex else {
            return nil
        }
        
        guard orderedViewControllersCount > nextIndex else {
            return nil
        }
        
        return orderedViewControllers[nextIndex]
    }
    
//    func presentationCount(for pageViewController: UIPageViewController) -> Int {
//        <#code#>
//    }
    
    func presentationIndex(for _: UIPageViewController) -> Int {
        guard let firstViewController = viewControllers?.first,
            let firstViewControllerIndex = items.firstIndex(of: firstViewController) else {
                return 0
        }
        
        return firstViewControllerIndex
    }
}

extension EstateRentOutItemPagerViewController: UIPageViewControllerDelegate {
    
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if completed {
            if let currentViewController = pageViewController.viewControllers?.first,
                let index = orderedViewControllers.firstIndex(of: currentViewController) {
                currentIndex = index
                let indexDict:[String: Int] = ["index": currentIndex]
                
                // Отправляем уведомление
                let nc = NotificationCenter.default
                nc.post(name: NSNotification.Name(BROADCAST_RENT_OUT_ITEM_UPDATE_TABS), object: nil, userInfo: indexDict)
            }
        }
        
    }
}

