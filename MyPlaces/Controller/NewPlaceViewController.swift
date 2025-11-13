//
//  NewPlaceViewController.swift
//  MyPlaces
//
//  Created by Denis's MacBook on 28/10/25.
//

import UIKit
import CoreData
import PhotosUI


class NewPlaceViewController: UITableViewController, UINavigationControllerDelegate {
    
    var currentPlace: Place!
    var imageIsChanged = false
    
    private let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    @IBOutlet weak var placeImage: UIImageView!
    @IBOutlet weak var placeName: UITextField!
    @IBOutlet weak var placeLocation: UITextField!
    @IBOutlet weak var placeType: UITextField!
    @IBOutlet weak var saveNewPlaceButton: UIBarButtonItem!
    @IBOutlet var ratingControl: RatingControl!
    
    @IBAction func dismissVC(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.tableFooterView = UIView()
        saveNewPlaceButton.isEnabled = false
        placeName.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        setupEditScreen()
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            let cameraIcon = UIImage(systemName: "camera")
            let photoIcon = UIImage(systemName: "photo")
            
            let actionSheet = UIAlertController(
                title: nil,
                message: nil,
                preferredStyle: .actionSheet)
            
            let camera = UIAlertAction(title: "Camera", style: .default) { _ in
                self.configureCamera()
            }
            camera.setValue(cameraIcon, forKey: "image")
            camera.setValue(CATextLayerAlignmentMode.left, forKey: "titleTextAlignment")
            
            let photo = UIAlertAction(title: "Photo", style: .default) { _ in
                self.configurePhotoPicker()
            }
            photo.setValue(photoIcon, forKey: "image")
            photo.setValue(CATextLayerAlignmentMode.left, forKey: "titleTextAlignment")
            
            let cancel = UIAlertAction(title: "Cancel", style: .cancel)
            
            actionSheet.addAction(camera)
            actionSheet.addAction(photo)
            actionSheet.addAction(cancel)
            present(actionSheet, animated: true)
        } else {
            view.endEditing(true)
        }
    }
    
    //MARK: - CoreData
    func savePlace() {
        let placeholder = UIImage(named: AppAssets.imagePlaceholder.rawValue)?.pngData()
        let image = placeImage.image?.pngData()
        
        if currentPlace != nil {
            currentPlace?.name = placeName.text
            currentPlace?.location = placeLocation.text
            currentPlace?.type = placeType.text
            currentPlace?.image = imageIsChanged ? image : placeholder
            currentPlace.rating = Double(ratingControl.rating)
        } else {
            let newPlace = Place(context: context)
            newPlace.name = placeName.text
            newPlace.location = placeLocation.text
            newPlace.type = placeType.text
            newPlace.image = imageIsChanged ? image : placeholder
            newPlace.rating = Double(ratingControl.rating)
        }
        
        do {
            try context.save()
        } catch {
            print("Error saving new place: \(error.localizedDescription)")
        }
    }
    
    //MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard
            let identifier = segue.identifier,
            let mapVC = segue.destination as? MapViewController
        else { return }
        mapVC.incomeSegueIdentifier = identifier
        mapVC.mapViewControllerDelegate = self
        
        if identifier == "showPlace" {
            mapVC.place = currentPlace
        }
    }
    
    private func setupEditScreen() {
        if currentPlace != nil {
            setupNavigationBar()
            imageIsChanged = true
            
            guard let data = currentPlace?.image, let image = UIImage(data: data) else { return }
            placeImage.image = image
            placeImage.contentMode = .scaleAspectFill
            placeName.text = currentPlace?.name
            placeLocation.text = currentPlace?.location
            placeType.text = currentPlace?.type
            ratingControl.rating = Int(currentPlace.rating)
        }
    }
  
    private func setupNavigationBar() {
        if let topItem = navigationController?.navigationBar.topItem {
            topItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        }
        navigationItem.leftBarButtonItem = nil
        title = currentPlace?.name
        saveNewPlaceButton.isEnabled = true
    }
    
}


//MARK: - TextFieldDelegate

extension NewPlaceViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason) {
        view.endEditing(true)
    }
    
    @objc private func textFieldChanged() {
        if placeName.text?.isEmpty == false {
            saveNewPlaceButton.isEnabled = true
        } else {
            saveNewPlaceButton.isEnabled = false
        }
    }
}

//MARK: - PHPickerViewControllerDelegate

extension NewPlaceViewController: PHPickerViewControllerDelegate {
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        if let itemProvider = results.first?.itemProvider {
            if itemProvider.canLoadObject(ofClass: UIImage.self) {
                itemProvider.loadObject(ofClass: UIImage.self) { image, error in
                    if let error {
                        print(error)
                    }
                    if let selectedImage = image as? UIImage {
                        Task { @MainActor in
                            self.placeImage.image = selectedImage
                            self.placeImage.contentMode = .scaleAspectFill
                            self.imageIsChanged = true
                        }
                    }
                }
            }
        }
    }
    
    func configurePhotoPicker() {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images

        let imagePickerVC = PHPickerViewController(configuration: config)
        
        imagePickerVC.delegate = self
        present(imagePickerVC, animated: true)
    }
    
}

//MARK: - UIImagePickerControllerDelegate

extension NewPlaceViewController: UIImagePickerControllerDelegate {
    
    func configureCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let imagePicker = UIImagePickerController()
            imagePicker.delegate = self
            imagePicker.allowsEditing = true
            imagePicker.sourceType = .camera
            present(imagePicker, animated: true)
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        placeImage.image = info[.editedImage] as? UIImage
        placeImage.contentMode = .scaleAspectFill
        placeImage.clipsToBounds = true
        dismiss(animated: true)
    }
}

extension NewPlaceViewController: MapViewControllerDelegate {
    func getAddress(_ address: String?) {
        placeLocation.text = address
    }
    
}
