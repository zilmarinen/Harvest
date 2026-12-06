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
    
    private lazy var toolButton = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = true
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.bezelColor = .systemBrown
        $0.title = "Tools"
    }
    
    internal lazy var cursorControl = with(CursorControl()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    internal init() {
            
        super.init(frame: .zero)

        addSubview(toolButton)
        addSubview(cursorControl)

        NSLayoutConstraint.activate([
            
            toolButton.leftAnchor.constraint(equalTo: leftAnchor,
                                        constant: .spacing),
            toolButton.topAnchor.constraint(equalTo: topAnchor,
                                       constant: .spacing),
            toolButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            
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

private extension ToolbarView {
    
    @objc
    func button(_ sender: NSButton) {
        
        //
    }
}
