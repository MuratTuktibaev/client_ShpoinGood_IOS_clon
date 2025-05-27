//
//  RealtySalesListResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct RealtySalesListResponse: Codable {
    let status: String
    let data: [RealtySalesListItem]
    let server: RealtyServerStatus
    let request: [String]
}

struct RealtySalesListItem: Codable {
    // Define the properties for the RealtySalesListItem as needed
}

//{{base_url}}/realty/my post
extension RealtySalesListResponse {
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
