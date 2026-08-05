# MATLAB-Based End-to-End Predictive Maintenance & LSTM RUL Estimation Platform

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=ulaskubatgnc/BearingTest)

This repository contains an autonomous, end-to-end predictive maintenance platform developed in MATLAB. The system processes raw bearing vibration data, extracts multi-domain features, applies health indicator fusion, and predicts the **Remaining Useful Life (RUL)** using a Deep Long Short-Term Memory (LSTM) neural network.

---

## 🚀 Key Features & Pipeline Architecture

1. **Autonomous Sensor Column Detection:** Automatically scans IMS bearing datasets, filters out dead or uninformative channels using statistical kurtosis scores, and selects the optimal fault-bearing column.
2. **Advanced Feature Extraction:** Computes multi-domain time-series metrics from raw vibration signals:
   - RMS (Root Mean Square)
   - Kurtosis
   - Crest Factor
   - Skewness
3. **Health Indicator (HI) Fusion:** Generates a smooth, normalized degradation trajectory representing machine health over time.
4. **Sliding Window Data Preparation:** Converts time-series health indicators into fixed-size overlapping windows (FIFO structure) for deep learning consumption.
5. **Optimized LSTM Regression Network:**
   - **Target Normalization:** Scales RUL targets between 0 and 1 to prevent regression collapse.
   - **Validation Split:** Allocates a validation subset (15%) to monitor live training progress.
   - **Learning Rate Decay (Piecewise):** Smooths out validation loss oscillations by dynamically reducing learning rates.

---

## 📂 Repository Structure

- `Main_Step1.m`: The central execution script managing dataset selection and orchestrating the entire pipeline.
- `extractFeaturesAdvanced.m`: Autonomous data reader, feature extractor, and health indicator fusion engine.
- `prepareLSTMData.m`: Sliding window matrix generator for time-series modeling.
- `trainAndPredictLSTM.m`: Advanced LSTM network designer featuring target normalization, validation tracking, learning rate decay, and regression training.

---

## 📊 Dataset Reference & Download

Due to large file sizes, raw vibration datasets are **excluded** from this repository. To run this project locally, you can download the benchmark **IMS Bearing Data** from the official source:

- **Source:** NASA Prognostics Data Repository / IMS Bearing Data Center
- **Download Link:** [NASA IMS Bearing Dataset](https://ti.arc.nasa.gov/tech/dash/groups/pcoe/prognostic-data-repository/) *(Choose any subsets from IMS `1st_test`,`2nd_test`,`4th_test`).*

---

## 🛠️ Getting Started & Prerequisites

- **Software:** MATLAB (with Deep Learning Toolbox installed).

### How to Run:
1. Clone the repository and set your MATLAB Current Folder to the project directory.
2. Download the IMS Bearing dataset and place it locally, then update the dataset path variable inside `Main_Step1.m` to point to your local directory.
3. Run `Main_Step1.m` to execute the full pipeline, monitor live training progress, and output the live RUL prediction.
