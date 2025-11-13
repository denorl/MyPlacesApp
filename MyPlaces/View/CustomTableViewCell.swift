//
//  CustomTableViewCell.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 28/10/25.
//

import UIKit

class CustomTableViewCell: UITableViewCell {

    @IBOutlet weak var placeImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var placeTypeLabel: UILabel!
    @IBOutlet var ratingView: RatingControl!
    
    private func configureRatingView(for place: Place) {
        ratingView.rating = Int(place.rating)
        ratingView.canEditRating = false
    }
    
    func configure(for place: Place) {
        nameLabel.text = place.name
        locationLabel.text = place.location
        locationLabel.minimumScaleFactor = 0.5
        locationLabel.numberOfLines = 2
        placeTypeLabel.text = place.type
        
        placeImage.image = UIImage(data: place.image!)
        placeImage.contentMode = .scaleAspectFill
        placeImage.layer.cornerRadius = placeImage.frame.size.height / 2
        placeImage.clipsToBounds = true
        
        configureRatingView(for: place)
    }
    
    
    
}
