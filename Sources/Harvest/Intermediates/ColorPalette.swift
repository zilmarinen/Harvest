//
//  ColorPalette.swift
//  Harvest
//
//  Created by Zack Brown on 16/12/2026.
//

import AppKit
import Euclid
import NSColorCrayola

public struct ColorPalette: Sendable {
    
    public enum Key: CaseIterable {
        
        case primary
        case secondary
        case tertiary
        case quaternary
    }
    
    public let primary: Color
    public let secondary: Color
    public let tertiary: Color
    public let quaternary: Color
    
    public init(_ primary: Color,
                _ secondary: Color,
                _ tertiary: Color? = nil,
                _ quaternary: Color? = nil) {
        
        self.primary = primary
        self.secondary = secondary
        self.tertiary = tertiary ?? primary
        self.quaternary = quaternary ?? secondary
    }
    
    public init(_ primary: NSColor,
                _ secondary: NSColor,
                _ tertiary: NSColor? = nil,
                _ quaternary: NSColor? = nil) {
        
        self.init(.init(primary),
                  .init(secondary),
                  .init(tertiary ?? primary),
                  .init(quaternary ?? secondary))
    }
    
    public init(_ primary: NSColor.Crayola,
                _ secondary: NSColor.Crayola,
                _ tertiary: NSColor.Crayola? = nil,
                _ quaternary: NSColor.Crayola? = nil) {
        
        self.init(.init(primary),
                  .init(secondary),
                  .init(tertiary ?? primary),
                  .init(quaternary ?? secondary))
    }
}

public extension ColorPalette {
    
    func color(for key: Key) -> Color {

        switch key {
                
        case .primary: primary
        case .secondary: secondary
        case .tertiary: tertiary
        case .quaternary: quaternary
        }
    }
    
    func random(_ keys: [Key]? = nil) -> Color {
        
        let keys = keys ?? Key.allCases
        
        let values = keys.map {
            
            color(for: $0)
        }
        
        return values.randomElement()!
    }
    
    func color(for index: Int,
               _ keys: [Key]? = nil) -> Color {
        
        let keys = keys ?? Key.allCases
        
        let values = keys.map {
            
            color(for: $0)
        }
        
        return values[abs(index) % values.count]
    }
}
