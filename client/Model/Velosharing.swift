//
//  Velosharing.swift
//  client
//
//  Created by Ualikhan Sabden on 21.09.2024.
//

import Foundation
import UIKit

public class Velosharing {
    let VELOSHARING_REQUEST_PATH = "/mobile/velosharing"
    
    public func getVelosharingRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.VELOSHARING_REQUEST_PATH
        return url
    }

    public func getVelosharingProductsFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/products",
            req_type: "GET",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        let data = result["data"] as! Array<[String: Any]>
                        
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
    
    
    public func postVelosharingFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl(),
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        let data = result["data"] as? [String: Any] ?? [:]
                        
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
    
    public func getVelosharingProductDetailFromServer(
        activity: UIViewController,
        id: String,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/" + id,
            req_type: "GET",
            req: params,
            headers: server.createDefaultHeaders(),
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
    
    
    public func getVelosharingProductDetailMapFromServer(
        activity: UIViewController,
        id: String,
        params: Any,
        success: @escaping ([[String: Any]]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/" + id + "/stores",
            req_type: "GET",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        let data = result["data"] as! [[String: Any]]
                        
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
    
    public func postOrdersHistoryVelosharingFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/orders",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [String: Any] ?? [:]
                        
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
    
    public func getVelosharingHistoryDetailFromServer(
        activity: UIViewController,
        id: String,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/orders" + "/" + id,
            req_type: "GET",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
    
    public func postVelosharingOrderPrepareFromServer(
        activity: UIViewController,
        id: Int,
        params: Any,
        success: @escaping ([[String: Any]]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/\(id)" + "/order-prepare",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [[String: Any]] ?? [[:]]
                        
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
    
    public func postVelosharingOrderCreateFromServer(
        activity: UIViewController,
        id: Int,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/\(id)" + "/order-create",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [String: Any] ?? [:]
                        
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
    
    public func postVelosharingOrderCancelFromServer(
        activity: UIViewController,
        id: Int,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/orders" + "/\(id)" + "/cancel",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [String: Any] ?? [:]
                        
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
    
    public func postVelosharingOrderPrepareRenewFromServer(
        activity: UIViewController,
        id: Int,
        params: Any,
        success: @escaping ([[String: Any]]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/orders" + "/\(id)" + "/renewal-prepare",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [[String: Any]] ?? [[:]]
                        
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
    
    public func postVelosharingOrderRenewFromServer(
        activity: UIViewController,
        id: Int,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/orders" + "/\(id)" + "/renewal-create",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [String: Any] ?? [:]
                        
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
    
    public func postVelosharingOrderPenaltyPayFromServer(
        activity: UIViewController,
        id: Int,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getVelosharingRequestUrl() + "/orders" + "/\(id)" + "/penalty",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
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
                        
                        let data = result["data"] as? [String: Any] ?? [:]
                        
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


struct VelosharingMain {
    var share_link: String
    var banners: VelosharingBanners
    var catalogs: [VelosharingCatalogs]
    var products: VelosharingProducts
    
    init(dictionary: [String: Any]) {
        // Инициализация поля share_link
        share_link = dictionary["share_link"] as? String ?? ""
        
        // Инициализация поля banners
        if let bannersDict = dictionary["banners"] as? [String: Any] {
            banners = VelosharingBanners(dictionary: bannersDict)
        } else {
            banners = VelosharingBanners(items: [])
        }
        
        // Инициализация поля catalogs
        catalogs = (dictionary["catalogs"] as? [[String: Any]])?.map { VelosharingCatalogs(dictionary: $0) } ?? []
        
        // Инициализация поля products
        if let productsDict = dictionary["products"] as? [String: Any] {
            products = VelosharingProducts(dictionary: productsDict)
        } else {
            products = VelosharingProducts(items: [])
        }
    }
    
    struct VelosharingBanners {
        var items: [VelosharingBanner]
        
        init(items: [VelosharingBanner] = []) {
            self.items = items
        }
        
        init(dictionary: [String: Any]) {
            self.items = (dictionary["items"] as? [[String: Any]])?.map { VelosharingBanner(dictionary: $0) } ?? []
        }
        
        func toDictionary() -> [String: Any] {
            return ["items": items.map { $0.toDictionary() }]
        }
    }

    struct VelosharingProducts {
        var items: [VelosharingProduct]
        
        init(items: [VelosharingProduct] = []) {
            self.items = items
        }
        
        init(dictionary: [String: Any]) {
            self.items = (dictionary["items"] as? [[String: Any]])?.map { VelosharingProduct(dictionary: $0) } ?? []
        }
        
        func toDictionary() -> [String: Any] {
            return ["items": items.map { $0.toDictionary() }]
        }
    }
}

struct VelosharingBanner {
    var id: Int
    var image: String
    var velosharing: VelosharingCatalogs?
    
    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.image = dictionary["image"] as? String ?? ""
        if let velosharingDict = dictionary["velosharing"] as? [String: Any] {
            self.velosharing = VelosharingCatalogs(dictionary: velosharingDict)
        } else {
            self.velosharing = nil
        }
    }
    
    func toDictionary() -> [String: Any] {
        var result: [String: Any] = ["id": id, "image": image]
        if let velosharing = velosharing {
            result["velosharing"] = velosharing.toDictionary()
        }
        return result
    }
}

struct VelosharingCatalogs {
    var id: Int
    var name: String
    
    init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
    
    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.name = dictionary["name"] as? String ?? ""
    }
    
    func toDictionary() -> [String: Any] {
        return ["id": id, "name": name]
    }
}

struct VelosharingProduct {
    var id: Int
    var price: String
    var name: String
    var tag: VelosharingProductTags?
    var images: [String]
    var images_small: [String]
    
    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.price = dictionary["price"] as? String ?? ""
        self.name = dictionary["name"] as? String ?? ""
        self.tag = (dictionary["tag"] as? [String: Any]).flatMap { VelosharingProductTags(dictionary: $0) }
        self.images = dictionary["images"] as? [String] ?? []
        self.images_small = dictionary["images_small"] as? [String] ?? []
    }
    
    func toDictionary() -> [String: Any] {
        var result: [String: Any] = ["id": id, "price": price, "name": name, "images": images, "images_small": images_small]
        if let tag = tag {
            result["tag"] = tag.toDictionary()
        }
        return result
    }
}

struct VelosharingProductTags {
    var name: String
    var color: String
    var icon: String
    
    init(dictionary: [String: Any]) {
        self.name = dictionary["name"] as? String ?? ""
        self.color = dictionary["color"] as? String ?? ""
        self.icon = dictionary["icon"] as? String ?? ""
    }
    
    func toDictionary() -> [String: Any] {
        return ["name": name, "color": color, "icon": icon]
    }
}


struct VelosharingDetail {
    var id: Int
    var name: String
    var price: String
    var tag: VelosharingProductTags
    var quantity: Int
    var desc: String
    var images: [String]
    var share_link: String
    var params: [VelosharingDetailParams]
    var buttons: VelosharingDetailButtons
    
    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.name = dictionary["name"] as? String ?? ""
        self.price = dictionary["price"] as? String ?? ""
        self.tag = VelosharingProductTags(dictionary: dictionary["tag"] as? [String: Any] ?? [:])
        self.quantity = dictionary["quantity"] as? Int ?? 0
        self.desc = dictionary["desc"] as? String ?? ""
        self.images = dictionary["images"] as? [String] ?? []
        self.share_link = dictionary["share_link"] as? String ?? ""
        self.params = (dictionary["params"] as? [[String: Any]] ?? []).map { VelosharingDetailParams(dictionary: $0) }
       
        if let buttonsDict = dictionary["buttons"] as? [String: Any] {
            buttons = VelosharingDetailButtons(dictionary: buttonsDict)
        } else {
            buttons = VelosharingDetailButtons(dictionary: [:])
        }
    }
    
    func toDictionary() -> [String: Any] {
        var result: [String: Any] = ["id": id,
                                     "name": name,
                                     "price": price,
                                     "quantity": quantity,
                                     "desc": desc,
                                     "images": images,
                                     "share_link": share_link,
                                     "params": params.map { $0.toDictionary() },
                                     "buttons": buttons.toDictionary(),
                                     "tag": tag.toDictionary()
        ]
        
        return result
    }
}

struct VelosharingDetailParams {
    var name: String
    var value: String
    
    init(dictionary: [String: Any]) {
        self.name = dictionary["name"] as? String ?? ""
        self.value = dictionary["value"] as? String ?? ""
    }
    
    func toDictionary() -> [String: Any] {
        var result: [String: Any] = ["name": name, "value": value]
        return result
    }
}

struct VelosharingDetailButtons {
    var can_order: Bool
    
    init(dictionary: [String: Any]) {
        self.can_order = dictionary["can_order"] as? Bool ?? false
    }
    
    func toDictionary() -> [String: Any] {
        var result: [String: Any] = ["can_order": can_order]
        return result
    }
}


struct VelosharingMapDetail {
    var id: Int
    var name: String
    var address: String
    var quantity: Int
    var workingTime: String
    var lat: Double
    var lng: Double
    
    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.name = dictionary["name"] as? String ?? ""
        self.address = dictionary["address"] as? String ?? ""
        self.quantity = dictionary["quantity"] as? Int ?? 0
        self.workingTime = dictionary["working_time"] as? String ?? ""
        self.lat = dictionary["lat"] as? Double ?? 0.0
        self.lng = dictionary["lng"] as? Double ?? 0.0
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "name": name,
            "address": address,
            "quantity": quantity,
            "working_time": workingTime,
            "lat": lat,
            "lng": lng
        ]
    }
}



struct VelosharingHistoryMain {
    var items: [VelosharingHistory]
    
    init(items: [VelosharingHistory] = []) {
        self.items = items
    }
    
    init(dictionary: [String: Any]) {
        self.items = (dictionary["items"] as? [[String: Any]])?.map { VelosharingHistory(dictionary: $0) } ?? []
    }
    
    func toDictionary() -> [String: Any] {
        return ["items": items.map { $0.toDictionary() }]
    }
}

struct VelosharingHistory {
    var id: Int
    var cost: String
    var date_from: String
    var date_to: String
    var velosharing: VelosharingData
    var payment: VelosharingPaymentData
    var status: VelosharingPaymentData
    
    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.cost = dictionary["cost"] as? String ?? ""
        self.date_from = dictionary["date_from"] as? String ?? ""
        self.date_to = dictionary["date_to"] as? String ?? ""
        self.velosharing = VelosharingData(dictionary: dictionary["velosharing"] as? [String: Any] ?? [:])
        self.payment = VelosharingPaymentData(dictionary: dictionary["payment"] as? [String: Any] ?? [:])
        self.status = VelosharingPaymentData(dictionary: dictionary["status"] as? [String: Any] ?? [:])
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "cost": cost,
            "date_from": date_from,
            "date_to": date_to,
            "velosharing": velosharing.toDictionary(),
            "payment": payment.toDictionary(),
            "status": status.toDictionary(),
        ]
    }
    
    struct VelosharingData {
        var name: String
        
        init(dictionary: [String: Any]) {
            self.name = dictionary["name"] as? String ?? ""
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "name": name
            ]
        }
        
    }
    
    struct VelosharingPaymentData {
        let name: String
        let color: String
        
        init(name: String, color: String) {
            self.name = name
            self.color = color
        }
        
        init(dictionary: [String: Any]) {
            self.name = dictionary["name"] as? String ?? ""
            self.color = dictionary["color"] as? String ?? ""
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "name": name,
                "color": color
            ]
        }
        
        var setableColor: UIColor {
            switch color {
            case "blue":
                return COLOR_APP_BLUE
            case "green":
                return COLOR_APP_GREEN
            case "red":
                return COLOR_APP_RED
            case "orange":
                return COLOR_APP_ORANGE
            case "purple":
                return COLOR_APP_PURPLE
            default:
                return COLOR_APP_RED
            }
        }
        
    }
    
}


struct VelosharingHistoryDetail {
    var id: Int
    var name: String
    var phone: String
    var email: String
    var date_from: String
    var date_to: String
    var velosharing: VelosharingData
    var store: VelosharingStoreData
    var status: VelosharingStatusData
    var payment: VelosharingPaymentData
    var penalty: VelosharingPenaltyData
    var buttons: VelosharingButtonsData
    
    // Установка значений по умолчанию
    init(id: Int = 0, name: String = "", phone: String = "", email: String = "",
         date_from: String = "", date_to: String = "",
         velosharing: VelosharingData = VelosharingData(dictionary: [:]),
         store: VelosharingStoreData = VelosharingStoreData(dictionary: [:]),
         status: VelosharingStatusData = VelosharingStatusData(dictionary: [:]),
         payment: VelosharingPaymentData = VelosharingPaymentData(dictionary: [:]),
         penalty: VelosharingPenaltyData = VelosharingPenaltyData(dictionary: [:]),
         buttons: VelosharingButtonsData = VelosharingButtonsData(dictionary: [:])) {
        self.id = id
        self.name = name
        self.phone = phone
        self.email = email
        self.date_from = date_from
        self.date_to = date_to
        self.velosharing = velosharing
        self.store = store
        self.status = status
        self.payment = payment
        self.penalty = penalty
        self.buttons = buttons
    }
    

    init(dictionary: [String: Any]) {
        self.id = dictionary["id"] as? Int ?? 0
        self.name = dictionary["name"] as? String ?? ""
        self.phone = dictionary["phone"] as? String ?? ""
        self.email = dictionary["email"] as? String ?? ""
        self.date_from = dictionary["date_from"] as? String ?? ""
        self.date_to = dictionary["date_to"] as? String ?? ""
        self.velosharing = VelosharingData(dictionary: dictionary["velosharing"] as? [String: Any] ?? [:])
        self.store = VelosharingStoreData(dictionary: dictionary["store"] as? [String: Any] ?? [:])
        self.status = VelosharingStatusData(dictionary: dictionary["status"] as? [String: Any] ?? [:])
        self.payment = VelosharingPaymentData(dictionary: dictionary["payment"] as? [String: Any] ?? [:])
        self.penalty = VelosharingPenaltyData(dictionary: dictionary["penalty"] as? [String: Any] ?? [:])
        self.buttons = VelosharingButtonsData(dictionary: dictionary["buttons"] as? [String: Any] ?? [:])
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "name": name,
            "phone": phone,
            "email": email,
            "date_from": date_from,
            "date_to": date_to,
            "velosharing": velosharing.toDictionary(),
            "store": store.toDictionary(),
            "status": status.toDictionary(),
            "payment": payment.toDictionary(),
            "penalty": penalty.toDictionary(),
            "buttons": buttons.toDictionary(),
        ]
    }
    
    struct VelosharingData {
        var id: Int
        var name: String
        var price: String
        var image: String
        
        init(dictionary: [String: Any]) {
            self.id = dictionary["id"] as? Int ?? 0
            self.name = dictionary["name"] as? String ?? ""
            self.price = dictionary["price"] as? String ?? ""
            self.image = dictionary["image"] as? String ?? ""
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "id": id,
                "name": name,
                "price": price,
                "image": image
            ]
        }
        
    }
    
    struct VelosharingStoreData {
        var name: String
        var address: String
        var lat: Double
        var lng: Double
        init(name: String, address: String, lat: Double, lng: Double) {
            self.name = name
            self.address = address
            self.lat = lat
            self.lng = lng
        }
        init(dictionary: [String: Any]) {
            self.name = dictionary["name"] as? String ?? ""
            self.address = dictionary["address"] as? String ?? ""
            self.lat = dictionary["lat"] as? Double ?? 0.0
            self.lng = dictionary["lng"] as? Double ?? 0.0
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "name": name,
                "address": address,
                "lat": lat,
                "lng": lng
            ]
        }
        
    }
    
    struct VelosharingStatusData {
        var name: String
        var desc: String
        
        init(dictionary: [String: Any]) {
            self.name = dictionary["name"] as? String ?? ""
            self.desc = dictionary["desc"] as? String ?? ""
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "name": name,
                "desc": desc
            ]
        }
        
    }
    
    struct VelosharingPaymentData {
        var price: String
        var cost: String
        var payment_url: String
        var payment_success: String
        var payment_failure: String
        var method: [PaymentMethod]
        var provider: [PaymentProvider]
        var cards: [PaymentCard]
        
        init(price: String = "", cost: String = "", payment_url: String = "", payment_success: String = "", payment_failure: String = "", method: [PaymentMethod], provider: [PaymentProvider], cards: [PaymentCard]) {
            self.price = price
            self.cost = cost
            self.payment_url = payment_url
            self.payment_success = payment_success
            self.payment_failure = payment_failure
            self.method = method
            self.provider = provider
            self.cards = cards
        }
        
        init(dictionary: [String: Any]) {
            self.price = dictionary["price"] as? String ?? ""
            self.cost = dictionary["cost"] as? String ?? ""
            self.payment_url = dictionary["payment_url"] as? String ?? ""
            self.payment_success = dictionary["payment_success"] as? String ?? ""
            self.payment_failure = dictionary["payment_failure"] as? String ?? ""
            self.method = (dictionary["method"] as? [[String: Any]] ?? []).map { PaymentMethod(dictionary: $0) }
            self.provider = (dictionary["provider"] as? [[String: Any]] ?? []).map { PaymentProvider(dictionary: $0) }
            self.cards = (dictionary["cards"] as? [[String: Any]] ?? []).map { PaymentCard(dictionary: $0) }
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "price": price,
                "cost": cost,
                "payment_url": payment_url,
                "payment_success": payment_success,
                "payment_failure": payment_failure,
                "method": method.map { $0.toDictionary() },
                "provider": provider.map { $0.toDictionary() },
                "cards": cards.map { $0.toDictionary() },
            ]
        }
        
        struct PaymentMethod {
            var id: Int
            var name: String
            var key: String
            var selected: Bool
            
            init(id: Int, name: String, key: String, selected: Bool) {
                self.id = id
                self.name = name
                self.key = key
                self.selected = selected
            }
            
            init(dictionary: [String: Any]) {
                self.id = dictionary["id"] as? Int ?? 0
                self.name = dictionary["name"] as? String ?? ""
                self.key = dictionary["key"] as? String ?? ""
                self.selected = dictionary["selected"] as? Bool ?? false
            }
            
            func toDictionary() -> [String: Any] {
                return [
                    "id": id,
                    "name": name,
                    "key": key,
                    "selected": selected
                ]
            }
            
        }
    
        struct PaymentProvider {
            var id: Int
            var name: String
            var selected: Bool
            
            init(id: Int, name: String, selected: Bool) {
                self.id = id
                self.name = name
                self.selected = selected
            }
            
            init(dictionary: [String: Any]) {
                self.id = dictionary["id"] as? Int ?? 0
                self.name = dictionary["name"] as? String ?? ""
                self.selected = dictionary["selected"] as? Bool ?? false
            }
            
            func toDictionary() -> [String: Any] {
                return [
                    "id": id,
                    "name": name,
                    "selected": selected
                ]
            }
            
        }
        
        struct PaymentCard {
            var id: Int
            var provider_id: Int
            var pan: String
            var isDefault: Bool
            var logo: String
            
            init(id: Int, provider_id: Int, pan: String, isDefault: Bool, logo: String) {
                self.id = id
                self.provider_id = provider_id
                self.pan = pan
                self.isDefault = isDefault
                self.logo = logo
            }
            
            init(dictionary: [String: Any]) {
                self.id = dictionary["id"] as? Int ?? 0
                self.provider_id = dictionary["provider_id"] as? Int ?? 0
                self.pan = dictionary["pan"] as? String ?? ""
                self.isDefault = dictionary["default"] as? Bool ?? false
                self.logo = dictionary["logo"] as? String ?? ""
            }
            
            func toDictionary() -> [String: Any] {
                return [
                    "id": id,
                    "provider_id": provider_id,
                    "pan": pan,
                    "default": isDefault,
                    "logo": logo
                ]
            }
            
        }
    }
    
    struct VelosharingPenaltyData {
        var price: String
        var desc: String
        
        init(dictionary: [String: Any]) {
            self.price = dictionary["price"] as? String ?? ""
            self.desc = dictionary["desc"] as? String ?? ""
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "price": price,
                "desc": desc
            ]
        }
        
    }
    
    struct VelosharingButtonsData {
        var can_cancel: Bool
        var can_renewal: Bool
        var can_renew: Bool {
            return can_renewal
        }
        var can_penalty: Bool
        var can_penalty_label: String
        var can_take: Bool
        var can_return: Bool
        var can_warehouse: Bool
        var can_refresh: Bool
        var can_pay: Bool
        
        init(dictionary: [String: Any]) {
            self.can_cancel = dictionary["can_cancel"] as? Bool ?? false
            self.can_renewal = dictionary["can_renewal"] as? Bool ?? (dictionary["can_renew"] as? Bool ?? false)
            self.can_penalty = dictionary["can_penalty"] as? Bool ?? false
            self.can_penalty_label = dictionary["can_penalty_label"] as? String ?? ""
            self.can_take = dictionary["can_take"] as? Bool ?? false
            self.can_return = dictionary["can_return"] as? Bool ?? false
            self.can_warehouse = dictionary["can_warehouse"] as? Bool ?? false
            self.can_refresh = dictionary["can_refresh"] as? Bool ?? false
            self.can_pay = dictionary["can_pay"] as? Bool ?? false
        }
        
        func toDictionary() -> [String: Any] {
            return [
                "can_cancel": can_cancel,
                "can_renewal": can_renewal,
                "can_renew": can_renewal,
                "can_penalty": can_penalty,
                "can_penalty_label": can_penalty_label,
                "can_take": can_take,
                "can_return": can_return,
                "can_warehouse": can_warehouse,
                "can_refresh": can_refresh,
                "can_pay": can_pay
            ]
        }
    }
}
