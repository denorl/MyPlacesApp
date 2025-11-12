//
//  MapViewController.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 6/11/25.
//

import UIKit
import CoreData
import MapKit
import GeoToolbox

protocol MapViewControllerDelegate: NSObjectProtocol {
    func getAddress(_ address: String?)
}

class MapViewController: UIViewController {
    
    let mapManager = MapManager()
    weak var mapViewControllerDelegate: MapViewControllerDelegate?
    var place: Place?
    var incomeSegueIdentifier = ""
    private let annotationIdentifier = "annotationIdentifier"
   
    private var previousLocation: CLLocation? {
        didSet {
            mapManager.startTrackingUserLocation(
                for: mapView,
                and: previousLocation) { currentLocation in
                    self.previousLocation = previousLocation
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        self.mapManager.showUserLocation(for: self.mapView)
                    }
                }
        }
    }
    
    deinit {
        print("The MapVC is deinitialized")
    }
    
    @IBOutlet var mapView: MKMapView!
    @IBOutlet var dismissButton: UIButton!
    @IBOutlet var mapPinImage: UIImageView!
    @IBOutlet var addressLabel: UILabel!
    @IBOutlet var doneButton: RoundedGlassButton!
    @IBOutlet var goButton: RoundedGlassButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mapView.delegate = self
        dismissButton.configuration?.image = UIImage(systemName: "xmark")
        dismissButton.tintColor = .black
        setupMapView()
        setupLocationManager()
    }
   
    @IBAction func goButtonPresed() {
        mapManager.getDirections(for: mapView) { location in
            self.previousLocation = location
        }
    }
    
    @IBAction func centerViewInUserLocation() {
        mapManager.showUserLocation(for: mapView)
    }
    
    @IBAction func doneButtonPressed() {
        mapViewControllerDelegate?.getAddress(addressLabel.text)
        dismiss(animated: true)
    }
    
    
    @IBAction func dismissVC() {
        dismiss(animated: true)
    }
    
    private func setupMapView() {
        goButton.isHidden = true
        mapManager.checkLocationAuthorization(mapView: mapView, segueIdentifier: incomeSegueIdentifier)
        
        if incomeSegueIdentifier == "showPlace" {
            Task { await mapManager.setupPlacemark(place: place, mapView: mapView) }
            mapPinImage.isHidden = true
            addressLabel.isHidden = true
            doneButton.isHidden = true
            goButton.isHidden = false
        }
    }
 
    private func setupLocationManager() {
        mapManager.locationManager.delegate = self
        mapManager.locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
}

//MARK: - MKMapViewDelegate
extension MapViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? {
        guard let place = place else { return nil }
        guard !(annotation is MKUserLocation) else { return nil }
        
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: annotationIdentifier) as? MKMarkerAnnotationView
        
        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: annotationIdentifier)
            annotationView?.canShowCallout = true
        } else {
            annotationView?.annotation = annotation
        }
        
        if let imageData = place.image {
            let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
            imageView.layer.cornerRadius = 20
            imageView.clipsToBounds = true
            imageView.image = UIImage(data: imageData)
            annotationView?.rightCalloutAccessoryView = imageView
        } else {
            annotationView?.rightCalloutAccessoryView = nil
        }
        return annotationView
    }
    
    func mapView(_ mapView: MKMapView, rendererFor overlay: any MKOverlay) -> MKOverlayRenderer {
        guard let polyline = overlay as? MKPolyline else {
            return MKOverlayRenderer(overlay: overlay)
        }
        let renderer = MKPolylineRenderer(polyline: polyline)
        renderer.strokeColor = .blue
        
        return renderer
    }
}

extension MapViewController: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // React to authorization changes here to avoid blocking UI on main thread.
        mapManager.checkLocationAuthorization(mapView: mapView, segueIdentifier: incomeSegueIdentifier) 
    }
    
    func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
        let center = mapManager.getCenterCoordinate(mapView: mapView)
        if incomeSegueIdentifier == "showPlace" && previousLocation != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                self.mapManager.showUserLocation(for: mapView)
            }
        }
        guard let request = MKReverseGeocodingRequest(location: center) else { return }
        Task {
            let mapItems = try await request.mapItems
            let item = mapItems.first
            await MainActor.run {
                addressLabel.text = item?.address?.shortAddress
                
            }
        }
    }
    
    
}
