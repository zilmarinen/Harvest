//
//  Fluid.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

import Alluvium
import NSColorCrayola

public enum Fluid: Int, CaseIterable, Codable, Identifiable, Sendable {
    
    case ocean
    case river
    
    public var id: String {
        
        switch self {
            
        case .ocean: "Ocean"
        case .river: "River"
        }
    }
}

public extension Fluid {
    
    var colorPalette: ColorPalette {
        
        switch self {
            
        case .ocean: .init(.init(.seaSerpent),
                           .init(.seaGreen),
                           .init(.robinsEggBlue),
                           .init(.skyBlue))
            
        case .river: .init(.init(.pacificBlue),
                           .init(.moonstone),
                           .init(.lapisLazuli),
                           .init(.greenSheen))
        }
    }
}
