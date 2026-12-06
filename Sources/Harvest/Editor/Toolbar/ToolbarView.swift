//
//  ToolbarView.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

import Alluvium
import AppKit
import Deltille

internal protocol ToolbarViewDelegate: NSView {
    
    func toolbarView(didTap view: ToolbarView,
                     lattice button: NSButton)
    
    func toolbarView(didTap view: ToolbarView,
                     tools button: NSButton)
}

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
        $0.title = viewModel.tool.id
        $0.image = .init(icon: .hammer)
        $0.imageHugsTitle = true
        $0.imagePosition = .imageTrailing
    }
    
    private lazy var latticeButton = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = false
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.image = .init(icon: .switch)
        $0.imageScaling = .scaleProportionallyUpOrDown
    }
    
    internal lazy var cursorControl = with(CursorControl()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private let viewModel: ViewModel
    private weak var delegate: ToolbarViewDelegate?
    
    internal init(viewModel: ViewModel,
                  delegate: ToolbarViewDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init(frame: .zero)
        
        addSubview(toolButton)
        addSubview(latticeButton)
        addSubview(cursorControl)
        
        NSLayoutConstraint.activate([toolButton.leftAnchor.constraint(equalTo: leftAnchor,
                                                                      constant: .spacing),
                                     toolButton.topAnchor.constraint(equalTo: topAnchor,
                                                                     constant: .spacing),
                                     toolButton.centerYAnchor.constraint(equalTo: centerYAnchor),
                                     
                                     cursorControl.topAnchor.constraint(equalTo: topAnchor,
                                                                        constant: .spacing),
                                     cursorControl.centerYAnchor.constraint(equalTo: centerYAnchor),
                                     
                                     latticeButton.leftAnchor.constraint(equalTo: cursorControl.rightAnchor,
                                                                         constant: .spacing),
                                     latticeButton.centerYAnchor.constraint(equalTo: toolButton.centerYAnchor),
                                     latticeButton.widthAnchor.constraint(equalToConstant: .buttonSize),
                                     latticeButton.trailingAnchor.constraint(equalTo: trailingAnchor,
                                                                             constant: -.spacing)])
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private extension ToolbarView {
    
    @objc
    func button(_ sender: NSButton) {
        
        switch sender {
            
        case latticeButton:
            
            delegate?.toolbarView(didTap: self,
                                  lattice: sender)
            
        case toolButton:
            
            delegate?.toolbarView(didTap: self,
                                  tools: sender)
            
        default: fatalError("Invalid sender for toolbar item")
        }
    }
}
