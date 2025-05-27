//
//  CreateApplicationRealtyBuyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct CreateApplicationRealtyBuyResponse: Codable {
    let status: String
    let data: [CreateApplicationRealtyBuyItem]
    let server: RealtyServerStatus
    let request: [String]
}

struct CreateApplicationRealtyBuyItem: Codable {
    // Define the properties for the CreateApplicationRealtyItem as needed
}

//{{base_url}}/realty/orders/prepare post
extension CreateApplicationRealtyBuyResponse {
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
