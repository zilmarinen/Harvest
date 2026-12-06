//
//  Tool.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

internal enum Tool: CaseIterable, Identifiable {
    
    case surface
    case water
    
    internal var id: String {
        
        switch self {
            
        case .surface: "Surface"
        case .water: "Water"
        }
    }
}
