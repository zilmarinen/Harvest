//
//  CursorMode.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

internal enum CursorMode: Identifiable {
    
    case tile
    case vertex
    
    internal var id: String {
        
        switch self {
            
        case .tile: "T"
        case .vertex: "V"
        }
    }
}
