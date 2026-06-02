# SilentAuth Mouse Dynamics Authentication

A behavioral biometric authentication system that leverages mouse dynamics for continuous user verification. SilentAuth analyzes cursor movements, click timing, and interaction patterns to create unique user profiles without requiring explicit authentication actions.

## Project Overview

Traditional authentication methods like passwords and PINs are vulnerable to theft, sharing, and social engineering. SilentAuth addresses these limitations by implementing a passive authentication layer based on how users naturally interact with their mouse.

**Key Features:**

- **Continuous Authentication**: Monitors user behavior throughout the session
- **Non-intrusive**: Works silently in the background without user interaction
- **Multi-feature Analysis**: Tracks movement speed, acceleration, click patterns, and more

## Data Card

**Dataset:** Balabit Mouse Dynamics Challenge  
**Source:** https://github.com/balabit/Mouse-Dynamics-Challenge  
**Primary File Used:** `global_training_dataset.csv`

> **Note:** Raw data files are excluded from version control to comply with Git best practices for large datasets. See [`data/README.md`](data/README.md) for download and setup instructions.

---

### File Characteristics

| Property | Value |
|---|---|
| Format | CSV |
| Compression | None |
| Delimiter | Comma (`,`) |
| Header | Present |
| Number of Columns | 7 |
| Estimated Rows | ~2.2 million records (verified via `wc -l`) |
| File Size | 109M (not suitable for manual editing) |

---

### Dataset Description

The dataset contains mouse interaction events captured during user sessions. Each row represents a single mouse event, including timestamp information, mouse coordinates, button state, and an associated user identifier.

Key attributes:

- Continuous timestamp streams
- Cursor coordinates (x, y)
- Mouse interaction states (`Move`, `Pressed`, `Released`)
- User session identifiers

---

### Initial Quality Observations

Based on streaming inspection using `head`, `tail`, and `grep`:

- [+] Header row is present and consistent.
- [+] Column structure appears uniform across beginning and end of file.
- [+] No empty lines detected (`grep "^$"` returned no results).
- [+] Records appear chronologically ordered within user sessions.
- [+] Mouse states include expected values such as `Move`, `Pressed`, and `Released`.
- [!] Repeated timestamps occur in consecutive rows, likely due to high-frequency event sampling.
- [!] Floating-point timestamps show varying precision levels.

These observations indicate a structurally consistent dataset suitable for stream-based processing and shell pipeline analysis.

---

## Team

- **Ayush Mahajan** ayush.mahajan@sjsu.edu
- **Zohreh Ashtarilarki** zohreh.ashtarilarki@sjsu.edu
- **Duy Do** duy.t.do@sjsu.edu
- **Anthony Shmidt** anthony.shmidt@sjsu.edu
- **Minh Tran** minh.tran04@sjsu.edu


