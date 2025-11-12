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
    
    func configureRatingView(for place: Place) {
        ratingView.rating = Int(place.rating)
        ratingView.canEditRating = false
    }
    
}
