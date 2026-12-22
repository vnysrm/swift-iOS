//
//  ResultBuilders.swift
//  SwiftLab
//
//

/*
 Result Builders: Declarative syntax with Typed Composition
 ----------------
  A result builder lets a DSL accept a sequence of statements and combine their results into one value.
  The compiler transforms supported block constructs into calls to builder methods such as buildBlock, buildEither,
  and buildArray.
 
  SwiftUI's viewBuilder is familiar use; the syntax is declarative,
  but the builder's type model and transformations still determine what the block can express.
 
  The compiler rewrite builder statements into method calls. Ex: a sequence of expressions is conceptually
  passed through buildExpression, then combined by buildBlock. An if/else branch can be represented by
    buildEither(first:) or buildEither(second:); a loop can become an array of components through buildArray
 
 DSL block:
 expression ->  buildExpression
 if/else    ->  buildEither
 for-in     ->  buildArray
 sequence   ->  buildBlock
 
 These are compile-time transformations governed by result-builder language rules.
 Exact intermediate type shape is a compiler detail and may change;
 the defined builder methods and accepted source syntax are the reliable API model.
 */

import AppKit
import Playgrounds

#Playground {
    func greet(name: String) -> NSAttributedString {
        let attributes = [NSAttributedString.Key.foregroundColor : NSColor.red]
        
        let message = NSMutableAttributedString()
        message.append(NSAttributedString(string: "Hello "))
        message.append(NSAttributedString(string: name, attributes: attributes))
        
        let attributes2 = [
            NSAttributedString.Key.font : NSFont.systemFont(ofSize: 20),
            NSAttributedString.Key.foregroundColor : NSColor.blue
        ]
        message.append(NSAttributedString(string: ", Mother of Dhanna", attributes: attributes2))
        
        return message
    }
    let res = greet(name: "Dhannakar")
    
    typealias TextA = NSMutableAttributedString
    
    @resultBuilder
    enum AttributedStringBuilder {
        static func buildBlock(_ components: NSAttributedString...) -> NSAttributedString {
            let attributedString = NSMutableAttributedString()
            for component in components {
                attributedString.append(component)
            }
            return attributedString
        }
        
        static func buildOptional(_ component: NSAttributedString?) -> NSAttributedString {
            component ?? NSAttributedString()
        }
        
        static func buildEither(first component: NSAttributedString) -> NSAttributedString {
            component
        }
        
        static func buildEither(second component: NSAttributedString) -> NSAttributedString {
            component
        }
        
        static func buildArray(_ components: [NSAttributedString]) -> NSAttributedString {
            let attributedString = NSMutableAttributedString()
            for component in components {
                attributedString.append(component)
            }
            return attributedString
        }
        
        
        
        static func buildExpression(_ expression: NSAttributedString) -> NSAttributedString {
            expression
        }
        
        static func buildExpression(_ expression: SpecialCharacters) -> NSAttributedString {
            switch expression {
            case .lineBreak:
                return TextA("\n")
            case .comma:
                return TextA(",")
            }
        }
    }
    
    enum SpecialCharacters {
        case lineBreak
        case comma
    }
    
    
    @AttributedStringBuilder
    func greetBuilder(name: String) -> NSAttributedString {
        NSMutableAttributedString(string: "Hello ")
        NSMutableAttributedString(string: name)
        NSMutableAttributedString(string: ", Mother of Dhanna")
    }
    
    let res1 = greetBuilder(name: "Dhannakar")
    
    @AttributedStringBuilder
    func greetBuilder(name: String, title: String) -> NSAttributedString {
        NSMutableAttributedString(string: "Hello ")
        NSMutableAttributedString(string: name)
            .color(.red)
        NSMutableAttributedString(string: ", ")
        NSMutableAttributedString(string: title)
            .font(.systemFont(ofSize: 20))
            .color(.blue)
    }
    
    let res2 = greetBuilder(name: "Dhannakar", title: "Mother of Dhanna")
    
    
    @AttributedStringBuilder
    func greetBuilder2(name: String, title: String) -> NSAttributedString {
        TextA("Hello ")
        TextA(name)
            .color(.red)
        //        Text(", ")
        //        Text(title)
        //            .font(.systemFont(ofSize: 20))
        //            .color(.blue)
        if !title.isEmpty {
            TextA(", ")
            TextA(title)
                .font(.systemFont(ofSize: 20))
                .color(.blue)
        } else {
            TextA(", No title")
        }
    }
    
    let res3 = greetBuilder2(name: "Dhannakar", title: "Mother of Dhanna")
    
    let res4 = greetBuilder2(name: "Dhannakar", title: "")
    
    @AttributedStringBuilder
    func greetBuilder3(name: String, titles: [String]) -> NSAttributedString {
        TextA("Hello ")
        TextA(name)
            .color(.red)
        if !titles.isEmpty {
            for title in titles {
                TextA(", ")
                TextA(title)
                    .font(.systemFont(ofSize: 20))
                    .color(.blue)
            }
        } else {
            TextA(", No title")
        }
    }
    
    let titles = ["Halee",
                  "Mhysa",
                  "First of Her Name",
                  "Silver Lady",
                  "The Mother of Dhanna"]
    let res5 = greetBuilder3(name: "Dhannakar", titles: titles)
    
    
    @AttributedStringBuilder
    func greetBuilder4(name: String, titles: [String]) -> NSAttributedString {
        TextA("Hello ")
        TextA(name)
            .color(.red)
        if !titles.isEmpty {
            for title in titles {
                SpecialCharacters.comma
                SpecialCharacters.lineBreak
                //          Text(", ")
                //          Text("\n")
                TextA(title)
                    .font(.systemFont(ofSize: 20))
                    .color(.blue)
            }
        } else {
            TextA(", No title")
        }
    }
    
    let res6 = greetBuilder4(name: "Dhannakar", titles: titles)
    
}

extension NSMutableAttributedString {
    
    nonisolated convenience init(_ string: String) {
        self.init(string: string)
    }
    
    public func color(_ color : NSColor) -> NSMutableAttributedString {
        self.addAttribute(NSAttributedString.Key.foregroundColor, value: color,
                          range: NSRange(location: 0, length: self.length))
        return self
    }
    
    public func font(_ font : NSFont) -> NSMutableAttributedString {
        self.addAttribute(NSAttributedString.Key.font, value: font,
                          range: NSRange(location: 0, length: self.length))
        return self
    }
}
