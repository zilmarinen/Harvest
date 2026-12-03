//
//  ZoomLevel.swift
//  Harvest
//
//  Created by Zack Brown on 15/11/2026.
//

import Deltille

public enum ZoomLevel: CaseIterable,
                       Identifiable {
    
    case x1
    case x2
    case x4
    
    public var id: String {
        
        switch self {
            
        case .x1: "x1"
        case .x2: "x2"
        case .x4: "x4"
        }
    }
    
    internal var lattice: Double {
        
        switch self {
            
        case .x1: 4.0
        case .x2: 8.0
        case .x4: 16.0
        }
    }
    
    internal func focus(tile: Triangle) -> Set<Triangle> {
        
        let region = tile.transpose(.tile,
                                    .region)
        
        switch self {
            
        case .x1:
            
            return region.disc(5)
            
        case .x2:
            
            return region.disc(4)
            
        case .x4:
            
            return region.disc(3)
        }
    }
}
