//
//  LoadPhotoRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct LoadPhotoRealtySalesResponse: Codable {
    let status: String
    let data: [LoadPhotoRealtySalesItem]
    let server: RealtyServerStatus
    let request: [String]
}

struct LoadPhotoRealtySalesItem: Codable {
    // Define the properties for the LoadPhotoRealtySalesItem as needed
}

//{{base_url}}/realty/my/image-upload post
extension LoadPhotoRealtySalesResponse {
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
