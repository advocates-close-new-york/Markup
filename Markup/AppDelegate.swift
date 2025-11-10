//
//  AppDelegate.swift
//  Redliner
//
//  Created by Javaad Ali on 12/15/25.
//

import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    
    // 1. Register the service
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
    }
    
    // 2. The Service Entry Point
    @objc func openInRedlinerService(_ pboard: NSPasteboard, userData: String, error: AutoreleasingUnsafeMutablePointer<NSString>) {
        
        guard let items = pboard.pasteboardItems,
              let item = items.first,
              let string = item.string(forType: .string) else {
            return
        }
        
        // 3. Handle the logic immediately (no need to talk to SwiftUI View)
        openNewDocument(with: string)
    }
    
    private func openNewDocument(with text: String) {
        // A. Create a temporary file URL
        let tempDir = FileManager.default.temporaryDirectory
        // Use a unique name so multiple service calls don't overwrite each other
        let uniqueName = "Untitled \(Int(Date().timeIntervalSince1970)).atlas"
        let tempURL = tempDir.appendingPathComponent(uniqueName)
        
        // B. Write the content to the file
        // Note: Ensure your Document struct can read the format you write here (e.g. Plain Text or JSON)
        do {
            try text.write(to: tempURL, atomically: true, encoding: .utf8)
            
            // C. Tell the System (and thus your DocumentGroup) to open this file
            NSWorkspace.shared.open(tempURL)
        } catch {
            print("Error creating temp file from service: \(error)")
        }
    }
}
