//
//  SIMD.swift
//  Harvest
//
//  Created by Zack Brown on 17/12/2026.
//

import Euclid
import simd

public extension SIMD4 where Scalar: BinaryFloatingPoint {
    
    init(_ color: Color) {
        
        self.init(Scalar(color.red),
                  Scalar(color.green),
                  Scalar(color.blue),
                  Scalar(color.alpha))
    }
}
