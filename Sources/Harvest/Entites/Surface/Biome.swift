//
//  Biome.swift
//
//  Created by Zack Brown on 17/10/2025.
//

import Alluvium
import NSColorCrayola

public enum Biome: Int, CaseIterable, Codable, Identifiable, Sendable {
    
    case boreal
    case chaparral
    case deciduous
    case prairie
    case rainforest
    case scrubland
    case tundra
    
    public var id: String {
        
        switch self {
            
        case .boreal: "Boreal"
        case .chaparral: "Chaparral"
        case .deciduous: "Deciduous"
        case .prairie: "Prairie"
        case .rainforest: "Rainforest"
        case .scrubland: "Scrubland"
        case .tundra: "Tundra"
        }
    }
}

public extension Biome {
    
    var colorPalette: ColorPalette {
        
        switch self {
            
        case .boreal: .init(.init(.rawUmber),
                            .init(.rawSienna),
                            .init(.apricot),
                            .init(.absoluteZero))
            
        case .chaparral: .init(.init(.bigFootFeet),
                               .init(.bittersweet),
                               .init(.bittersweetShimmer),
                               .init(.bananaMania))
            
        case .deciduous: .init(.init(.asparagus),
                               .init(.eucalyptus),
                               .init(.mountainMeadow),
                               .init(.peridot))
            
        case .prairie: .init(.init(.orangeYellow),
                             .init(.sunglow),
                             .init(.sunsetPearl),
                             .init(.winterSky))
            
        case .rainforest: .init(.init(.leatherJacket),
                                .init(.tropicalRainForest),
                                .init(.fern),
                                .init(.fieryRose))
            
        case .scrubland: .init(.init(.orchidPearl),
                               .init(.mulberry),
                               .init(.mauvelous),
                               .init(.green))
            
        case .tundra: .init(.init(.midnightBlue),
                            .init(.sapphire),
                            .init(.cornflower),
                            .init(.brightYellow))
        }
    }
}
