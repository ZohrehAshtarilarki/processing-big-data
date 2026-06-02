# Dataset Setup

This directory contains the mouse dynamics data used for training and evaluating the SilentAuth authentication system.

## Dataset Information

**Dataset:** Balabit Mouse Dynamics Challenge  
**Source:** https://github.com/balabit/Mouse-Dynamics-Challenge    
**Purpose:** Behavioral biometric research using mouse movement patterns

## Directory Structure

After setup, your `data/` directory should look like this:

```
data/
├── raw/                          # Raw dataset (NOT in version control)
│   ├── training_files/          # Training session data
│   ├── test_files/              # Test session data
│   └── public_labels.csv        # User labels for sessions
└── README.md                    # This file
```

## Download Instructions

### Step 1: Navigate to Project Root

Ensure you're in the SilentAuth project root directory:

```bash
cd /path/to/SilentAuth
```

### Step 2: Clone the Dataset

Run the following command to download the dataset directly into the `data/raw/` directory:

```bash
git clone https://github.com/balabit/Mouse-Dynamics-Challenge.git data/raw
```

This will download all necessary files including:
- `training_files/` – Mouse interaction data for model training
- `test_files/` – Held-out test data for evaluation
- `public_labels.csv` – Ground truth user labels

### Step 3: Verify Download

Check that the data was downloaded successfully:

```bash
ls data/raw/
```

You should see the three items listed above.

## ⚠️ Important: Version Control Rules

**DO NOT commit raw data files to Git.**

The `data/raw/` directory is excluded from version control via `.gitignore`. This is critical for several reasons:

- **Repository size**: Large datasets bloat the Git history
- **License compliance**: The dataset may have restrictions on redistribution
- **Best practices**: Data should be downloaded by each contributor independently

## Dataset Details

The Balabit Mouse Dynamics Challenge dataset contains:

- **Users**: 10 distinct users
- **Sessions**: Multiple sessions per user
- **Features per record**:
  - Client timestamp (milliseconds)
  - X coordinate
  - Y coordinate
  - Button state (pressed/released)
  - Mouse state (move/drag/scroll)

### File Format

Session files are in CSV format with the following structure:

```
client timestamp,x,y,button,state
1234567890,512,384,NoButton,Move
1234567891,513,385,NoButton,Move
1234567892,514,386,Left,Pressed
...
````
