//
//
//  AtlasDocumentTextView.swift
//  AtlasJavaadica_Documents
//
//  Created by Javaad Ali on 11/30/25.
//

import SwiftUI
import diff_match_patch

#if canImport(AppKit)
import AppKit
typealias PlatformColor = NSColor
typealias PlatformFont = NSFont
#elseif canImport(UIKit)
import UIKit
typealias PlatformColor = UIColor
typealias PlatformFont = UIFont
#endif

protocol AtlasJavaadica {}
extension AtlasJavaadica {
    var nsDeletionAttributes: [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .justified
        let attributes: [NSAttributedString.Key: Any] = [
            .strokeWidth: -3.0,
            .foregroundColor: PlatformColor.red,
            .strikethroughStyle: NSUnderlineStyle.single.rawValue,
            .paragraphStyle: paragraphStyle
        ]
        return attributes
    }
    
    var nsInsertionAttributes: [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .justified
        let attributes: [NSAttributedString.Key: Any] = [
            .strokeWidth: -3.0,
            .foregroundColor: PlatformColor.blue,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
            .paragraphStyle: paragraphStyle
        ]
        return attributes
    }
    // 2. Run the diff!
    func runDiff(base baseText: String, modified modifiedText: String) -> [Diff] {
        let dmp = DiffMatchPatch()
        // Run the diff
        let diffs = dmp.diff_main(ofOldString: baseText, andNewString: modifiedText)
        // Word boundaries
        dmp.diff_cleanupSemantic(diffs)
        
        guard let diffs = diffs as? [Diff] else {
            return []
        }
        
        return diffs
    }
    func paintDiffString(diffs: [Diff]) -> NSMutableAttributedString {
        let result = NSMutableAttributedString(string: "")
        for diff in diffs {

            if let text = diff.text {
                let op = diff.operation.rawValue
                switch op {
                case 1:
                    let text = NSMutableAttributedString(string: text, attributes: nsDeletionAttributes)
                    result.append(text)
                case 2:
                    let text = NSMutableAttributedString(string: text, attributes: nsInsertionAttributes)
                    result.append(text)
                case 3:
                    let text = NSMutableAttributedString(string: text)
                    result.append(text)
                default:
                    let text = NSMutableAttributedString(string: text)
                    result.append(text)
                }
            }
        }
        return result
    }
    func createRedline(base: NSAttributedString, modified: NSAttributedString) -> NSAttributedString {
        
        // 1. Get the plain-text versions
        let baseText = base.string
        let modifiedText = modified.string
    
        let diffs = runDiff(base: baseText, modified: modifiedText)
        let ret = paintDiffString(diffs: diffs)
        return ret
        
        
    }
    
    func createRedline(original: NSAttributedString, modified: NSAttributedString) -> NSAttributedString {
        return createRedline(base: original, modified: modified)
        
    }
}


extension NSMutableAttributedString {
    static func +(lhs: NSMutableAttributedString, rhs: NSMutableAttributedString) -> NSMutableAttributedString {
        let concatenatedString = NSMutableAttributedString(attributedString: lhs)
        concatenatedString.append(rhs)
        return concatenatedString
    }
}

extension NSMutableAttributedString {
    /// Applies a bold font trait to the given range by converting the existing font(s) in that range to bold.
    func applyBoldTrait(in range: NSRange) {
        #if canImport(AppKit)
        self.enumerateAttribute(.font, in: range, options: []) { value, subrange, _ in
            let currentFont = (value as? NSFont) ?? NSFont.systemFont(ofSize: NSFont.systemFontSize)
            let boldFont = NSFontManager.shared.convert(currentFont, toHaveTrait: .boldFontMask)
            self.addAttribute(.font, value: boldFont, range: subrange)
        }
        #elseif canImport(UIKit)
        self.enumerateAttribute(.font, in: range, options: []) { value, subrange, _ in
            let currentFont = (value as? UIFont) ?? UIFont.systemFont(ofSize: UIFont.systemFontSize)
            if let descriptor = currentFont.fontDescriptor.withSymbolicTraits([.traitBold]) {
                let boldFont = UIFont(descriptor: descriptor, size: currentFont.pointSize)
                self.addAttribute(.font, value: boldFont, range: subrange)
            } else {
                let boldFont = UIFont.boldSystemFont(ofSize: currentFont.pointSize)
                self.addAttribute(.font, value: boldFont, range: subrange)
            }
        }
        #endif
    }
}
