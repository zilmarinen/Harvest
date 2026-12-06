//
//  ToolbarView.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

import Alluvium
import AppKit
import Deltille

internal class ToolbarView: NSView {
    
    private lazy var separator = with(NSBox()) {
            
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.boxType = .separator
        $0.fillColor = .red
    }
    
    private lazy var label = with(NSTextField()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.textColor = .labelColor
        $0.isEditable = false
        $0.isBordered = false
        $0.maximumNumberOfLines = 1
        $0.backgroundColor = .clear
        $0.alignment = .center
        $0.stringValue = "toolbar"
    }
    
    internal lazy var cursorControl = with(CursorControl()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    internal init() {
            
        super.init(frame: .zero)

        addSubview(separator)
        addSubview(label)
        addSubview(cursorControl)

        NSLayoutConstraint.activate([

            separator.heightAnchor.constraint(equalToConstant: 1.0),
            separator.topAnchor.constraint(equalTo: topAnchor),
            separator.leftAnchor.constraint(equalTo: leftAnchor),
            separator.rightAnchor.constraint(equalTo: rightAnchor),
            
            label.leftAnchor.constraint(equalTo: leftAnchor,
                                        constant: .spacing),
            label.topAnchor.constraint(equalTo: topAnchor,
                                       constant: .spacing),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            cursorControl.topAnchor.constraint(equalTo: topAnchor,
                                               constant: .spacing),
            cursorControl.centerYAnchor.constraint(equalTo: centerYAnchor),
            cursorControl.trailingAnchor.constraint(equalTo: trailingAnchor,
                                                    constant: -.spacing)
        ])
    }

    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
