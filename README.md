


https://github.com/user-attachments/assets/0c2a18f6-f088-4429-abc0-0ef740fa1ecb


# SiliconValleyJianYangClassificationMLapp

A fun Core ML iOS app inspired by HBO’s Silicon Valley hotdog/not-hotdog demo. You take a photo or pick one from your library, and the app tells you if it’s a hotdog.

- Simple: Open the app → tap the camera icon → choose Camera or Photo Library → see the result in the navigation title.
- Private: Runs entirely on-device with Apple’s Core ML and Vision frameworks.
- Ready to build and run in Xcode.

---

## What this app does (Layman Explanation)

- You point the app at any image.
- It uses a built-in AI model to “look” at the picture.
- If it sees a hotdog, it says “Yessss this is a HotDog”; otherwise it says “Oops!!! Not a HotDog”.
- No internet needed; it works on your iPhone locally.

---

## Technical Overview

- **Architecture**: Lightweight MVC
  - `Controller/ViewController.swift` hosts UI logic, image picking, and ML inference.
  - `View/Base.lproj/Main.storyboard` declares the root `ViewController` (navigation bar title gets updated with results).
  - `Resources/MLModel/Inceptionv3.mlmodel` is compiled by Xcode into a Core ML model class `Inceptionv3`.

- **Core ML + Vision flow**
  - Converts the picked `UIImage` to `CIImage`.
  - Wraps the Core ML model with `VNCoreMLModel`.
  - Executes a `VNCoreMLRequest` to classify the image.
  - Reads `VNClassificationObservation` results and checks if the top identifier contains `"hotdog"`.

- **UI/UX**
  - A single `UIImageView` fills the safe area and shows either the default image (`HomePageImage`) or the chosen one.
  - A navigation bar camera button triggers a sheet to choose Camera or Photo Library.

- **Permissions**
  - Uses camera if available.
  - Uses photo library if available.
  - Declares:
    - `NSCameraUsageDescription`
    - `NSPhotoLibraryAddUsageDescription` (for saving, if needed)
  - If you plan to only read from the library, add `NSPhotoLibraryUsageDescription` as well (see Troubleshooting).

- **iOS & Xcode**
  - Uses `SceneDelegate` and safe area constraints → target iOS 13+.
  - Storyboard-based startup (`Main.storyboard`).

---

## Project Structure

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
│     ├─ Assets.xcassets/ (App icons, HomePageImage)
│     └─ MLModel/
│        └─ Inceptionv3.mlmodel
└─ SiliconValleyJianYangClassificationMLapp.xcodeproj/
```

---

## Requirements

- Xcode 13+ (recommended) with the iOS 13+ SDK
- iOS 13.0 or later (real device recommended for camera testing)
- Swift 5

---

## Setup & Build

1. Open the project:
   - Double-click `SiliconValleyJianYangClassificationMLapp.xcodeproj`.

2. Select a run destination:
   - Prefer a real iPhone for camera testing.
   - The simulator does not provide a real camera; you can still test with Photo Library (requires adding test images to the simulator’s library).

3. Ensure permissions strings exist in `Info.plist`:
   - `NSCameraUsageDescription`: “We need camera to classify images”
   - `NSPhotoLibraryAddUsageDescription`: “We need photo library to access the image that user wants to classify”
   - If you receive a photo library permission crash when reading, add `NSPhotoLibraryUsageDescription` as well (see Troubleshooting).

4. Build & run:
   - Product → Run (Cmd+R).

---

## Using the App

- Tap the camera icon in the top-right.
- Choose:
  - Camera (if available) to take a photo, or
  - Photo Library to pick an existing photo.
- The navigation title updates:
  - “Yessss this is a HotDog” if it detects a hotdog.
  - “Oops!!! Not a HotDog” if not.

---

## How It Works (Deeper Technical Details)

- Image Input:
  - Uses `UIImagePickerController` with non-editing mode (`allowsEditing = false`) to keep the original image.
  - Converts `UIImage` → `CIImage` for Vision.

- Model Inference:
  - Loads Core ML model wrapper:
    - `let model = try? VNCoreMLModel(for: Inceptionv3(configuration: MLModelConfiguration()).model)`
  - Creates a `VNCoreMLRequest`, gets `[VNClassificationObservation]`.
  - Takes the top result (`results.first`) as the highest confidence class.
  - Checks `firstResult.identifier.contains("hotdog")`.

- Threading:
  - UI updates are dispatched on the main thread.

- Layout:
  - `UIImageView` pinned to the view’s safe area, `.scaleAspectFit` for accurate aspect display.

---

## Customization

- Swap the Model:
  - Replace `Resources/MLModel/Inceptionv3.mlmodel` with your own image classifier.
  - Update the identifier check logic in `ViewController.detect(_:)` to match your label(s).

- Change the Copy/UI:
  - Update the navigation title text for positive/negative predictions.
  - Replace `HomePageImage` in `Assets.xcassets` for a different default screen image.

- Add Confidence Display:
  - Read `firstResult.confidence` and show it in the UI (e.g., a label).

---

## Privacy

- All inference runs on-device using Core ML and Vision.
- No images are uploaded or transmitted by default.

---

## Troubleshooting

- App crashes on Photo Library access:
  - Add `NSPhotoLibraryUsageDescription` to `Info.plist`:
    - Key: `NSPhotoLibraryUsageDescription`
    - Value: “We need photo library to access the image that user wants to classify”
  - The current project contains `NSPhotoLibraryAddUsageDescription` (for saving). Reading may require `NSPhotoLibraryUsageDescription` on some iOS versions.

- No Camera option:
  - Simulator doesn’t expose a real camera. Test on a physical device, or use Photo Library in the simulator.

- Model load failure:
  - Ensure `Inceptionv3.mlmodel` is present and included in the target’s Build Phases → Copy Bundle Resources.

- Empty results / Unclear detections:
  - Try well-lit, centered images.
  - Inception v3 is a general classifier; the “hotdog” check relies on its label semantics.

---

## Known Limitations

- The “hotdog/not-hotdog” logic is string matching against the top label from Inception v3, not a dedicated binary classifier.
- No explicit UI for probability/confidence or multi-label display.

---

## Roadmap Ideas

- Display top-3 classes with confidence bars.
- Add haptic feedback on “hotdog” detection.
- Persist a history of classifications.
- Replace with a custom fine-tuned hotdog classifier.

---

## License

This project is for learning and demonstration purposes. Add your preferred license here (e.g., MIT).

---

## Credits

- Apple Core ML and Vision frameworks.
- Inception v3 Core ML model.
- Inspired by HBO’s Silicon Valley “Hotdog/Not Hotdog” demo.
```

- If you want, I can also add `NSPhotoLibraryUsageDescription` to `Info.plist` and include the README in your repo.
