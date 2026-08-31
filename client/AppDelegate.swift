//
//  AppDelegate.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.05.2022.
// Мурат

import UIKit
import CoreData
import UserNotifications
import GoogleMaps
import SwiftKeychainWrapper
import Firebase
import FirebaseMessaging
//import MBProgressHUD
//import YandexMobileMetrica
import FBSDKCoreKit
//import FBAudienceNetwork
import AppTrackingTransparency

let CHECK_TOKEN_ANSWER = APP_BUNDLE + "_CHECK_TOKEN_ANSWER"

// Ошибка: DT_TOOLCHAIN_DIR - Ищем во всем проекте "DT_TOOLCHAIN_DIR" и в тех pods в которыз показал ошибку (debug, release) переименовываем в "TOOLCHAIN_DIR"
// Ошибка: SDK does not contain 'libarclite' at the path ...; try increasing the minimum deployment target - Pods->Build Settings->[Нужный pod]::Deployment->iOS Deployment Target=iOS 12

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, MessagingDelegate, UNUserNotificationCenterDelegate {

    var window: UIWindow?
    let notificationCenter = UNUserNotificationCenter.current()
    
    // DEEP LINK (< iOS 13)
    // https://abhiappmobiledeveloper.medium.com/deep-linking-with-android-20124489aa70
    // https://docs.getsocial.im/knowledge-base/android-signing-key-sha256/
    // https://habr.com/ru/articles/423315/
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb {
            let url = userActivity.webpageURL!
            print(url.absoluteString)
            GloVar.shared.setPref(key: PREF_DEEP_LINK, value: url.absoluteString)
        } else {
            GloVar.shared.setPref(key: PREF_DEEP_LINK, value: "")
        }
        
        if GloVar.shared.FOREGROUND_VC is MainPageViewController {
            (GloVar.shared.FOREGROUND_VC as! MainPageViewController).refreshPage()
        } else {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_REFRESH_MAIN_PAGE), object: nil, userInfo: nil)
        }
        
        return true
    }
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // https://www.youtube.com/watch?v=UJree24HWx0
        FirebaseApp.configure()
        Messaging.messaging().delegate = self

        notificationCenter.delegate = self
        /*
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) {success, _ in
            guard success else {
                return
            }
            
            print("Success is APNS registry")
        }
         */
        
        application.registerForRemoteNotifications()
        
        Messaging.messaging().token { token, error in
                   if let token = token {
                       print("FCM token:", token)
                       
                       if token != GloVar.shared.getPref(key: PREF_DEVICE_ID, def: "") {
//                           if GloVar.shared.FOREGROUND_VC != nil {
//                               // AppMetrica - Проверка на новую установку приложения
//                               GloVar.shared.sendAppMetrica(
//                                   activity: GloVar.shared.FOREGROUND_VC!,
//                                   event_name: "Install",
//                                   point: [String: Any](),
//                                   offer: [String: Any](),
//                                   order: [String: Any]()
//                               )
//                               // Facebook - Проверка на новую установку приложения
//                               GloVar.shared.sendFacebook(
//                                   activity: GloVar.shared.FOREGROUND_VC!,
//                                   event_name: "Install",
//                                   point: [String: Any](),
//                                   offer: [String: Any](),
//                                   order: [String: Any]()
//                               )
//                           }

                           GloVar.shared.setPref(key: PREF_DEVICE_ID, value: token)
                           //GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
                           //GloVar.shared.setPref(key: PREF_DEVICE_ID_IS_NEW, value: "1")
                           //GloVar.shared.setPref(key: PREF_ESTATE_DEVICE_ID_IS_NEW, value: "1")
                       }
                   }
               }
               
        
        GMSServices.provideAPIKey(MAP_KEY)
        
//        // Инициализация AppMetrica SDK.
//        let yandex_configuration = YMMYandexMetricaConfiguration.init(apiKey: "8ca2b3c3-5ca0-4d4e-972b-ef4856c6bfeb")
//        YMMYandexMetrica.activate(with: yandex_configuration!)
        
        if UserDefaults.standard.object(forKey: "FirstInstall") == nil {
            
            GloVar.shared.setPref(key: PREF_STORIES_IS_NEW, value: "")
            GloVar.shared.setPref(key: PREF_USER_ID, value: "")
            GloVar.shared.setPref(key: PREF_PHONE, value: "")
            GloVar.shared.setPref(key: PREF_EMAIL, value: "")
            GloVar.shared.setPref(key: PREF_USER_NAME, value: "")
            GloVar.shared.setPref(key: PREF_USER_AVATAR, value: "")
            
            GloVar.shared.setPref(key: PREF_LOCALE, value: "")
            GloVar.shared.setPref(key: PREF_COUNTRY_CODE_PHONE, value: "")
            
            GloVar.shared.setPref(key: PREF_COUNTRY_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_JSON, value: "")
            GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_URL, value: "")
            GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_LANGUAGE_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_LANGUAGE_JSON, value: "")
            GloVar.shared.setPref(key: PREF_CURRENT_CITY_JSON, value: "")
            GloVar.shared.setPref(key: PREF_DEFAULT_DELIVERY_ADDRESS_JSON, value: "")
            GloVar.shared.setPref(key: PREF_DELIVERY_ADDRESS_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_FAVORITE_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_BASKET_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_CABINET_TOKEN, value: "")
            
            GloVar.shared.setPref(key: PREF_SHOW_REFERRAL_BANNER, value: "")
            GloVar.shared.setPref(key: PREF_REFERRAL_CODE, value: "")
            GloVar.shared.setPref(key: PREF_APP_METRICA_ID, value: "")
            GloVar.shared.setPref(key: PREF_APP_METRICA_ID_IS_NEW, value: "")
            
            // Недвижимость (начало)
            GloVar.shared.setPref(key: PREF_ESTATE_STORIES_IS_NEW, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_CABINET_TOKEN, value: "")
            GloVar.shared.setPref(key: PREF_SHOW_ESTATE_WELCOME, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_LOCALE, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_COUNTRY_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_ESTATE_COUNTRY_CODE_PHONE, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_LANGUAGE_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_LANGUAGE_JSON, value: "")
            GloVar.shared.setPref(key: PREF_ESTATE_FAVORITE_LIST_JSON, value: "[]")
            GloVar.shared.setPref(key: PREF_ESTATE_RENT_OUT_ANKETA, value: "")
            // Недвижимость (конец)

            UserDefaults.standard.set(false, forKey: "FirstInstall")
            UserDefaults.standard.synchronize()
        } else {
            
        }

        
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
        // RTL
        UIView.appearance().semanticContentAttribute = .forceLeftToRight

        return true
    }
    
    // ***************************
    // УВЕДОМЛЕНИЯ (НАЧАЛО)
    // ***************************
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        messaging.token {token, error in
            
            // Решение - nw_protocol_boringssl_get_output_frames(1301) [C2.1:2][0x104023d00] get output frames failed, state 8196
            // https://stackoverflow.com/questions/44410572/failed-to-register-for-boringssl-log-debug-updates
            
            guard token != nil else {
                if GloVar.shared.IS_DEBUG {
                    print("error: Failed to register for notifications: \(error!.localizedDescription)")
                }
                return
            }
            
            if token! != GloVar.shared.getPref(key: PREF_DEVICE_ID, def: "") {
                
//                if GloVar.shared.FOREGROUND_VC != nil {
//                    // AppMetrica - Проверка на новую установку приложения
//                    GloVar.shared.sendAppMetrica(
//                        activity: GloVar.shared.FOREGROUND_VC!,
//                        event_name: "Install",
//                        point: [String: Any](),
//                        offer: [String: Any](),
//                        order: [String: Any]()
//                    )
//                    // Facebook - Проверка на новую установку приложения
//                    GloVar.shared.sendFacebook(
//                        activity: GloVar.shared.FOREGROUND_VC!,
//                        event_name: "Install",
//                        point: [String: Any](),
//                        offer: [String: Any](),
//                        order: [String: Any]()
//                    )
//                }

                GloVar.shared.setPref(key: PREF_DEVICE_ID, value: token!)
                GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
                GloVar.shared.setPref(key: PREF_DEVICE_ID_IS_NEW, value: "1") 
                GloVar.shared.setPref(key: PREF_ESTATE_DEVICE_ID_IS_NEW, value: "1")
            }
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // При приходе уведомления при открытом приложении
        if GloVar.shared.NOW_UNDER_CONSTRUCTION {
            return
        }
        
        /*
        let userInfo = notification.request.content.userInfo

        let data = (userInfo["data"] as! String).data(using: .utf8)!
        do {
            if let body = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String : Any] {
                GloVar.shared.NOTIFICATION_BODY = body
                GloVar.shared.NOTIFICATION_BODY!["category"] = (userInfo["aps"] as! [String: Any])["category"]!
            } else {
                GloVar.shared.NOTIFICATION_BODY = nil
            }
        } catch let error as NSError {
            GloVar.shared.NOTIFICATION_BODY = nil
            print(error)
        }

        if userInfo.count == 0 {
            return
        }
        
        let aps = userInfo["aps"] as! [String : Any]
        self.showNotification(aps: aps)
        */

        let userInfo = notification.request.content.userInfo
        
        let data = (userInfo["data"] as! String).data(using: .utf8)!
        do {
            if let body = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String : Any] {
                GloVar.shared.NOTIFICATION_BODY = body
                GloVar.shared.NOTIFICATION_BODY!["category"] = (userInfo["aps"] as! [String: Any])["category"]!
            } else {
                GloVar.shared.NOTIFICATION_BODY = nil
            }
        } catch let error as NSError {
            GloVar.shared.NOTIFICATION_BODY = nil
            print(error)
        }
        
        
        if GloVar.shared.IS_DEBUG {
            print(userInfo)
        }

        Messaging.messaging().appDidReceiveMessage(userInfo)
        completionHandler([.alert, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // При нажатии на уведомление при открытом/закрытом приложении
        if GloVar.shared.NOW_UNDER_CONSTRUCTION {
            return
        }

        let userInfo = response.notification.request.content.userInfo
    
        let data_str = (userInfo["data"] as! String).data(using: .utf8)!
        do {
            if let data = try JSONSerialization.jsonObject(with: data_str, options: .allowFragments) as? [String : Any] {
                GloVar.shared.NOTIFICATION_BODY = data
                GloVar.shared.NOTIFICATION_BODY!["category"] = (userInfo["aps"] as! [String: Any])["category"]!
            } else {
                GloVar.shared.NOTIFICATION_BODY = nil
            }
        } catch let error as NSError {
            GloVar.shared.NOTIFICATION_BODY = nil
            print(error)
        }
        
        if GloVar.shared.IS_DEBUG {
            print(userInfo)
        }

        // Если приложение еще в стеке
        if GloVar.shared.FOREGROUND_VC != nil {
            if GloVar.shared.NOTIFICATION_BODY != nil {
                switch GloVar.shared.NOTIFICATION_BODY!["category"] as! String {
                case "shop.yaberry.client.estate_open_my_booking_item":
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        GloVar.shared.NOTIFICATION_BODY = nil
                        return
                    }
                    let id: Int = GloVar.shared.NOTIFICATION_BODY!["id"] as! Int
                    let intent = GloVar.shared.FOREGROUND_VC?.storyboard?.instantiateViewController(withIdentifier: "EstateToRentMyBookingItemVC") as! EstateToRentMyBookingItemViewController
                    intent.item_id = id
                    GloVar.shared.FOREGROUND_VC?.present(intent, animated: false, completion: nil)
                    break
                case "shop.yaberry.client.estate_open_rent_out_item": //shop.yaberry.client.realty_open_rent_out_item
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        GloVar.shared.NOTIFICATION_BODY = nil
                        return
                    }
                    let id: Int = GloVar.shared.NOTIFICATION_BODY!["id"] as! Int
                    let intent = GloVar.shared.FOREGROUND_VC?.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemVC") as! EstateRentOutItemViewController
                    intent.item_id = id
                    GloVar.shared.FOREGROUND_VC?.present(intent, animated: false, completion: nil)
                    break
                case "shop.yaberry.client.realty_open_rent_out_item":
                    let profile = ProfileEstate()
                    if profile.getCabinetToken() == "" {
                        GloVar.shared.NOTIFICATION_BODY = nil
                        return
                    }
                    let id: Int = GloVar.shared.NOTIFICATION_BODY!["id"] as! Int
                    let intent = GloVar.shared.FOREGROUND_VC?.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemVC") as! RealtySellOutItemViewController
                    intent.item_id = id
                    GloVar.shared.FOREGROUND_VC?.present(intent, animated: false, completion: nil)
                    break
                case "shop.yaberry.client.velosharing":
                    let profile = Profile()
                    if profile.getCabinetToken() == "" {
                        GloVar.shared.NOTIFICATION_BODY = nil
                        return
                    }
                    if let id: Int = GloVar.shared.NOTIFICATION_BODY!["id"] as? Int {
                        let vc = VelosharingItemDetailVC(product: VelosharingProduct(dictionary: ["id": id]))
                        GloVar.shared.FOREGROUND_VC?.present(vc, animated: false, completion: nil)
                        return
                    }
                    let vc = MainVelosharingVC()
                    GloVar.shared.FOREGROUND_VC?.present(vc, animated: false, completion: nil)
                    break
                default:
                    break
                }
                GloVar.shared.NOTIFICATION_BODY = nil
            }
        }
        
        Messaging.messaging().appDidReceiveMessage(userInfo)
        completionHandler()
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        // Если получено сообщение, когда приложение находится в фоновом режиме,
        // этот обратный вызов не будет запущен до тех пор, пока пользователь не
        // коснется уведомления
        
        if GloVar.shared.NOW_UNDER_CONSTRUCTION {
            return
        }
        
        let data = (userInfo["data"] as! String).data(using: .utf8)!
        do {
            if let body = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String : Any] {
                GloVar.shared.NOTIFICATION_BODY = body
                GloVar.shared.NOTIFICATION_BODY!["category"] = (userInfo["aps"] as! [String: Any])["category"]!
            } else {
                GloVar.shared.NOTIFICATION_BODY = nil
            }
        } catch let error as NSError {
            GloVar.shared.NOTIFICATION_BODY = nil
            print(error)
        }
        
        if GloVar.shared.IS_DEBUG {
            print(userInfo)
        }
        
        // Тихие уведомления
        //completionHandler(UIBackgroundFetchResult.newData)
        
        Messaging.messaging().appDidReceiveMessage(userInfo)
        completionHandler(.noData)
    }

    
    // Если призошла ошибка при регистрации DEVICE_ID
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        if GloVar.shared.IS_DEBUG {
            print("error: Failed to register for notifications: \(error.localizedDescription)")
        }
        //GloVar.shared.DEVICE_ID = ""
        GloVar.shared.setPref(key: PREF_DEVICE_ID, value: "")
    }
    
    
    
    // Открытие после получения DEVICE_ID (PUSH)
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        
        let tokenParts = deviceToken.map { data -> String in
            return String(format: "%02.2hhx", data)
        }
        let new_token = tokenParts.joined()
    
        
        
        GloVar.shared.setPref(key: PREF_DEVICE_ID, value: new_token)
//        sendNewTokenToServer(token: new_token)
    }
     
    
    /*
    // Когда пришло уведомление
    private func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        completionHandler([.alert, .sound, .badge])
    }
     */
    
    /*
    // Открытие приложения после нажатия на уведомление
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) {
        
        if GloVar.shared.NOW_UNDER_CONSTRUCTION {
            return
        }

        /*
        let body = userInfo["body"] as! [String: Any]
        let aps = userInfo["aps"] as! [String: Any]
        
        if GloVar.shared.IS_DEBUG {
            print("push body = \(body)")
        }
        
        let answer_str = object_to_json_str(from: body)
        
        var dataToSend: [String : Any]?
        if answer_str != "json_error" {
            dataToSend = [
                "answer": body,
                "text": aps,
                "error": ""
                ]
        }
        
        let nc = NotificationCenter.default
        nc.post(name: NSNotification.Name(NOTIFICATION_RESULT), object: nil, userInfo: dataToSend as [String : Any]?)
        */
        
        /*
        if GloVar.shared.NOTIFICATION_BODY == nil {
           GloVar.shared.NOTIFICATION_BODY = body
        }
        */
        
        /*
        (UIApplication.shared.keyWindow?.rootViewController as! PreloaderViewController).NOTIFICATION_BODY = body
        */
    }
     */
    
    func showNotification(aps: [String: Any]) {
        let alert = aps["alert"] as! [String: String]
        if #available(iOS 10.0, *) {
            let content = UNMutableNotificationContent()
            content.title = alert["title"]!
            content.body = alert["body"]!
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
            let request = UNNotificationRequest(identifier: "push", content: content, trigger: trigger)
            
            //UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
            notificationCenter.add(request, withCompletionHandler: nil)
        } else {
            let localNotification = UILocalNotification()
            localNotification.alertAction = "push"
            localNotification.soundName = UILocalNotificationDefaultSoundName
            localNotification.alertTitle = alert["title"]
            localNotification.alertBody = alert["body"]
            localNotification.fireDate = Date()
            UIApplication.shared.scheduleLocalNotification(localNotification)
        }
        
    }
    // ***************************
    // УВЕДОМЛЕНИЯ (КОНЕЦ)
    // ***************************


    func applicationWillResignActive(_ application: UIApplication) {
        // Отправляется, когда приложение собирается перейти из активного в неактивное состояние.
        // Это может произойти для определенных типов временных прерываний (таких как входящий телефонный звонок или SMS-сообщение)
        // или когда пользователь выходит из приложения и начинает переход в фоновое состояние.
        
        // Используйте этот метод для приостановки текущих задач, отключения таймеров и аннулирования обратных вызовов рендеринга графики.
        // Игры должны использовать этот метод, чтобы приостановить игру.
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Используйте этот метод для освобождения общих ресурсов, сохранения пользовательских данных,
        // аннулирования таймеров и сохранения достаточного количества информации о состоянии приложения,
        // чтобы восстановить приложение в его текущем состоянии в случае, если оно будет прекращено позднее.
        
        // Если ваше приложение поддерживает фоновое выполнение,
        // этот метод вызывается вместо applicationWillTerminate: когда пользователь завершает работу.
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Вызывается как часть перехода из фона в активное состояние;
        // здесь вы можете отменить многие изменения, внесенные при входе в фон.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Перезапускаем любые задачи, которые были приостановлены (или еще не запущены),
        // когда приложение было неактивно. Если приложение ранее было в фоновом режиме,
        // при необходимости обновите пользовательский интерфейс.
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Вызывается, когда приложение собирается завершить работу. Сохраните данные, если это необходимо.
        // Смотрите также applicationDidEnterBackground :.
        
        // Сохраняет изменения в контексте управляемого объекта приложения до его завершения.
        self.saveContext()
    }

    // MARK: - Core Data stack

    @available(iOS 10.0, *)
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         Постоянный контейнер для приложения. Эта реализация создает и возвращает контейнер,
         загрузив в него хранилище для приложения. Это свойство является необязательным,
         поскольку существуют допустимые условия ошибки, которые могут привести к сбою создания хранилища.
        */
        let container = NSPersistentContainer(name: "shop.yaberry.client")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Заменить эту реализацию кодом для правильной обработки ошибки.
                
                // fatalError () заставляет приложение генерировать журнал сбоя и завершать работу.
                // Вы не должны использовать эту функцию в приложении доставки, хотя это может быть полезно во время разработки.
                 
                /*
                 Типичные причины ошибки здесь включают в себя:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Проверьте сообщение об ошибке, чтобы определить, в чем проблема.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    func saveContext () {
        if #available(iOS 10.0, *) {
            _ = persistentContainer.viewContext
        } else {
            // Fallback on earlier versions
        }
        //if context.hasChanges {
           //do {
             //   try context.save()
            //} catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
              //  let nserror = error as NSError
              //  fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            //}
    }
    
    

    // MARK: UISceneSession Lifecycle

    @available(iOS 13.0, *)
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    @available(iOS 13.0, *)
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
}
