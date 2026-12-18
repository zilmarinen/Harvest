//
//  Fluid.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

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
            
        case .ocean: .init(.seaSerpent,
                           .seaGreen,
                           .robinsEggBlue,
                           .skyBlue)
            
        case .river: .init(.pacificBlue,
                           .turquoisePearl,
                           .lapisLazuli,
                           .greenSheen)
        }
    }
}
