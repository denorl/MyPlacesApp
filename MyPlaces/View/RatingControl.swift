//
//  RatingControl.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 31/10/25.
//

import UIKit

@IBDesignable
class RatingControl: UIStackView {
    
    @IBInspectable var starSize: CGSize = CGSize(width: 44, height: 44) {
        didSet {
            setupButtons()
        }
    }
    
    var canEditRating: Bool = true
    
    var rating = 0 {
        didSet {
            updatePlaceRatingButtons()
        }
    }
    
    private var ratingButtons: [UIButton] = []
    let filledStar = UIImage(named: "filledStar")
    let emptyStar = UIImage(named: "emptyStar")
    let highlightedStar = UIImage(named: "highlightedStar")

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButtons()
    }
    
    required init(coder: NSCoder) {
        super.init(coder: coder)
        setupButtons()
    }
    
    
    @objc private func ratingButtonTapped(button: UIButton) {
        guard canEditRating == true else { return }
        guard let buttonIndex = ratingButtons.firstIndex(of: button) else { return }
        let selectedRating = buttonIndex + 1
        if selectedRating == rating {
            rating = 0
        } else {
            rating = selectedRating
        }
    }
    
    private func setupButtons() {
        for button in ratingButtons {
            removeArrangedSubview(button)
            button.removeFromSuperview()
        }
        
        ratingButtons.removeAll()
        
        for _ in 0..<5 {
            let button = UIButton()
            
            //Add button images
            button.setImage(filledStar, for: .selected)
            button.setImage(emptyStar, for: .normal)
            button.setImage(highlightedStar, for: .highlighted)
            button.setImage(highlightedStar, for: [.highlighted, .selected])
            
            //Add Constraints
            button.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                button.heightAnchor.constraint(equalToConstant: starSize.height),
                button.widthAnchor.constraint(equalToConstant: starSize.width)
            ])
            
            //Add button action
    
            button.addTarget(self, action: #selector(ratingButtonTapped(button: )), for: .touchUpInside)
            
            
            //Add button to StackView
            addArrangedSubview(button)
            ratingButtons.append(button)
        }
    }
    
    private func updatePlaceRatingButtons() {
        for (index, button) in ratingButtons.enumerated() {
            button.isSelected = index < rating
        }
    }

}
