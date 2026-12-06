//
//  CursorMode.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

import AppKit

internal enum CursorMode: String, Identifiable {
    
    case tile
    case vertex
    
    internal var id: String {
        
        rawValue.capitalized
    }
    
    internal var color: NSColor {
        
        switch self {
            
        case .tile: .systemPink
        case .vertex: .systemPurple
        }
    }
}
