//
//  MapManager.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 10/11/25.
//
import UIKit
import MapKit

class MapManager {
    let locationManager = CLLocationManager()
    private let regionInMeters = 1000.00
    private var placeLocation: CLLocation?
    private var directionsArray: [MKDirections] = []
    private var alertWindow: UIWindow?
    
    init() {
        print("The MapManager is initialized")

    }
    deinit {
        print("The MapManager is deinitialized")
    }
    
    func setupPlacemark(place: Place?, mapView: MKMapView) async {
        guard let place = place else { return }
        guard let location = place.location else { return }
        guard let request = MKGeocodingRequest(addressString: location) else { return }
        
        do {
            let mapItems = try await request.mapItems
            guard let firstItem = mapItems.first else { return }
            
            let annotation = MKPointAnnotation()
            annotation.title = place.name
            annotation.subtitle = place.type
            annotation.coordinate = firstItem.location.coordinate
            placeLocation = firstItem.location
            
            mapView.showAnnotations([annotation], animated: true)
            mapView.selectAnnotation(annotation, animated: true)
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func resetMapView(mapView: MKMapView, withNew directions: MKDirections) {
        mapView.removeOverlays(mapView.overlays)
        directionsArray.append(directions)
        let _ = directionsArray.map { $0.cancel() }
        directionsArray.removeAll()
    }
    
    func checkLocationAuthorization(mapView: MKMapView, segueIdentifier: String, ifNotAuthorized presentAlert: () -> Void) {
        print("Checking location authorization...")
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
            break
        case .restricted:
            // Access is restricted; inform the user if needed.
            break
        case .denied:
            //MARK: - message
            presentAlert()
            break
        case .authorizedWhenInUse:
            mapView.showsUserLocation = true
            if segueIdentifier == "getAddress" { showUserLocation(for: mapView) }
            break
        case .authorizedAlways:
            break
        case .authorized:
            // Deprecated on modern platforms but included for completeness.
            mapView.showsUserLocation = true
            break
        @unknown default:
            print("New case added")
        }
    }
    
    func checkLocationAuthorization(mapView: MKMapView, segueIdentifier: String) {
        print("Checking location authorization...")
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
            break
        case .restricted:
            // Access is restricted; inform the user if needed.
            break
        case .denied:
            //MARK: - message
            showAlert(title: "Some", message: "Any")
            break
        case .authorizedWhenInUse:
            mapView.showsUserLocation = true
            if segueIdentifier == "getAddress" { showUserLocation(for: mapView) }
            break
        case .authorizedAlways:
            break
        case .authorized:
            // Deprecated on modern platforms but included for completeness.
            mapView.showsUserLocation = true
            break
        @unknown default:
            print("New case added")
        }
    }
    
    func getDirections(for mapView: MKMapView, previousLocation: (CLLocation) -> Void) {
        guard
            let request = createDirectionRequest(),
            let location = locationManager.location?.coordinate
        else {
            showAlert(title: "Couldn't get the route", message: "Check location services state the settings")
            return
        }
        
        locationManager.startUpdatingLocation()
        previousLocation(CLLocation(latitude: location.latitude, longitude: location.longitude))
        
        let directions = MKDirections(request: request)
        resetMapView(mapView: mapView, withNew: directions)
        
        directions.calculate { response, error in
            
            if let error = error {
                print(error.localizedDescription)
            }
            
            guard let response = response else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Couldn't get the route", message: "Check location services state the settings")
                }
                return
            }
            
            for route in response.routes {
                DispatchQueue.main.async {
                    mapView.addOverlay(route.polyline)
                    mapView.setVisibleMapRect(route.polyline.boundingMapRect, animated: true)
                }
                let distacne = String(format: "%.1f", route.distance / 1000)
                let travelTime = route.expectedTravelTime
                print("The distance to the destination is \(distacne) km.")
                print("Expected travel time is \(travelTime) seconds.")
            }
        }
    }
    
    func showUserLocation(for mapView: MKMapView) {
        if let location = locationManager.location?.coordinate {
            let region = MKCoordinateRegion(
                center: location,
                latitudinalMeters: regionInMeters,
                longitudinalMeters: regionInMeters)
            mapView.setRegion(region, animated: true)
        }
    }
    
    
    private func createDirectionRequest() -> MKDirections.Request? {
        guard let destinationLocation = placeLocation else { return nil }
        
        let source = MKMapItem.forCurrentLocation()
        let destination = MKMapItem(location: destinationLocation, address: nil)
        
        let request = MKDirections.Request()
        request.destination = destination
        request.source = source
        request.transportType = .automobile
        request.requestsAlternateRoutes = true
        
        return request
    }
    
    func startTrackingUserLocation(for mapView: MKMapView, and location: CLLocation?, closure: (_ currentLocation: CLLocation) -> Void) {
        guard let location = location else { return }
        let center = getCenterCoordinate(mapView: mapView)
        guard center.distance(from: location) > 50 else { return }
        closure(center)
    }
    
    func getCenterCoordinate(mapView: MKMapView) -> CLLocation {
        let latitude = mapView.centerCoordinate.latitude
        let longitude = mapView.centerCoordinate.longitude
        return CLLocation(latitude: latitude, longitude: longitude)
    }
    
    func showAlert(title: String, message: String) {
        print("Alert is presented")
        let alertVC = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { _ in
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }
                if UIApplication.shared.canOpenURL(settingsUrl) {
                    UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                        print("Settings opened: \(success)") // Prints true
                    })
                    self.alertWindow = nil
                }
            }
        alertVC.addAction(settingsAction)
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .default) { _ in
            self.alertWindow = nil
        }
        alertVC.addAction(cancelAction)
        
        guard
            let windowScene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
                
        else { return }
        
        let alertWindow = UIWindow(windowScene: windowScene)
        alertWindow.rootViewController = UIViewController()
        alertWindow.windowLevel = UIWindow.Level.alert + 1
        alertWindow.makeKeyAndVisible()
        alertWindow.rootViewController?.present(alertVC, animated: true)
        
        self.alertWindow = alertWindow
    }
    
}
