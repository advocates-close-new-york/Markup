//
//  AtlasJavaadica_DocumentsApp.swift
//  AtlasJavaadica_Documents
//
//  Created by Javaad Ali on 10/8/25.
//

import SwiftUI
import AtlasDocumentKit
import AtlasDocumentView

@main
struct AtlasDocApp: App {
    
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        DocumentGroup(newDocument: { AtlasDocument() }) { file in
            ContentView(document: file.document)
        }
        .defaultSize(width: 800, height: 1100)
    }
}

