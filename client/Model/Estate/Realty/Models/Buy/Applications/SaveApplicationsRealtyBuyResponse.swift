//
//  SaveApplicationsRealtyBuyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct SaveApplicationsRealtyBuyResponse: Codable {
    let status: String
    let data: [SaveApplicationsRealtyBuyItem]
    let server: RealtyServerStatus
    let request: [String]
}

struct SaveApplicationsRealtyBuyItem: Codable {
    // Define the properties for the SaveApplicationsRealtyItem as needed
}

//{{base_url}}/realty/orders/create post
extension SaveApplicationsRealtyBuyResponse {
    static func jsonExample() -> String {
            """
            {
                "status": "ok",
                "data": [],
                "server": {
                    "active": true
                },
                "request": []
            }
            """
    }
}
