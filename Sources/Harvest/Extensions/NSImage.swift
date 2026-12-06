//
//  NSImage.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

import AppKit

internal extension NSImage {
    
    enum Icon: String {
        
        case hammer
        
        case `switch` = "switch.2"
    }
    
    convenience init?(icon: Icon) {
        
        self.init(systemSymbolName: icon.rawValue,
                  accessibilityDescription: icon.rawValue)
    }
}
