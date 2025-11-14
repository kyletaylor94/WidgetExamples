//
//  Extensions.swift
//  WidgetExamples
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import Foundation
import SwiftUI
import UIKit

class SharedImageManager {
    static let appGroupId = "group.com.csabaturdesan.TimerApp"

    static func saveImage(_ data: Data, fileName: String) -> String? {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId) else {
            print("❌ Cannot access App Group container")
            return nil
        }
        
        let fileURL = containerURL.appendingPathComponent(fileName)
        print("📁 Saving image to: \(fileURL.path)")
        
        do {
            try data.write(to: fileURL, options: .atomic)
            print("✅ Image saved successfully: \(fileName)")
            
            if FileManager.default.fileExists(atPath: fileURL.path) {
                print("✅ File exists after saving")
                let fileSize = try? FileManager.default.attributesOfItem(atPath: fileURL.path)[.size] as? Int
                print("📏 File size: \(fileSize ?? 0) bytes")
            } else {
                print("❌ File doesn't exist after saving")
            }
            
            return fileName
        } catch {
            print("❌ Failed to save image: \(error)")
            return nil
        }
    }
    
    static func loadImage(fileName: String) -> UIImage? {
      
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId) else {
            print("❌ Cannot access App Group container for loading")
            return nil
        }
        
        let fileURL = containerURL.appendingPathComponent(fileName)
        print("📂 Loading image from: \(fileURL.path)")
        
        
        let fileExists = FileManager.default.fileExists(atPath: fileURL.path)
        print("📋 File exists: \(fileExists)")
        
        if fileExists {
            let fileSize = try? FileManager.default.attributesOfItem(atPath: fileURL.path)[.size] as? Int
            print("📏 File size: \(fileSize ?? 0) bytes")
        }
        
        if let image = UIImage(contentsOfFile: fileURL.path) {
            print("✅ Image loaded successfully: \(fileName)")
            return image
        } else {
            print("❌ Failed to load image: \(fileName)")
            return nil
        }
    }
}
