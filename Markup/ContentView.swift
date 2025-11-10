//
//  ContentView.swift
//  AtlasJavaadica_Documents
//
//  Created by Javaad Ali on 10/8/25.
//

import SwiftUI
import AtlasDocumentKit
import AtlasDocumentView
import UniformTypeIdentifiers

struct ContentView: View {
    
    #if os(macOS)
    @Environment(\.newDocument) var newDocument
    @Environment(\.openDocument) var openDocument
    #endif
    
    @Bindable var document: AtlasDocument
    
    // Editing action signal
    @State private var editorAction: EditorAction? = nil
    
    // MARK: - State
    @State private var selectedRange: NSRange?
    @State private var showFileImporter: Bool = false // Controls the file picker
    @State private var searchText: String = ""
    
    var body: some View {
        VStack {
            // My editor
            AtlasDocumentViewControllerRepresentable(
                // Takes a binding to a document
                text: $document.atlas.content,
                // As well as a binding to a selected range
                selection: $selectedRange,
                // and actions to perform on that range
                action: $editorAction
            ) { original, modified in
                // This callback is for the "Cmd+Shift+R" inside the editor (AppKit path)
                launchRedline(original: original, modified: modified)
            }
        }
        .toolbar {
            #if os(macOS)
            
            // 1. EXTRACT BUTTON
            Button("Extract") {
                if let range = selectedRange {
                    let text = document.atlas.content.attributedSubstring(from: range)
                    newDocument { AtlasDocument(content: text) }
                }
            }
            .keyboardShortcut("k", modifiers: [.command, .option, .control])
            
            // 2. COMPARE BUTTON (The Fix)
            Button("Compare") {
                // Just flip the switch. The .fileImporter modifier does the rest.
                showFileImporter = true
            }
            .keyboardShortcut("m", modifiers: [.command, .shift])
            
            // 3. The Button
            Button(action: {
                // Fire the signal!
                editorAction = .alignCenter
            }) {
                Label("Format Body", systemImage: "paragraphsign")
            }
            .keyboardShortcut("b", modifiers: [.command, .shift]) // Cmd+Shift+B
            #endif
        }
        // MARK: - The File Picker Logic
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.rtf, .atlas], // We accept both
            allowsMultipleSelection: false
        ) { result in
            // This is the "Completion Handler" where the file is actually chosen
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                
                // A. Read the "Original" file from disk
                do {
                    let originalContent = try loadOriginal(from: url)
                    
                    // B. Get "Modified" (Current) from memory
                    let modifiedContent = document.atlas.content
                    
                    // C. Run the diff
                    launchRedline(original: originalContent, modified: modifiedContent)
                    
                } catch {
                    print("Error reading file: \(error.localizedDescription)")
                    // Optional: Add an Alert here for user feedback
                }
                
            case .failure(let error):
                print("File selection failed: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Helper Functions
    
    // The "Action" that actually opens the new window
    func launchRedline(original: NSAttributedString, modified: NSAttributedString) {
        // Run your diff logic (String-based for now, or attributed if your diff engine supports it)
        let redlineString = createRedline(original: original, modified: modified)
        
        print("Diff calculated. Opening new document...")
        
        newDocument {
            AtlasDocument(content: redlineString)
        }
    }

    // The "Reader" that handles the .atlas package complexity
    func loadOriginal(from url: URL) throws -> NSAttributedString {
        
        // 1. Security Scope (Required for Sandbox)
        guard url.startAccessingSecurityScopedResource() else {
            throw NSError(domain: "AtlasError", code: 403, userInfo: [NSLocalizedDescriptionKey: "Permission denied"])
        }
        defer { url.stopAccessingSecurityScopedResource() }
        
        // 2. Check File Type
        if url.pathExtension.lowercased() == "atlas" {
            // It's our Package: Dig inside for 'Current.archive'
            // We use NSFileCoordinator to ensure we don't crash if the file is busy
            var result: NSAttributedString?
            var coordError: NSError?
            
            NSFileCoordinator().coordinate(readingItemAt: url, error: &coordError) { readURL in
                let internalURL = readURL.appendingPathComponent("Current.archive")
                if let data = try? Data(contentsOf: internalURL),
                   let unarchived = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data) {
                    result = unarchived
                }
            }
            
            if let result = result { return result }
            throw CocoaError(.fileReadCorruptFile)
            
        } else {
            // It's a standard RTF: Just load it
            return try NSAttributedString(
                url: url,
                options: [.documentType: NSAttributedString.DocumentType.rtf],
                documentAttributes: nil
            )
        }
    }
}
extension ContentView: AtlasJavaadica {}
