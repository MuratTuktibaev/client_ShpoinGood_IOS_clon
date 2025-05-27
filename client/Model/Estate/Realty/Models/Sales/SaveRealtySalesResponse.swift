//
//  SaveRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct SaveRealtySalesResponse: Codable {
    let status: String
    let data: [SaveRealtySalesItem]
    let server: RealtyServerStatus
    let request: [String]
}

struct SaveRealtySalesItem: Codable {
    // Define the properties for the SaveRealtySalesItem as needed
}

//{{base_url}}/realty/my/create post
extension SaveRealtySalesResponse {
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
