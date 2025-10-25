# 3D Human Motion Capture and Animation

This project processes 3D motion capture data to create animated 3D stick figure representations. It supports processing from both CSV landmark data and BVH (Biovision Hierarchy) motion capture files.

## Features

- Process 3D landmark data from CSV files
- Load and parse BVH motion capture files
- Compute joint angles and positions
- Animate 3D stick figure models
- Visualize motion with ground plane reference
- Support for different animation modes and rendering options

## Project Structure

```
cgproject/
│
├── data/                   # Data files
│   ├── raw/               # Raw data files (CSV, BVH, videos)
│   └── processed/         # Processed data files (MAT, processed CSVs)
│
├── src/                   # Source code
│   ├── core/              # Core functionality
│   ├── visualization/     # Visualization scripts
│   └── utils/             # Utility functions
│
├── examples/              # Example scripts and usage
├── docs/                  # Documentation
└── README.md              # This file
```

## Prerequisites

- MATLAB (R2020b or later recommended)
- Required MATLAB Toolboxes:
  - Computer Vision Toolbox
  - Image Processing Toolbox
  - Statistics and Machine Learning Toolbox

## Getting Started

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd cgproject
   ```

2. Add the project folders to your MATLAB path:
   ```matlab
   addpath(genpath(pwd));
   ```

3. Run the example script:
   ```matlab
   % For basic animation from CSV data
   script;
   
   % For full pipeline with optimization
   withopt;
   ```

## File Descriptions

### Main Scripts
- `script.m` - Basic script for animating from landmark data
- `withopt.m` - Advanced pipeline with optimization and additional features

### Data Files
- `landmarks_data.csv` - Sample 3D landmark data
- `orgdance.mp4` - Sample input video
- `miniproj/salsa.bvh` - Sample BVH motion capture file

## Usage Examples

### Process Landmark Data
```matlab
% Load and process landmark data
data = readtable('landmarks_data.csv');
% ... (processing code)
```

### Animate BVH File
```matlab
% Load and animate BVH file
[bvh_struct, frame_data] = loadbvh('salsa.bvh');
% ... (animation code)
```

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- MediaPipe for the landmark detection model
- BVH file format specification
- MATLAB community for visualization tools
