//
//  Stories.swift
//  client
//
//  Created by Nurlan Baimbetov on 04.09.2023.
//

import Foundation
import UIKit

public class Stories {
    let STORIES_REQUEST_PATH = "/mobile/stories"
    
    public func getTagRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.STORIES_REQUEST_PATH
        return url
    }

    public func getStoriesFromServer(
        activity: UIViewController,
        params: Any,
        type: String,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        let server = Server()

        var headers = Array<[String: Any]>()
        switch type {
        case "main":
            headers = server.createDefaultHeaders(bearer: true)
            break
        case "estate":
            headers = server.createDefaultHeaders(bearer: true, estate: true)
        default:
            break
        }
        
        server.sendRequestToServer(
            url_string: self.getTagRequestUrl(),
            req_type: "POST",
            req: params,
            headers: headers,
            result: { response in
                let answer = response!["answer"] as! String
                let err = response!["error"] as! String
                let result = response!["result"] as! [String: Any]

                if answer == "ok" {
                    
                    // Проводятся технические работы
                    let server = result["server"] as! [String: Any]
                    if server["active"] as! Bool == false {
                        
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
                    let status = result["status"] as! String
                    if status == "ok" {
                        
                        let data = result["data"] as! [String: Any]
                        
                        success(data)
                        
                    } else {
                        let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                        
                        error(alert_text)
                    }
                } else {
                    let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                    
                    error(alert_text)
                }
            }
        )
    }
}
