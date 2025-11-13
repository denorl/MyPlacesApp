//
//  RoundedGlassButton.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 7/11/25.
//

import UIKit

class RoundedGlassButton: UIButton {

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }
    
    private func configure() {
        configuration = .glass()
        clipsToBounds = true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2   // make it round after layout
    }
}
