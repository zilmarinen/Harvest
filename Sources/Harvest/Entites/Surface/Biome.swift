//
//  Biome.swift
//
//  Created by Zack Brown on 17/10/2025.
//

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
            
        case .boreal: .init(.rawUmber,
                            .rawSienna,
                            .apricot,
                            .absoluteZero)
            
        case .chaparral: .init(.bigFootFeet,
                               .bittersweet,
                               .bittersweetShimmer,
                               .bananaMania)
            
        case .deciduous: .init(.asparagus,
                               .eucalyptus,
                               .mountainMeadow,
                               .peridot)
            
        case .prairie: .init(.orangeYellow,
                             .sunglow,
                             .sunsetPearl,
                             .winterSky)
            
        case .rainforest: .init(.leatherJacket,
                                .tropicalRainForest,
                                .fern,
                                .fieryRose)
            
        case .scrubland: .init(.orchidPearl,
                               .mulberry,
                               .mauvelous,
                               .green)
            
        case .tundra: .init(.midnightBlue,
                            .sapphire,
                            .cornflower,
                            .brightYellow)
        }
    }
}
