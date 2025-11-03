//
//  ViewController.swift
//  SiliconValleyJianYangClassificationMLapp
//
//  Created by EasyAiWithSwapnil on 02/11/25.
//

import UIKit
import CoreML
import Vision

class ViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    var imagePicker = UIImagePickerController()
    var imageView = UIImageView(image: UIImage(named: "HomePageImage"))
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        title = "Is This Image, A HotDog ?"
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .camera,
            target: self,
            action: #selector(cameraButtonTapped)
        )
        
        imagePicker.delegate = self
        imagePicker.allowsEditing = false // Avoids giving user the functionality of cropping the originalImage
        imageView.contentMode = .scaleAspectFit  // Changed from .scaleAspectFill
        
        constructView()
    }
    
    private func constructView() {
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        
        // Activate constraints immediately here
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    @objc func cameraButtonTapped() {
        
        let alert = UIAlertController(title: "Choose Image Source", message: nil, preferredStyle: .actionSheet)
        
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            alert.addAction(UIAlertAction(title: "Camera", style: .default, handler: { [weak self] _ in // _ need to see the parameter
                guard let self = self else { return }
                self.imagePicker.sourceType = .camera
                self.present(imagePicker, animated: true)
            }))
        }
        
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
            alert.addAction(UIAlertAction(title: "Photo Library", style: .default, handler: { [weak self] _ in // _ need to see the parameter
                guard let self = self else { return }
                self.imagePicker.sourceType = .photoLibrary
                self.present(imagePicker, animated: true)
            }))
        }
        
        //Cancel option
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popoverController = alert.popoverPresentationController {
            popoverController.barButtonItem = navigationItem.rightBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    // MARK: - UIImagePickerControllerDelegate
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let userPickedImage = info[.originalImage] as? UIImage {
            imageView.image = userPickedImage
            
            // Asking ML Model for Prediction, which will take the Core Image
            
            guard let ciImage = CIImage(image: userPickedImage) else {
                fatalError("Cannot convert the UIImage picked to Core CIImage")
            }
            
            detect(ciImage)
        }
        picker.dismiss(animated: true)
    }
    
    func detect(_ image: CIImage) {
        //VNCoreMLModel is the container we will use to hold the model from our .mlmodel (in this case InceptionV3) : VNCoreMLModel comes from Vision framework which helps us with processing the images which will use CoreMLModel library
        guard let model = try? VNCoreMLModel(for: Inceptionv3(configuration: MLModelConfiguration()).model) else {
            fatalError("Loading CoreML model failed")
        }
        
        let request = VNCoreMLRequest(model: model) { request, error in
            
            guard let results =  request.results as? [VNClassificationObservation] else {
                fatalError("Model failed to process image.")
            }
            
            // the first is the one with maximum confidence
            if let firstResult = results.first {
                DispatchQueue.main.async{
                    if firstResult.identifier.contains("hotdog") {
                        self.title = "Yessss this is a HotDog"
                    } else {
                        self.title = "Oops!!! Not a HotDog"
                    }
                }
            }
        }
        
        let handler = VNImageRequestHandler(ciImage: image)
        
        do {
            try handler.perform([request])
        } catch {
            print(error)
        }
        
    }
}


/*
 Key flow (conceptually): `UIImage` → `CIImage` → `VNImageRequestHandler` → `VNCoreMLRequest(VNCoreMLModel(CoreMLModel))` → `[VNClassificationObservation]`.
 */
