# MATLAB-Based End-to-End Predictive Maintenance & LSTM RUL Estimation Platform

You can open this project on MATLAB Online. [![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=ulaskubatgnc/BearingTest)

This repository contains an autonomous, end-to-end predictive maintenance platform developed in MATLAB. The system processes raw bearing vibration data, extracts multi-domain features, applies health indicator fusion, and predicts the **Remaining Useful Life (RUL)** using a Deep Long Short-Term Memory (LSTM) neural network. It includes both an offline training pipeline and an interactive live-inference desktop App.

---

## 🚀 Key Features & Pipeline Architecture

1. **Autonomous Sensor Column Detection:** Automatically scans IMS bearing datasets, filters out dead or uninformative channels using statistical kurtosis scores, and selects the optimal fault-bearing column.
2. **Advanced Feature Extraction:** Computes multi-domain time-series metrics from raw vibration signals:
   - RMS (Root Mean Square)
   - Kurtosis
   - Crest Factor
   - Skewness
3. **Health Indicator (HI) Fusion:** Generates a smooth, normalized degradation trajectory representing machine health over time (via PCA fusion of the four features above).
4. **Sliding Window Data Preparation:** Converts multivariate feature time-series into fixed-size overlapping windows for deep learning consumption.
5. **Optimized Multivariate LSTM Regression Network:**
   - **Target Normalization:** Scales RUL targets between 0 and 1 to prevent regression collapse.
   - **Validation Split:** Allocates a validation subset (15%) to monitor live training progress.
   - **Learning Rate Decay (Piecewise):** Smooths out validation loss oscillations by dynamically reducing learning rates.
6. **Interactive Live-Inference App (`BearingApp`):** A MATLAB App that loads the trained model and streams RUL predictions over a selected test dataset in real time, with live sensor and RUL charts.

---

## 📂 Repository Structure

```
repo-root/
├── app/                        Live inference App (run this to use the trained model)
│   ├── BearingApp.m            Main App: dataset selector, live sensor + RUL plots
│   ├── extractFeaturesAdvanced.m
│   └── PdM_Deployment_v3.mat   Pre-trained model + normalization coefficients
├── training/                   Offline training pipeline (produces PdM_Deployment_v3.mat)
│   ├── Main_Step1.m            Entry point: orchestrates the full training pipeline
│   ├── prepareLSTMDataMultivariate.m
│   └── trainAndPredictLSTM.m
├── legacy/                     Superseded / standalone scripts, kept for reference
│   ├── prepareLSTMData.m       Univariate windowing (superseded by Multivariate version)
│   └── Live_Simulation_v4.m    Console-based inference loop (App covers this with a GUI)
├── datasets/                   IMS Bearing data goes here (not tracked by git)
├── resolveDatasetPath.m        Shared helper: resolves dataset paths relative to repo root
├── startup.m                   Auto-adds all subfolders to the MATLAB path
└── README.md
```

---

## 🛠️ Getting Started & Prerequisites

- **Software:** MATLAB (with Deep Learning Toolbox installed).
- **Dataset:** IMS Bearing Data Center datasets (`1st_test`, `2nd_test`, `4th_test`). *(Raw datasets are excluded from this repository due to file size — see `datasets/README.md`.)*

### How to Run

1. Clone the repository.
2. Download the IMS Bearing dataset and place the test folders under `datasets/` as described in `datasets/README.md`, e.g.:
   ```
   datasets/1st_test/
   datasets/2nd_test/
   datasets/4th_test/
   ```
3. Open MATLAB and set the **Current Folder** to the repo root. `startup.m` runs automatically and adds `app/`, `training/`, and `legacy/` to the MATLAB path.
4. **To use the live App** (recommended — uses the already-trained model):
   ```matlab
   app = BearingApp;
   ```
   Pick a dataset from the dropdown and press "Başlat" to start streaming RUL predictions.
5. **To retrain the model from scratch:**
   ```matlab
   run('training/Main_Step1.m')
   ```
   This regenerates `app/PdM_Deployment_v3.mat`.

No paths need to be edited manually — `resolveDatasetPath.m` locates the `datasets/` folder relative to the repo root automatically, regardless of where the repo is cloned.

---

## 📊 Sample Output

Upon running the training pipeline, the platform outputs an autonomous column detection log, visualizes the real-time deep learning training progress (RMSE/Loss curves), and prints the predicted remaining useful life in discrete operational steps. The `BearingApp` provides the same predictions live, with real-time sensor and RUL charts.
