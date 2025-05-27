//
//  Permissions.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.05.2022.
//

import UIKit
import AVFoundation
import EventKit
import Contacts
import AddressBook
import CoreMotion
import Speech
import AVFoundation
import MediaPlayer
import UserNotifications
import MapKit
import Photos

public func showPermissionSettingsAlert(activity: UIViewController) {
    let alertController = UIAlertController(
        title: setLocale(name: "ACCESS_DISABLED"),
        message: setLocale(name: "TURN_IT_ON"),
        preferredStyle: .alert
    )
    let cancelAction = UIAlertAction(
        title: setLocale(name: "CANCEL"),
        style: .cancel,
        handler: nil
    )
    
    alertController.addAction(cancelAction)
    
    let openAction = UIAlertAction(
        title: setLocale(name: "SETTINGS"),
        style: .default
    ) {(action) in
        if let url = URL(string: UIApplication.openSettingsURLString) {
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                // Fallback on earlier versions
            }
        }
    }
    
    alertController.addAction(openAction)
    
    activity.present(alertController, animated: true, completion: nil)
}

public func showPermissionSettingsAlert(activity: UIViewController, access_for: String) {
    let alertController = UIAlertController(
        title: setLocale(name: "ACCESS_DISABLED") + " (" + access_for + ")",
        message: setLocale(name: "TURN_IT_ON"),
        preferredStyle: .alert
    )
    let cancelAction = UIAlertAction(
        title: setLocale(name: "CANCEL"),
        style: .cancel,
        handler: nil
    )
    
    alertController.addAction(cancelAction)
    
    let openAction = UIAlertAction(
        title: setLocale(name: "SETTINGS"),
        style: .default
    ) {(action) in
        if let url = URL(string: UIApplication.openSettingsURLString) {
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                // Fallback on earlier versions
            }
        }
    }
    
    alertController.addAction(openAction)
    
    activity.present(alertController, animated: true, completion: nil)
}

/*
public func requestPermissionCalendar(withCompletionHandler сompletionHandler: @escaping ()->()?) {
    let eventStore = EKEventStore()
    eventStore.requestAccess(to: EKEntityType.event, completion: {
        (accessGranted: Bool, error: Error?) in
        DispatchQueue.main.async {
            сompletionHandler()
        }
    })
}
*/

// **************
// Календарь
// **************
public func permissionCalendarIsAuthorized() -> Bool {
    return EKEventStore.authorizationStatus(for: EKEntityType.event) == .authorized
}

public func permissionCalendarIsDenied() -> Bool {
    return EKEventStore.authorizationStatus(for: EKEntityType.event) == .denied
}

public func requestPermissionCalendar(activity: UIViewController) {
    let eventStore = EKEventStore()
    eventStore.requestAccess(to: EKEntityType.event, completion: {
        (accessGranted: Bool, error: Error?) in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
             */
        }
    })
}

// **************
// Контакты
// **************
public func permissionContactsIsAuthorized() -> Bool {
    if #available(iOS 9.0, *) {
        return CNContactStore.authorizationStatus(for: .contacts) == .authorized
    } else {
        return ABAddressBookGetAuthorizationStatus() == .authorized
    }
}

public func permissionContactsIsDenied() -> Bool {
    if #available(iOS 9.0, *) {
        return CNContactStore.authorizationStatus(for: .contacts) == .denied
    } else {
        return ABAddressBookGetAuthorizationStatus() == .denied
    }
}

public func requestPermissionContacts(activity: UIViewController) {
    if #available(iOS 9.0, *) {
        let store = CNContactStore()
        store.requestAccess(for: .contacts, completionHandler: { (granted, error) in
            DispatchQueue.main.async {
                /*
                (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
                if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                    (activity as! PermissionsViewController).table_view.reloadData()
                } else {
                    (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
                }
                 */
            }
        })
    } else {
        let addressBookRef: ABAddressBook = ABAddressBookCreateWithOptions(nil, nil).takeRetainedValue()
        ABAddressBookRequestAccessWithCompletion(addressBookRef) {
            (granted: Bool, error: CFError?) in
            DispatchQueue.main.async() {
                /*
                (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
                if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                    (activity as! PermissionsViewController).table_view.reloadData()
                } else {
                    (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
                }
                 */
            }
        }
    }
}

// **************
// Движение
// **************
public func permissionMotionIsAuthorized() -> Bool {
    if #available(iOS 11.0, *) {
        return CMMotionActivityManager.authorizationStatus() == .authorized
    }
    return false
}

public func permissionMotionIsDenied() -> Bool {
    if #available(iOS 11.0, *) {
        return CMMotionActivityManager.authorizationStatus() == .denied
    }
    return false
}

public func requestPermissionMotion(activity: UIViewController) {
    let manager = CMMotionActivityManager()
    let today = Date()
    
    manager.queryActivityStarting(from: today, to: today, to: OperationQueue.main, withHandler: { (activities: [CMMotionActivity]?, error: Error?) -> () in
        
        /*
        (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
        if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
            (activity as! PermissionsViewController).table_view.reloadData()
        } else {
            (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
        }
         */

        manager.stopActivityUpdates()
    })
}

// **************
// Напоминания
// **************
public func permissionRemaindesIsAuthorized() -> Bool {
    return EKEventStore.authorizationStatus(for: EKEntityType.reminder) == .authorized
}

public func permissionRemaindesIsDenied() -> Bool {
    return EKEventStore.authorizationStatus(for: EKEntityType.reminder) == .denied
}

public func requestPermissionReminders(activity: UIViewController) {
    let eventStore = EKEventStore()
    eventStore.requestAccess(to: EKEntityType.reminder, completion: {
        (accessGranted: Bool, error: Error?) in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
             */
        }
    })
}

// **************
// Распознавание речи
// **************
public func permissionSpeechIsAuthorized() -> Bool {
    return SFSpeechRecognizer.authorizationStatus() == .authorized
}

public func permissionSpeechIsDenied() -> Bool {
    return SFSpeechRecognizer.authorizationStatus() == .denied
}

public func requestPermissionSpeech(activity: UIViewController) {
    SFSpeechRecognizer.requestAuthorization { status in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
             */
        }
    }
}

// **************
// Микрофон
// **************
public func permissionMicrophoneIsAuthorized() -> Bool {
    return AVAudioSession.sharedInstance().recordPermission == .granted
}

public func permissionMicrophoneIsDenied() -> Bool {
    return AVAudioSession.sharedInstance().recordPermission == .denied
}

public func requestPermissionMicrophone(activity: UIViewController) {
    AVAudioSession.sharedInstance().requestRecordPermission {
        granted in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
             */
        }
    }
}

// **************
// Медиа библиотека (виде и звуки)
// **************
public func permissionMediaLibraryIsAuthorized() -> Bool {
    return MPMediaLibrary.authorizationStatus() == .authorized
}

public func permissionMediaLibraryIsDenied() -> Bool {
    return MPMediaLibrary.authorizationStatus() == .denied
}

public func requestPermissionMediaLibrary(activity: UIViewController) {
    MPMediaLibrary.requestAuthorization() { status in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
             */
        }
    }
}





// **************
// Уведомления
// **************
public func permissionNotificationIsAuthorized() -> Bool {
    guard let authorizationStatus = fetchAuthorizationStatus() else { return false }
    return authorizationStatus == .authorized
}

public func permissionNotificationIsDenied() -> Bool {
    guard let authorizationStatus = fetchAuthorizationStatus() else { return false }
    return authorizationStatus == .denied
}

public func fetchAuthorizationStatus() -> UNAuthorizationStatus? {
    var notificationSettings: UNNotificationSettings?
    let semaphore = DispatchSemaphore(value: 0)
    
    DispatchQueue.global().async {
        UNUserNotificationCenter.current().getNotificationSettings { setttings in
            notificationSettings = setttings
            semaphore.signal()
        }
    }
    
    semaphore.wait()
    return notificationSettings?.authorizationStatus
}

public func requestPermissionNotification(activity: UIViewController) {
    if #available(iOS 10.0, *) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) {
            (granted, error) in
            UNUserNotificationCenter.current().delegate = activity as? UNUserNotificationCenterDelegate
            
            guard granted else {
                return
            }
            getNotificationSettings()
            /*
            DispatchQueue.main.async {
                (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
                (activity as! PermissionsViewController).table_view.reloadData()
            }
            */
        }
    } else {
        getNotificationSettings()
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            (activity as! PermissionsViewController).table_view.reloadData()
            */
        }
    }
}

// **************
// Местоположение
// **************
public func permissionLocationIsAuthorized() -> Bool {
    return CLLocationManager.authorizationStatus() == .authorizedAlways || CLLocationManager.authorizationStatus() == .authorizedWhenInUse
}

public func permissionLocationIsDenied() -> Bool {
    return CLLocationManager.authorizationStatus() == .denied
}

// **************
// Камера
// **************
public func permissionCameraIsAuthorized() -> Bool {
    return AVCaptureDevice.authorizationStatus(for: AVMediaType.video) == AVAuthorizationStatus.authorized
}

public func permissionCameraIsDenied() -> Bool {
    return AVCaptureDevice.authorizationStatus(for: AVMediaType.video) == AVAuthorizationStatus.denied
}

public func requestPermissionCamera(activity: UIViewController) {
    AVCaptureDevice.requestAccess(for: AVMediaType.video, completionHandler: {
        finished in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
            */
        }
    })
}

// **************
// Фотографии
// **************
public func permissionPhotoLibraryIsAuthorized() -> Bool {
    return PHPhotoLibrary.authorizationStatus() == PHAuthorizationStatus.authorized
}

public func permissionPhotoLibraryIsDenied() -> Bool {
    return PHPhotoLibrary.authorizationStatus() == PHAuthorizationStatus.denied
}

public func requestPermissionPhotoLibrary(activity: UIViewController) {
    PHPhotoLibrary.requestAuthorization({
        finished in
        DispatchQueue.main.async {
            /*
            (activity as! PermissionsViewController).DENIED_PERMISSION_LIST = GloVar.shared.getDeniedPermissions()
            if (activity as! PermissionsViewController).DENIED_PERMISSION_LIST.count > 0 {
                (activity as! PermissionsViewController).table_view.reloadData()
            } else {
                (activity as! PermissionsViewController).dismiss(animated: true, completion: nil)
            }
            */
        }
    })
}
