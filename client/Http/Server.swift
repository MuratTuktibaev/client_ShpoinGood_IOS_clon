//
//  Server.swift
//  agrogold
//
//  Created by Nurlan Baimbetov on 11/11/20.
//  Copyright © 2020 Nurlan Baimbetov. All rights reserved.
//

import UIKit
import Foundation
import AVFoundation
import SwiftKeychainWrapper

public class Server {
    public func createDefaultHeaders() -> Array<[String: Any]> {
        var headers = Array<[String: Any]>()
        
        var app_plat = [String: Any]()
        app_plat["key"] = "App-Platform"
        app_plat["value"] = PLATFORM
        headers.append(app_plat)
        
        var app_ver = [String: Any]()
        app_ver["key"] = "App-Version"
        app_ver["value"] = FULL_APP_VERSION
        headers.append(app_ver)
        
        var app_lang = [String: Any]()
        app_lang["key"] = "App-Language"
        app_lang["value"] = GloVar.shared.getPref(key: PREF_LOCALE, def: DEFAULT_LOCALE)
        headers.append(app_lang)

        return headers
    }
    public func createDefaultHeaders(bearer: Bool) -> Array<[String: Any]> {
        var headers = Array<[String: Any]>()
        
        var app_plat = [String: Any]()
        app_plat["key"] = "App-Platform"
        app_plat["value"] = PLATFORM
        headers.append(app_plat)
        
        var app_ver = [String: Any]()
        app_ver["key"] = "App-Version"
        app_ver["value"] = FULL_APP_VERSION
        headers.append(app_ver)
        
        var app_lang = [String: Any]()
        app_lang["key"] = "App-Language"
        app_lang["value"] = GloVar.shared.getPref(key: PREF_LOCALE, def: DEFAULT_LOCALE)
        headers.append(app_lang)
        
        var app_bearer = [String: Any]()
        app_bearer["key"] = "Authorization"
        app_bearer["value"] = "Bearer " + GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: "")
        headers.append(app_bearer)

        return headers
    }
    // Недвижимость (начало)
    public func createDefaultHeaders(estate: Bool) -> Array<[String: Any]> {
        var headers = Array<[String: Any]>()
        
        var app_plat = [String: Any]()
        app_plat["key"] = "App-Platform"
        app_plat["value"] = PLATFORM
        headers.append(app_plat)
        
        var app_ver = [String: Any]()
        app_ver["key"] = "App-Version"
        app_ver["value"] = FULL_APP_VERSION
        headers.append(app_ver)
        
        var app_lang = [String: Any]()
        app_lang["key"] = "App-Language"
        app_lang["value"] = GloVar.shared.getPref(key: PREF_ESTATE_LOCALE, def: DEFAULT_LOCALE)
        headers.append(app_lang)

        return headers
    }
    public func createDefaultHeaders(bearer: Bool, estate: Bool) -> Array<[String: Any]> {
        var headers = Array<[String: Any]>()
        
        var app_plat = [String: Any]()
        app_plat["key"] = "App-Platform"
        app_plat["value"] = PLATFORM
        headers.append(app_plat)
        
        var app_ver = [String: Any]()
        app_ver["key"] = "App-Version"
        app_ver["value"] = FULL_APP_VERSION
        headers.append(app_ver)
        
        var app_lang = [String: Any]()
        app_lang["key"] = "App-Language"
        app_lang["value"] = GloVar.shared.getPref(key: PREF_ESTATE_LOCALE, def: DEFAULT_LOCALE)
        headers.append(app_lang)
        
        var app_bearer = [String: Any]()
        app_bearer["key"] = "Authorization"
        app_bearer["value"] = "Bearer " + GloVar.shared.getPref(key: PREF_ESTATE_CABINET_TOKEN, def: "")
        headers.append(app_bearer)

        return headers
    }
    // Недвижимость (конец)

    // Отправка запроса на сервер без картинок
    public func sendRequestToServer(
        url_string: String,
        req_type: String,
        req: Any,
        headers: Array<Any>,
        withQuery: Bool? = false,
        result: @escaping ([String: Any]?) -> Void
    ) {
        var url = URL(string: url_string)
        if (withQuery ?? false), let reqD = req as? [String: Any] {
            var components = URLComponents(string: url_string)
            components?.queryItems = reqD.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
            url = components?.url ?? URL(string: url_string)
        }
        
        var request = URLRequest(url: url!)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = req_type
        if (req is String) {
            
        } else {
            if !(withQuery ?? false) {
                let json_req = try! JSONSerialization.data(withJSONObject: req)
                let json_str = String(data: json_req, encoding: .utf8)!
                request.httpBody = json_str.data(using: .utf8)
                if GloVar.shared.IS_DEBUG {
                    print(String(data: json_req, encoding: .utf8)!)
                }
            }
            
        }
        request.timeoutInterval = TimeInterval(TIMEOUT)
        
        for i in 0...headers.count - 1 {
            let header = headers[i] as! [String: String]
            request.addValue(header["value"]!, forHTTPHeaderField: header["key"]!)
        }
        
        URLSession.shared.dataTask(with: request) { (data, response, error) in
            
            if data == nil {
                // Отправляем ответ
                let dataToSend = [
                    "answer": "error",
                    "result": [String: Any](),
                    "error": String(describing: error)
                ] as [String : Any]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
                return
            }
            
            let body: String = String(data: data!, encoding: .utf8) ?? ""
            if (GloVar.shared.IS_DEBUG) {
                print(body)
            }
            
            
            do {
                let res = try json_str_to_object(string: body)
                
                if res.keys.contains("server") {
                    // Отправляем ответ
                    let dataToSend = [
                        "answer": "ok",
                        "result": res,
                        "error": ""
                    ] as [String : Any]
                    DispatchQueue.main.async {
                        result(dataToSend)
                    }
                } else {
                    // Отправляем ошибку
                    let dataToSend = [
                        "answer": "error",
                        "result": [String: Any](),
                        "error": String(describing: response)
                    ] as [String : Any]
                    DispatchQueue.main.async {
                        result(dataToSend)
                    }
                }

            } catch {
                
                // Отправляем ошибку
                let dataToSend = [
                    "answer": "error",
                    "result": [String: Any](),
                    "error": String(describing: response)
                ] as [String : Any]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
            }
        }.resume()
    }

    // Отправка запроса на сервер с картинками
    public func sendRequestToServer(
        url_string: String,
        req_type: String,
        req: Any,
        headers: Array<Any>,
        images: Array<[String: Any]>,
        result: @escaping ([String: Any]?) -> Void
    ) {

        let url = URL(string: url_string)
        var request = URLRequest(url: url!)
        
        let boundary = generateBoundary()
        
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        let json_req = try! JSONSerialization.data(withJSONObject: req)
        
        var media_arr = [Media]()
        if images.count > 0 {
            for index in 0...images.count - 1 {
                guard let mediaImage = Media(
                    withImage: images[index]["image"] as! UIImage,
                    forKey: images[index]["key"] as! String,
                    fileName: images[index]["file"] as! String
                ) else {
                    return
                }
                media_arr.append(mediaImage)
            }
        }
        
        let dataBody = createDataBody(
            withParameters: String(data: json_req, encoding: .utf8)!,
            media: media_arr,
            boundary: boundary
        )
        
        //let str = String.init(data: dataBody, encoding: .utf8)

        
        if GloVar.shared.IS_DEBUG {
            print(String(data: json_req, encoding: .utf8)!)
            //print(str!)
        }
        
        request.httpBody = dataBody
        
        request.httpMethod = req_type
        
        request.timeoutInterval = TimeInterval(TIMEOUT)
        
        for i in 0...headers.count - 1 {
            let header = headers[i] as! [String: String]
            request.addValue(header["value"]!, forHTTPHeaderField: header["key"]!)
        }

        URLSession.shared.dataTask(with: request) { (data, response, error) in
            if data == nil {
                // Отправляем ответ
                let dataToSend = [
                    "answer": "error",
                    "result": [String: Any](),
                    "error": String(describing: error)
                ]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
                return
            }
            
            let body: String = String(data: data!, encoding: .utf8) ?? ""
            if (GloVar.shared.IS_DEBUG) {
                print(body)
            }

            do {
                let res = try json_str_to_object(string: body)
                
                if res.keys.contains("server") {
                    // Отправляем ответ
                    let dataToSend = [
                        "answer": "ok",
                        "result": res,
                        "error": ""
                    ] as [String : Any]
                    DispatchQueue.main.async {
                        result(dataToSend)
                    }
                } else {
                    // Отправляем ошибку
                    let dataToSend = [
                        "answer": "error",
                        "result": [String: Any](),
                        "error": String(describing: response)
                    ] as [String : Any]
                    DispatchQueue.main.async {
                        result(dataToSend)
                    }
                }

            } catch {
                
                // Отправляем ошибку
                let dataToSend = [
                    "answer": "error",
                    "result": [String: Any](),
                    "error": String(describing: response)
                ] as [String : Any]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
            }
        }.resume()
    }

    func generateBoundary() -> String {
        return "Boundary-\(NSUUID().uuidString)"
    }

    typealias Parameters = [String: String]
    func createDataBody(withParameters params: Parameters?, media: [Media]?, boundary: String) -> Data {
        
        let linereak = "\r\n"
        var body = Data()
        
        if let parameters = params {
            for (key, value) in parameters {
                body.append("--\(boundary + linereak)")
                body.append("Content-Disposition: form-data; name=\"\(key)\"\(linereak + linereak)")
                body.append("\(value + linereak)")
            }
        }
        
        if let media = media {
            for photo in media {
                body.append("--\(boundary + linereak)")
                body.append("Content-Disposition: form-data; name=\"\(photo.key)\"; filename=\"\(photo.filename)\"\(linereak)")
                body.append("Content-Type: \(photo.mimeType + linereak + linereak)")
                body.append(photo.data)
                body.append(linereak)
            }
        }
        
        body.append("--\(boundary)--\(linereak)")
        
        return body
    }

    func createDataBody(withParameters params: String!, media: [Media]?, boundary: String) -> Data {
        
        let linereak = "\r\n"
        var body = Data()
        
        body.append("--\(boundary + linereak)")
        body.append("Content-Disposition: form-data;")
        body.append("\(params + linereak)")
        
        if let media = media {
            for photo in media {
                body.append("--\(boundary + linereak)")
                body.append("Content-Disposition: form-data; name=\"\(photo.key)\"; filename=\"\(photo.filename)\"\(linereak)")
                body.append("Content-Type: \(photo.mimeType + linereak + linereak)")
                body.append(photo.data)
                body.append(linereak)
            }
        }
        
        body.append("--\(boundary)--\(linereak)")
        
        return body
    }

    struct Media {
        let key: String
        let filename: String
        let data: Data
        let mimeType: String
        
        init? (withImage image: UIImage, forKey key: String, fileName fn: String) {
            self.key = key
            self.mimeType = "image/jpeg"
            self.filename = "\(fn)"
            
            guard let data = image.jpegData(compressionQuality: 0.75) else {
                return nil
            }
            self.data = data
        }
    }

    // Отправка запроса на скачивание файла
    public func getFileFromServer(
        url_string: String,
        req_type: String,
        req: Any,
        file_name: String,
        file_directory: String,
        result: @escaping ([String: Any]?) -> Void
    ) {

        let url = URL(string: url_string)
        var request = URLRequest(url: url!)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = req_type
        if (req is String) {
            
        } else {
            let json_req = try! JSONSerialization.data(withJSONObject: req)
            let json_str = String(data: json_req, encoding: .utf8)!
            request.httpBody = json_str.data(using: .utf8)
            
            if GloVar.shared.IS_DEBUG {
                print(String(data: json_req, encoding: .utf8)!)
            }
        }
        request.timeoutInterval = TimeInterval(TIMEOUT)
        
        let headers = self.createDefaultHeaders(bearer: true)
        for i in 0...headers.count - 1 {
            let header = headers[i] as! [String: String]
            request.addValue(header["value"]!, forHTTPHeaderField: header["key"]!)
        }

        URLSession.shared.downloadTask(with: request) { (tempURL, response, error) in
            
            guard let tempURL = tempURL else {
                // Формируем ответ об ошибке
                if (GloVar.shared.IS_DEBUG) {
                    print("================================")
                    print("error = \(String(describing: error))")
                }
                
                // Отправляем ответ
                let dataToSend = [
                    "answer": "error",
                    "folder": file_directory,
                    "file": file_name,
                    "error": String(describing: error)
                ]
                DispatchQueue.main.async {
                    result(dataToSend)
                }

                return
            }
            
            //
            let file_str = file_directory + "/" + file_name
            let file: URL = URL(fileURLWithPath: file_str)
            do {
                if FileManager.default.fileExists(atPath: file.path) {
                    try FileManager.default.removeItem(at: file)
                }
                
                try FileManager.default.copyItem(at: tempURL, to: file)
                
                // Формируем ответ с готовым файлом
                let dataToSend = [
                    "answer": "ok",
                    "folder": file_directory,
                    "file": file_name,
                    "error": ""
                ]
                DispatchQueue.main.async {
                    result(dataToSend)
                }

            } catch let fileError {
                // Формируем ответ об ошибке файла
                let dataToSend = [
                    "answer": "file_error",
                    "folder": file_directory,
                    "file": file_name,
                    "error": String(describing: fileError)
                ]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
            }

        }.resume()
    }
    
    // Отправка запроса на сервер с одной картинкой
    public func sendRequestToServer(
        url_string: String,
        req_type: String,
        headers: Array<Any>,
        image: [String: Any],
        result: @escaping ([String: Any]?) -> Void
    ) {
        let url = URL(string: url_string)

        // generate boundary string using a unique per-app string
        let boundary = UUID().uuidString

        let session = URLSession.shared

        // Set the URLRequest to POST and to the specified URL
        var urlRequest = URLRequest(url: url!)
        urlRequest.httpMethod = req_type

        for i in 0...headers.count - 1 {
            let header = headers[i] as! [String: String]
            urlRequest.addValue(header["value"]!, forHTTPHeaderField: header["key"]!)
        }

        // Set Content-Type Header to multipart/form-data, this is equivalent to submitting form data with file upload in a web browser
        // And the boundary is also set here
        urlRequest.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var data = Data()
    
        let keyName = image["key"] as! String
        let fileName = image["name"] as! String
        let photo = image["image"] as! UIImage

        // Add the image data to the raw http request data
        data.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"\(keyName)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        data.append("Content-Type: image/png\r\n\r\n".data(using: .utf8)!)
        data.append(photo.jpegData(compressionQuality: 0.7)!)

        data.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        // Send a POST request to the URL, with the data we created earlier
        session.uploadTask(with: urlRequest, from: data, completionHandler: { responseData, response, error in
            
            if responseData == nil {
                // Отправляем ответ
                let dataToSend = [
                    "answer": "error",
                    "result": [String: Any](),
                    "error": String(describing: error)
                ]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
                return
            }
            
            let body: String = String(data: responseData!, encoding: .utf8) ?? ""
            if (GloVar.shared.IS_DEBUG) {
                print(body)
            }

            do {
                let res = try json_str_to_object(string: body)
                
                if res.keys.contains("server") {
                    // Отправляем ответ
                    let dataToSend = [
                        "answer": "ok",
                        "result": res,
                        "error": ""
                    ] as [String : Any]
                    DispatchQueue.main.async {
                        result(dataToSend)
                    }
                } else {
                    // Отправляем ошибку
                    let dataToSend = [
                        "answer": "error",
                        "result": [String: Any](),
                        "error": String(describing: response)
                    ] as [String : Any]
                    DispatchQueue.main.async {
                        result(dataToSend)
                    }
                }

            } catch {
                
                // Отправляем ошибку
                let dataToSend = [
                    "answer": "error",
                    "result": [String: Any](),
                    "error": String(describing: response)
                ] as [String : Any]
                DispatchQueue.main.async {
                    result(dataToSend)
                }
            }
        }).resume()
    }
}
