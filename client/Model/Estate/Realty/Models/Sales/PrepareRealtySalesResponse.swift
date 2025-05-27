//
//  PrepareRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct PrepareRealtySalesResponse: Codable {
    let status: String
    let data: [PrepareRealtySalesItem]
    let server: RealtyServerStatus
    let request: [String]
}

struct PrepareRealtySalesItem: Codable {
    // Define the properties for the PrepareRealtySalesItem as needed
}

//{{base_url}}/realty/my/create-prepare post
extension PrepareRealtySalesResponse {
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
