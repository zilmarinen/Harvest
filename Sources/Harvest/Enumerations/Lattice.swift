//
//  Lattice.swift
//  Harvest
//
//  Created by Zack Brown on 05/12/2026.
//

import Deltille

public enum Lattice: CaseIterable,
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
}
