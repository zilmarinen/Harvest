//
//  LatticeViewController.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

import Alluvium
import AppKit
import Deltille

internal protocol LatticeViewControllerDelegate: NSView {
    
    func latticeViewController(_ controller: LatticeViewController,
                               didToggle drawGrid: Bool)
    
    func latticeViewController(_ controller: LatticeViewController,
                               didToggle lattice: Lattice)
}

internal class LatticeViewController: NSViewController {
    
    private lazy var stackView = with(NSStackView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.orientation = .vertical
        $0.alignment = .centerX
        $0.spacing = .spacing
        $0.addArrangedSubview(drawGridButton)
        $0.addArrangedSubview(separator)
        $0.addArrangedSubview(latticeControl)
    }
    
    private lazy var separator = with(NSBox()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.boxType = .separator
    }
    
    private lazy var drawGridButton = with(NSButton(checkboxWithTitle: "Draw Grid",
                                                    target: self,
                                                    action: #selector(button(_:)))) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.setButtonType(.toggle)
        $0.isBordered = true
        $0.refusesFirstResponder = true
        $0.state = viewModel.drawGrid ? .on : .off
    }
    
    private lazy var latticeControl = with(NSSegmentedControl(labels: viewModel.lattices.map { $0.id },
                                                              trackingMode: .selectOne,
                                                              target: self,
                                                              action: #selector(segmentedControl(_:)))) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.toolTip = "Lattice"
        $0.segmentStyle = .capsule
        
        guard let index = viewModel.lattices.firstIndex(of: viewModel.lattice) else { return }
        
        $0.setSelected(true,
                       forSegment: index)
    }
    
    private let viewModel: ViewModel
    private weak var delegate: LatticeViewControllerDelegate?
    
    internal init(viewModel: ViewModel,
                  delegate: LatticeViewControllerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init(nibName: nil,
                   bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([stackView.topAnchor.constraint(equalTo: view.topAnchor,
                                                                    constant: .padding),
                                     stackView.leftAnchor.constraint(equalTo: view.leftAnchor,
                                                                     constant: .padding),
                                     stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                                     stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                                     
                                     drawGridButton.widthAnchor.constraint(equalTo: stackView.widthAnchor),
                                     
                                     separator.widthAnchor.constraint(equalTo: stackView.widthAnchor),
                                     separator.heightAnchor.constraint(equalToConstant: 1.0)])
    }
}

private extension LatticeViewController {
    
    @objc
    func button(_ sender: NSButton) {
        
        let drawGrid = sender.state == .on
        
        delegate?.latticeViewController(self,
                                        didToggle: drawGrid)
    }
    
    @objc
    func segmentedControl(_ sender: NSSegmentedControl) {
        
        guard sender.indexOfSelectedItem >= 0,
              sender.indexOfSelectedItem < viewModel.lattices.count else { return }
        
        let lattice = viewModel.lattices[sender.indexOfSelectedItem]
        
        delegate?.latticeViewController(self,
                                        didToggle: lattice)
    }
}
