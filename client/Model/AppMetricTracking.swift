//
//  AppMetricTracking.swift
//  client
//
//  Created by Nurlan Baimbetov on 12.09.2023.
//

import Foundation
import UIKit
import AppTrackingTransparency
import AdSupport

public class AppMetricTracking {
    let METRIC_REQUEST_PATH = "/mobile/device/metric"
    
    public func getMetricRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.METRIC_REQUEST_PATH
        return url
    }

    public func sendAppMetricToServer(
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getMetricRequestUrl(),
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
            result: { response in
                guard let response = response else {
                    error("Empty response")
                    return
                }
                
                let answer = response["answer"] as? String ?? ""
                let err = response["error"] as? String ?? ""
                let result = response["result"] as? [String: Any] ?? [:]

                if answer == "ok" {
                    
                    // Проводятся технические работы
                    if let server = result["server"] as? [String: Any], server["active"] as? Bool == false {
                        if activity is LaunchViewController {
                            let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                            activity.present(vc, animated: true, completion: nil)
                        } else {
                            activity.dismiss(animated: true, completion: {
                                let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                                activity.present(vc, animated: true, completion: nil)
                            })
                        }
                        
                        return
                    }
                    
                    // Проверяем статус ответа
                    let status = result["status"] as? String ?? ""
                    if status == "ok" {
                        let data = result["data"] as? [String: Any] ?? [:]
                        success(data)
                    } else {
                        let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result) ?? "")
                        error(alert_text)
                    }
                } else {
                    let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result) ?? "")
                    error(alert_text)
                }
            }
        )
    }
    
    func getIDFA() -> String {
        if #available(iOS 14, *) {
            if ATTrackingManager.trackingAuthorizationStatus != ATTrackingManager.AuthorizationStatus.authorized {
                return "00000000-0000-0000-0000-000000000000"
            }
        } else {
            if ASIdentifierManager.shared().isAdvertisingTrackingEnabled == false {
                return "00000000-0000-0000-0000-000000000000"
            }
        }
        
        return ASIdentifierManager.shared().advertisingIdentifier.uuidString
    }
}
