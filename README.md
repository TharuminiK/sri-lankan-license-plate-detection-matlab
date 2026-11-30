# License Plate Detection in MATLAB

An iterative MATLAB image processing and computer vision pipeline for detecting vehicle license plates across varying lighting conditions, background contrast levels, and single-line or two-line layouts.

## Pipeline Overview

Based on the progressive stages in the project pipeline (`pipe line.txt`, `main.m`, and `img2correcting.m`), candidate plate regions are extracted and ranked using morphological contrast enhancement, automatic thresholding, character merging, and geometric/positional scoring[cite: 38, 40, 42, 47]:

1. **Grayscale Conversion & Contrast Enhancement:** Converts RGB frames to grayscale (`rgb2gray`), optionally applies local contrast enhancement (`adapthisteq`), and extracts dark character/border features against bright backgrounds using **Black-hat morphological filtering** (`imbothat`) with rectangular structuring elements (`[9 9]` or `[15 15]`)[cite: 31, 32, 42].
2. **Thresholding:** Converts the enhanced image into a binary mask using **Otsu's method** (`graythresh` + `imbinarize`), selected over manual or adaptive thresholding for consistency across varying illumination[cite: 50].
3. **Morphological Refinement & Character Merging:** Applies horizontal dilation (`imdilate`), morphological closing (`imclose`), small-object removal (`bwareaopen`, e.g., minimum area of `500` pixels), hole filling (`imfill`), and character-grouping operations (such as closing with `[5 35]` or horizontal line dilation/erosion with a `30`-pixel kernel) to group characters and plate regions into candidate blobs[cite: 38, 40, 42].
4. **Connected Component Analysis & Scoring:** Extracts `regionprops` (`Area`, `BoundingBox`, `Extent`, `Solidity`, `Eccentricity`) and ranks candidate blobs using aspect ratio alignment, area/size criteria, shape descriptors, and proximity to the image center:
   * **Multi-morphology evaluation (`main.m`):** Compares *Weak*, *Medium*, and *Strong* morphological chains, applies bounding-box expansion for narrow detections or cropping for oversized detections, and selects the highest-scoring candidate[cite: 42].
   * **Aspect-ratio group classification (`img2correcting.m`):** Categorizes candidate blobs into aspect-ratio groups (compact/two-line ratios around `1.7`, medium ratios around `3.5`, and wide ratios around `7.0`) and computes a weighted composite score before drawing the final bounding box[cite: 40].

## Repository Structure

'''text
.
├── README.md
├── main.m                     # Multi-morphology candidate evaluation & bounding-box refinement
├── img2correcting.m           # Aspect-ratio group filtering & weighted blob scoring
├── pipe line.txt              # High-level pipeline stages reference
└── experiments/               # Standalone exploration & parameter-tuning scripts
    ├── filtering.m            # Comparison of CLAHE, histogram equalization, Gaussian, median, top-hat & black-hat
    ├── comparing.m            # Side-by-side comparison of Black-hat alone vs. CLAHE + Black-hat
    ├── Threshold.m            # Comparison of Otsu, adaptive, and manual thresholding
    ├── Morphology_dialation.m # Dilation structuring element sweep
    ├── Morphology_closing.m   # Closing structuring element comparison (e.g., [2 5] chosen)
    ├── Morphology_MinObjSize.m# Minimum blob area (bwareaopen) comparison (e.g., 500 chosen)
    ├── region_properties.m    # Connected component bounding-box & property inspection
    └── DatasCharacteristics.m # Batch dataset statistics & top-blob inspection
'''[cite: 31, 32, 36, 38, 40, 42, 43, 44, 46, 47, 48, 50]

## Requirements & How to Run

* **Software:** MATLAB with the **Image Processing Toolbox** (`rgb2gray`, `adapthisteq`, `imbothat`, `strel`, `graythresh`, `imbinarize`, `imdilate`, `imclose`, `imerode`, `imfill`, `bwareaopen`, `regionprops`)[cite: 31, 42, 50].
* **Test Images:** Create a local folder named `Dataset - Copy` (or update the `imageFolder` variable at the top of each script) and place `.jpg` test images inside it.

1. Place your `.jpg` test images in the configured `imageFolder` directory[cite: 31, 40, 42].
2. Open `main.m` or `img2correcting.m` in MATLAB and set `imageNumber` to the target image index[cite: 40, 42].
3. Run the script to view intermediate binary masks, candidate blob metrics, and the final bounding-box overlay[cite: 40, 42].

## Notes & Privacy

* **Dataset privacy:** Raw vehicle license plate images are excluded from this repository to protect vehicle/owner privacy; test locally with your own images or an appropriately licensed dataset.
* **Experimental scripts:** Scripts in `experiments/` were used during parameter tuning and may contain hardcoded test indices (`imageNumber`) or exploratory print statements[cite: 31, 32, 42, 43, 44, 46, 48, 50].

## Future Improvements

* **Machine Learning Candidate Classification:** Extract `regionprops` features (`Area`, aspect ratio, `Extent`, `Solidity`, `Eccentricity`) and local contrast/edge features from candidate blobs to train a classical ML classifier (e.g., Random Forest or SVM) instead of relying solely on fixed heuristic weights.
* **Deep Learning Plate Localization & OCR:** Benchmark or transition the localization stage to an object detection model (such as YOLO) and add an Optical Character Recognition (OCR) stage to recognize characters on both single-line and two-line plates.
* **Perspective & Illumination Robustness:** Add skew/perspective correction and test across wider lighting conditions, camera angles, and non-centered vehicle positions without relying on center-proximity bias.
* **Quantitative Benchmarking:** Introduce a structured train/test split and report Precision, Recall, F1-score, and Intersection over Union (IoU) alongside visual bounding-box checks.
* **Codebase Refactoring:** Fix minor structuring-element/empty-`stats` edge cases, remove hardcoded test indices, and parameterize dataset paths so scripts can run cleanly in batch mode.
