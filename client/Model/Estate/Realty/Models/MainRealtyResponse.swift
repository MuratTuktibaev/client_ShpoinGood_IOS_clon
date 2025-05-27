//
//  MainRealtyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

public struct MainRealtyResponse: Codable {
    let status: String?
    let data: MainRealtyData?
    let server: RealtyServerStatus?
}

public struct MainRealty2Response: Codable {
    let status: String?
    let data: MainRealty2Data
    let server: RealtyServerStatus?
}

public struct MainRealty2Data: Codable {
    let items: [MainRealtyItem]
}

public struct MainRealtyData: Codable {
    let day: [MainRealtyItem]
    let month: [MainRealtyItem]
    let sales: [MainRealtyItem]
}

public struct MainRealtyItem: Codable {
    let id: Int
    let countryId: Int
    let price: Int
    let priceLabel: String
    let verified: Bool
    let premium: Bool
    let images: [String?]
    let address: String
    let properties: [String?]
    let lat: String
    let lng: String
    

    var cell: String? = "item_cell"
    var favorite: Bool? = false
    
    private enum CodingKeys: String, CodingKey {
        case priceLabel = "price_label"
        case countryId = "country_id"
        case id, price, images, address, properties, verified, premium, cell, favorite, lng, lat
    }
}

extension MainRealtyItem {
    func toDictionary() -> [String: Any]? {
        let encoder = JSONEncoder()
        // Для удобства чтения JSON используйте .prettyPrinted
        // Это не обязательно, если вам не нужен читабельный JSON
        encoder.outputFormatting = .prettyPrinted

        do {
            let data = try encoder.encode(self)
            let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
            return jsonObject as? [String: Any]
        } catch {
            print("Error converting MainRealtyItem to dictionary: \(error)")
            return nil
        }
    }
}

public struct RealtyServerStatus: Codable {
    let active: Bool
}
//{{base_url}}/realty/main get
extension MainRealtyResponse {
    static func jsonExample() -> String {
            """
             {
                 "status": "ok",
                 "data": {
                     "day": [
                         {
                             "id": 11,
                             "price": 15000,
                             "price_label": "15 000 ₽/сут.",
                             "images": [
                                 "https://demo-cdn.yaberry.shop/estate/images/11/500x250_648309b4bb6f1.png",
                                 "https://demo-cdn.yaberry.shop/estate/images/11/500x250_648309c52b53d.png"
                             ],
                             "address": "Москва, Набережная улица, 1",
                             "properties": [
                                 "Дом, дача",
                                 "3 комн.",
                                 " м²",
                                 "Этажей "
                             ]
                         }
                     ],
                     "month": [
                         {
                             "id": 6,
                             "price": 6500,
                             "price_label": "6 500 ₽/мес.",
                             "images": [],
                             "address": "Истра, Московская область Шоссейная улица, 3",
                             "properties": [
                                 "Вилла",
                                 "80 м²",
                                 "Этажей 1"
                             ]
                         }
                     ],
                     "sales": [
                         {
                             "id": 1,
                             "price": 73000000,
                             "price_label": "73 000 000 ₽",
                             "images": [],
                             "address": "Московская область улица Кирова, 32",
                             "properties": [
                                 "Квартира",
                                 "1 room",
                                 "50 м²",
                                 "1 from 6 floor"
                             ]
                         },
                         {
                             "id": 2,
                             "price": 25600000,
                             "price_label": "25 600 000 ₽",
                             "images": [],
                             "address": "Московская область Кирова, 20",
                             "properties": [
                                 "Дом, дача",
                                 "4 room",
                                 "90 м²",
                                 "Floors 1"
                             ]
                         }
                     ]
                 },
                 "server": {
                     "active": true
                 },
                 "request": []
             }

            """
    }
}
