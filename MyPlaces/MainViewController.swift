//
//  MainViewController.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 27/10/25.
//

import UIKit
import CoreData

enum AppAssets: String {
    case mock = "mockImage"
    case imagePlaceholder = "imagePlaceholder"
    case addImagePlaceholder = "addImagePlaceholder"
}

class MainViewController: UIViewController {
    
    private var places = [Place]()
    private var filteredPlaces = [Place]()
    private let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    private let searchController = UISearchController(searchResultsController: nil)
    
    private var isAscending = true
    private var searchBarIsEmpty: Bool {
        guard let text = searchController.searchBar.text else { return false }
        return text.isEmpty
    }
    private var isSearching: Bool {
        return searchController.isActive && !searchBarIsEmpty
    }
    
    @IBOutlet var tableView: UITableView!
    @IBOutlet var segmentedControl: UISegmentedControl!
    @IBOutlet var sortButton: UIBarButtonItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fetchPlaces()
        configureSearchController()
        sortButton.image = isAscending ? UIImage(systemName: "arrowshape.down.fill") : UIImage(systemName: "arrowshape.up.fill")
    }
    
    deinit {
        print("The MainVC is deinitialized")
    }
    
    func fetchPlaces() {
        let request = NSFetchRequest<Place>(entityName: "Place")
        do {
            places = try context.fetch(request)
            tableView.reloadData()
        } catch {
            print("Error fetching data from CoreData: \(error.localizedDescription)")
        }
    }
    
    @IBAction func sortSelection(_ sender: UISegmentedControl) {
        fetchPlaces()
        sortPlaces()
    }
    
    @IBAction func reverseSorting(_ sender: UIBarButtonItem) {
        isAscending.toggle()
        sortButton.image = isAscending ? UIImage(systemName: "arrowshape.down.fill") : UIImage(systemName: "arrowshape.up.fill")
        places.reverse()
        tableView.reloadData()
    }
    
    private func sortPlaces() {
        if segmentedControl.selectedSegmentIndex == 0 {
            places = places.sorted(using: KeyPathComparator(\.date, order: .forward))
        } else {
            places = places.sorted(using: KeyPathComparator(\.name, order: .forward))
        }
        tableView.reloadData()
    }
    
    private func configureSearchController() {
        searchController.searchResultsUpdater = self
        searchController.searchBar.placeholder = "Search"
        searchController.obscuresBackgroundDuringPresentation = false
        navigationItem.searchController = searchController
        definesPresentationContext = false
    }
    
    // MARK: - Navigation    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showDetail" {
            guard let indexPath = tableView.indexPathForSelectedRow else { return }
            let place = places[indexPath.row]
            
            guard let destinationVC = segue.destination as? NewPlaceViewController else { return }
            destinationVC.currentPlace = place
        }
    }

    @IBAction func unwindSegue(_ segue: UIStoryboardSegue) {
        guard let newPlaceVC = segue.source as? NewPlaceViewController else { return }
        newPlaceVC.savePlace()
        fetchPlaces()
    }
    
    func removePlace(place: Place) {
        context.delete(place)
        do {
            try context.save()
        } catch {
            print(error.localizedDescription)
        }
    }
}




// MARK: - Table view data source
extension MainViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isSearching {
            return filteredPlaces.count
        }
        return places.isEmpty ? 0 : places.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! CustomTableViewCell
        
        var place = Place()
        place = isSearching ? filteredPlaces[indexPath.row] : places[indexPath.row]
        
        cell.nameLabel.text = place.name
        cell.locationLabel.text = place.location
        cell.placeTypeLabel.text = place.type
        cell.placeImage.image = UIImage(data: place.image!)
        cell.placeImage.layer.cornerRadius = cell.placeImage.frame.size.height / 2
        cell.placeImage.clipsToBounds = true
        cell.configureRatingView(for: place)
        
        
        return cell
    }
}

//MARK: - TableView Delegate
extension MainViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 85
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let place = places[indexPath.row]
            removePlace(place: place)
            places.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
}

//MARK: - UISearchResultsUpdating
extension MainViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        filterContentForSearchText(searchText: searchController.searchBar.text!)
        tableView.reloadData()
    }
    
    private func filterContentForSearchText(searchText: String) {
        let request: NSFetchRequest<Place> = Place.fetchRequest()
        let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let p1 = NSPredicate(format: "name CONTAINS[cd] %@", term)
        let p2 = NSPredicate(format: "location CONTAINS[cd] %@", term)
        request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [p1, p2])
        do {
            filteredPlaces = try context.fetch(request)
        } catch {
            print("Error fetching data from CoreData: \(error.localizedDescription)")
        }
    }
}
