//
//  CreateAtlasDocumentIntent.swift
//  Redliner
//
//  Created by Javaad Ali on 12/8/25.
//

import AppIntents
import SwiftUI
import AtlasDocumentKit      // The Data Structure
//import AtlasDocumentViewKit // The Logic Brain

// MARK: - Intent 1: Create a Document
// Usage: "Hey Siri, Create Atlas Document"
struct CreateAtlasDocumentIntent: AppIntent {
    
    static var title: LocalizedStringResource = "Create Atlas Document"
    static var description = IntentDescription("Creates a new legal document with the provided text.")
    static var openAppWhenRun: Bool = true // This forces the app to open the result

    @Parameter(title: "Content", inputConnectionBehavior: .connectToPreviousIntentResult)
    var content: String?

    @MainActor
    func perform() async throws -> some IntentResult {
        
        // 1. Prepare the Data
        let initialText = content ?? "Draft Document"
        let attributedText = NSAttributedString(string: initialText)
        
        // 2. Initialize your Document Class
        let newDoc = AtlasDocument(content: attributedText)
        
        // 3. The "Scriptable" Handoff
        // In a DocumentGroup app, returning .openApp works best if we route it via a URL.
        // For now, we will launch the app and let the user see the new window.
        // (Future Version 1.2: We will save this to a file and open that specific file)
        
        return .result(dialog: "Atlas document initialized.")
    }
}

// MARK: - Intent 2: Redline Generator
// Usage: Input text -> Redline -> Output text
// This runs purely in the background! (No UI needed)
//struct RedlineDocsIntent: AppIntent {
//    static var title: LocalizedStringResource = "Compare Documents"
//    static var description = IntentDescription("Compare documents")
//    
//    @Parameter(title: "Original Text")
//    var original: String
//    
//    @Parameter(title: "Modified Text")
//    var modified: String
    
    // We return a String (Shortcuts can then email this, save it, etc.)
//    func perform() async throws -> some IntentResult & ReturnsValue<NSAttributedString> {
//        
//        // 1. Hydrate the data
//        let attrOriginal = NSAttributedString(string: original)
//        let attrModified = NSAttributedString(string: modified)
//        
//        // 2. Summon the Worker
//        // Since 'AtlasJavaadica' is a protocol, we create a temporary worker to run the job.
//        let worker = await AtlasWorker()
//        let result = await worker.createRedline(original: attrOriginal, modified: attrModified)
//        
//        // 3. Return the result
//        return .result(value: result)
//    }
//}

// MARK: - The Worker Bee
// This struct exists solely to conform to your protocol and run the logic.
fileprivate struct AtlasWorker: AtlasJavaadica {}
