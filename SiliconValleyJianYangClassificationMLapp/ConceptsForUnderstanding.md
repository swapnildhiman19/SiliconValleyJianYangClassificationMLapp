
# SiliconValleyJianYangClassificationMLapp

A playful, on-device Core ML iOS app inspired by HBO’s Silicon Valley "Hotdog/Not Hotdog" demo. Point the app at any image (camera or photo library), and it tells you whether it’s a hotdog.

---

## 1) Layman’s Explanation

- You open the app and choose a picture (take one or select from your gallery).
- The app uses built-in iPhone AI to look at the picture.
- If it thinks the picture shows a hotdog, it says "Yessss this is a HotDog"; otherwise it says "Oops!!! Not a HotDog".
- It works without internet; everything runs on your phone.

---

## 2) Technical Overview

- **Tech Stack**: Swift 5, iOS 13+, UIKit, Core ML, Vision
- **Model**: `Inceptionv3.mlmodel` (general image classifier)
- **Architecture**: Lightweight MVC
  - `Controller/ViewController.swift`: UI events, image picking, ML inference
  - `View/Base.lproj/Main.storyboard`: Declares a `ViewController` scene (not strictly used at runtime; see below)
  - `SceneDelegate.swift`: Programmatic window and root controller setup via `UINavigationController`
  - `Resources/Assets.xcassets`: App icon and `HomePageImage`
- **Behavior**:
  - Picks an image via camera or photo library
  - Converts `UIImage` → `CIImage`
  - Wraps Core ML model in `VNCoreMLModel`
  - Runs `VNCoreMLRequest` to classify
  - Reads top `VNClassificationObservation` and checks if label contains "hotdog"
  - Updates navigation title with the verdict

Note: `Info.plist` has `UISceneStoryboardFile` set to `Main`, but `SceneDelegate` programmatically creates the window and root view controller. This is fine; the programmatic setup takes effect at runtime.

---

## 3) Project Structure

```
SiliconValleyJianYangClassificationMLapp/
├─ SiliconValleyJianYangClassificationMLapp/
│  ├─ AppDelegate.swift
│  ├─ SceneDelegate.swift
│  ├─ Info.plist
│  ├─ Controller/
│  │  └─ ViewController.swift
│  ├─ View/
│  │  └─ Base.lproj/
│  │     ├─ Main.storyboard
│  │     └─ LaunchScreen.storyboard
│  └─ Resources/
│     ├─ Assets.xcassets/
│     │  └─ (App icons, HomePageImage)
│     └─ MLModel/
│        └─ Inceptionv3.mlmodel
└─ SiliconValleyJianYangClassificationMLapp.xcodeproj/
```

---

## 4) Requirements

- Xcode 13+ (recommended)
- iOS 13.0+ (physical device recommended for camera)
- Swift 5

---

## 5) Build & Run

1. Open `SiliconValleyJianYangClassificationMLapp.xcodeproj` in Xcode.
2. Choose a run destination:
   - Real device for camera testing.
   - Simulator (camera not available; can still test with Photo Library images).
3. Ensure permissions in `Info.plist`:
   - `NSCameraUsageDescription` → "We need camera to classify images"
   - `NSPhotoLibraryAddUsageDescription` → "We need photo library to access the image that user wants to classify"
   - If reading from the library crashes on some iOS versions, also add `NSPhotoLibraryUsageDescription`.
4. Build and run (Cmd+R).

---

## 6) Using the App

- Tap the camera icon in the navigation bar.
- Pick Camera or Photo Library.
- The title updates to:
  - "Yessss this is a HotDog" or
  - "Oops!!! Not a HotDog".

---

## 7) Code Snippets (Notion-ready)

### 7.1 Image Picker Configuration (ViewController)

```swift
import UIKit

class ViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    var imagePicker = UIImagePickerController()

    override func viewDidLoad() {
        super.viewDidLoad()
        imagePicker.delegate = self
        imagePicker.allowsEditing = false // keep the original image
    }
}
```

### 7.2 Presenting Camera / Photo Library Options

```swift
@objc func cameraButtonTapped() {
    let alert = UIAlertController(title: "Choose Image Source", message: nil, preferredStyle: .actionSheet)

    if UIImagePickerController.isSourceTypeAvailable(.camera) {
        alert.addAction(UIAlertAction(title: "Camera", style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            self.imagePicker.sourceType = .camera
            self.present(self.imagePicker, animated: true)
        }))
    }

    if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            self.imagePicker.sourceType = .photoLibrary
            self.present(self.imagePicker, animated: true)
        }))
    }

    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
    present(alert, animated: true)
}
```

### 7.3 Receiving the Picked Image

```swift
func imagePickerController(_ picker: UIImagePickerController,
                           didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
    if let userPickedImage = info[.originalImage] as? UIImage {
        // Update the UI image view if needed
        // imageView.image = userPickedImage

        // Convert to CIImage for Vision
        guard let ciImage = CIImage(image: userPickedImage) else {
            fatalError("Cannot convert UIImage to CIImage")
        }
        detect(ciImage)
    }
    picker.dismiss(animated: true)
}
```

### 7.4 Vision + Core ML Request (Inception v3)

```swift
import CoreML
import Vision

func detect(_ image: CIImage) {
    guard let model = try? VNCoreMLModel(
        for: Inceptionv3(configuration: MLModelConfiguration()).model
    ) else {
        fatalError("Loading CoreML model failed")
    }

    let request = VNCoreMLRequest(model: model) { request, error in
        guard let results = request.results as? [VNClassificationObservation],
              let first = results.first else {
            fatalError("Model failed to process image.")
        }

        DispatchQueue.main.async {
            if first.identifier.contains("hotdog") {
                self.title = "Yessss this is a HotDog"
            } else {
                self.title = "Oops!!! Not a HotDog"
            }
        }
    }

    let handler = VNImageRequestHandler(ciImage: image)
    do {
        try handler.perform([request])
    } catch {
        print("Vision error: \(error)")
    }
}
```

### 7.5 Programmatic App Startup (SceneDelegate)

```swift
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: windowScene)
        let root = ViewController()
        let nav = UINavigationController(rootViewController: root)
        window.rootViewController = nav
        window.makeKeyAndVisible()
        self.window = window
    }
}
```

### 7.6 Minimal Auto Layout for Fullscreen ImageView

```swift
private func constructView() {
    imageView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(imageView)

    NSLayoutConstraint.activate([
        imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
        imageView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
        imageView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
        imageView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
    ])
}
```

### 7.7 Explanations: Core ML, Vision, VNCoreMLModel (Concepts)

- Core ML: Apple’s on‑device machine learning framework. You add a `.mlmodel` file to your app; Xcode compiles it to a `.mlmodelc` bundle and generates a type-safe Swift class (here `Inceptionv3`).
- Vision: A higher-level computer vision framework that can run Core ML models on images and handle preprocessing (orientation, resizing, pixel buffer creation) and postprocessing (result objects).
- VNCoreMLModel: A Vision wrapper around a Core ML model. It allows Vision to execute the model inside a `VNCoreMLRequest`.
- VNCoreMLRequest: A Vision request that, when performed by a handler, runs the wrapped model and gives you results as `VNObservation` types (e.g., `VNClassificationObservation`).
- VNImageRequestHandler: Feeds image data into Vision. You provide `CIImage`/`CGImage`/`URL`/`Data` plus optional orientation, then call `perform([request])`.
- VNClassificationObservation: The result type for classification models. It contains `identifier` (class label) and `confidence` (Float in [0, 1]).
- MLModelConfiguration: Lets you specify options at model load time (e.g., compute units on some OS versions). Using a fresh configuration is recommended for clarity and future portability.

Key flow (conceptually): `UIImage` → `CIImage` → `VNImageRequestHandler` → `VNCoreMLRequest(VNCoreMLModel(CoreMLModel))` → `[VNClassificationObservation]`.

### 7.8 Vision Input Nuances (Orientation, Sizing, Performance)

- Orientation: If your `CIImage` might be oriented, pass `orientation:` when creating the handler: `VNImageRequestHandler(ciImage: image, orientation: .up)` or use `CGImagePropertyOrientation` derived from the `UIImage.imageOrientation`.
- Sizing/Preprocessing: Vision handles resizing to the model’s expected input shape for most image classifiers. This reduces boilerplate compared to calling Core ML directly.
- Performance: Reuse `VNCoreMLRequest` and the wrapped `VNCoreMLModel` if running multiple inferences to avoid repeated setup cost. Also consider doing work off the main thread and only dispatch UI updates to the main queue.
- Top‑K Results: The array of `VNClassificationObservation` is sorted by confidence descending; to show top‑3, just take `results.prefix(3)`.

- Cropping & Scaling: Control how Vision prepares the image for the model with `request.imageCropAndScaleOption`:
  - `.centerCrop` (good default), `.scaleFit`, `.scaleFill`.
  Example:
  ```swift
  request.imageCropAndScaleOption = .centerCrop
  ```

- Orientation mapping from `UIImage`:
  ```swift
  import ImageIO

  extension CGImagePropertyOrientation {
      init(_ uiOrientation: UIImage.Orientation) {
          switch uiOrientation {
          case .up: self = .up
          case .down: self = .down
          case .left: self = .left
          case .right: self = .right
          case .upMirrored: self = .upMirrored
          case .downMirrored: self = .downMirrored
          case .leftMirrored: self = .leftMirrored
          case .rightMirrored: self = .rightMirrored
          @unknown default: self = .up
          }
      }
  }

  let orientation = CGImagePropertyOrientation(image.imageOrientation)
  let handler = VNImageRequestHandler(ciImage: image, orientation: orientation)
  ```

Example (top‑3 with confidence):

```swift
let request = VNCoreMLRequest(model: model) { request, _ in
    guard let results = request.results as? [VNClassificationObservation] else { return }
    let top3 = results.prefix(3)
    let summary = top3.map { "\($0.identifier) (\(Int($0.confidence * 100))%)" }.joined(separator: ", ")
    DispatchQueue.main.async {
        self.title = summary
    }
}
```

### 7.9 Model Class (Generated) vs. Raw MLModel

- Generated class: `Inceptionv3` is a Swift class auto‑generated by Xcode. It knows the model’s input/output interface and helps you construct requests easily.
- Raw model: You can also load the compiled model directly via `MLModel(contentsOf:)`. With Vision, you typically use the generated class like in this app for brevity and safety.

### 7.10 Switching to a Custom Model

1) Replace `Resources/MLModel/Inceptionv3.mlmodel` with your model (e.g., `MyFoodClassifier.mlmodel`).
2) Access it by the generated class name (e.g., `MyFoodClassifier(configuration: ...)`).
3) Adjust label logic. For binary models, you may find outputs under a specific key with a probability dictionary; with Vision, you’ll still get `VNClassificationObservation` labels if it’s a classifier.

Example label check:

```swift
if first.identifier.caseInsensitiveCompare("hotdog") == .orderedSame {
    // exact label match
}
```

### 7.11 MLModelConfiguration and Compute Units

- `MLModelConfiguration` lets you specify options at load time. On supported OS versions, you can choose compute units (CPU/GPU/Neural Engine):

```swift
let config = MLModelConfiguration()
// Available on newer iOS
// config.computeUnits = .all // .cpuOnly, .cpuAndGPU, .all
let coreMLModel = try Inceptionv3(configuration: config)
let vnModel = try VNCoreMLModel(for: coreMLModel.model)
```

- Use `.all` for best performance on device (allows Neural Engine when available). If you see memory pressure, consider `.cpuAndGPU`.

---

## 8) Permissions

Add these to `Info.plist` (already present in the project):

- `NSCameraUsageDescription`: why camera access is needed
- `NSPhotoLibraryAddUsageDescription`: why photo library write/add is needed
- Optional but often required for reading: `NSPhotoLibraryUsageDescription`

Example values:

```xml
<key>NSCameraUsageDescription</key>
<string>We need camera to classify images</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>We need photo library to access the image that user wants to classify</string>
```

---

## 9) Troubleshooting

- "Photo Library access" crash on pick:
  - Add `NSPhotoLibraryUsageDescription` to `Info.plist` with a user-facing explanation.
- No camera option in sheet:
  - Simulator has no real camera; test on a device or use Photo Library.
- Model fails to load:
  - Ensure `Inceptionv3.mlmodel` is added to the target and appears under Build Phases → Copy Bundle Resources.

---

## 10) Extensibility Ideas

- Show top-3 classification labels with confidence values.
- Display confidence (e.g., 0–100%) beside the verdict.
- Persist classification history.
- Replace with a fine-tuned binary hotdog classifier for better accuracy.
- Add haptic feedback on positive detection.

---

## 11) Privacy

- All inference happens on-device with Core ML and Vision. Images are not uploaded or shared by default.

---

## 12) FAQs

- Q: Does this require internet?
  - A: No. The Core ML model runs locally.
- Q: Can I use my own model?
  - A: Yes. Replace `Inceptionv3.mlmodel` and adjust the label-checking logic.
- Q: Why programmatic startup and storyboard both present?
  - A: `SceneDelegate` sets up the window/root controller programmatically; the storyboard entry in `Info.plist` is redundant here but harmless.

---

## 13) License

Add your preferred license (e.g., MIT) here.

---

## 14) Credits

- Apple Core ML and Vision
- Inception v3 Core ML model
- Inspired by HBO’s Silicon Valley "Hotdog/Not Hotdog" demo
