//
//  ShareBottun.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 02.10.2025.
//

import UIKit
import UniformTypeIdentifiers

final class ImageShareItemSource: NSObject, UIActivityItemSource {
    private let imagerURL: URL
    private weak var imageView: UIImageView?
    private let subject: String
    
    init(imagerURL: URL, imageView: UIImageView? = nil, subject: String) {
        self.imagerURL = imagerURL
        self.imageView = imageView
        self.subject = subject
    }
    
    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        return UIImage()
    }
    
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        let provider = NSItemProvider()
        let typeID = UTType.jpeg.identifier
        
        provider.registerDataRepresentation(forTypeIdentifier: typeID,
                                            visibility: .all) { [imageView, imagerURL] completion in
            if let img = imageView?.image, let data = img.jpegData(compressionQuality: 0.9) {
                completion(data, nil)
                return nil
            }
            
            URLSession.shared.dataTask(with: imagerURL) { data, _, err in
                completion(data, err)
            }.resume()
            return nil
        }
        return provider
    }
    
    func activityViewController(_ activityViewController: UIActivityViewController, subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        "Rick & Morty - \(self.subject)"
    }
    
}


