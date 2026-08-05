\# MATLAB-Based End-to-End Predictive Maintenance \& LSTM RUL Estimation Platform



You can open this project on MATLAB Online.\[!\[Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=ulaskubatgnc/BearingTest)



This repository contains an autonomous, end-to-end predictive maintenance platform developed in MATLAB. The system processes raw bearing vibration data, extracts multi-domain features, applies health indicator fusion, and predicts the \*\*Remaining Useful Life (RUL)\*\* using a Deep Long Short-Term Memory (LSTM) neural network.





\---



\## 🚀 Key Features \& Pipeline Architecture



1\. \*\*Autonomous Sensor Column Detection:\*\* Automatically scans IMS bearing datasets, filters out dead or uninformative channels using statistical kurtosis scores, and selects the optimal fault-bearing column.

2\. \*\*Advanced Feature Extraction:\*\* Computes multi-domain time-series metrics from raw vibration signals:

&#x20;  - RMS (Root Mean Square)

&#x20;  - Kurtosis

&#x20;  - Crest Factor

&#x20;  - Skewness

3\. \*\*Health Indicator (HI) Fusion:\*\* Generates a smooth, normalized degradation trajectory representing machine health over time.

4\. \*\*Sliding Window Data Preparation:\*\* Converts time-series health indicators into fixed-size overlapping windows (FIFO structure) for deep learning consumption.

5\. \*\*Optimized LSTM Regression Network:\*\*

&#x20;  - \*\*Target Normalization:\*\* Scales RUL targets between 0 and 1 to prevent regression collapse.

&#x20;  - \*\*Validation Split:\*\* Allocates a validation subset (15%) to monitor live training progress.

&#x20;  - \*\*Learning Rate Decay (Piecewise):\*\* Smooths out validation loss oscillations by dynamically reducing learning rates.



\---



\## 📂 Repository Structure



\- `Main.m`: The central execution script managing dataset selection (`1st\_test`, `2nd\_test`) and orchestrating the entire pipeline.

\- `extractFeaturesAdvanced.m`: Autonomous data reader, feature extractor, and health indicator fusion engine.

\- `prepareLSTMData.m`: Sliding window matrix generator for time-series modeling.

\- `trainAndPredictLSTM.m`: Advanced LSTM network designer featuring target normalization, validation tracking, learning rate decay, and regression training.



\---



\## 🛠️ Getting Started \& Prerequisites



\- \*\*Software:\*\* MATLAB (with Deep Learning Toolbox installed).

\- \*\*Dataset:\*\* IMS Bearing Data Center datasets (`1st\_test`, `2nd\_test`, etc.). \*(Note: Raw datasets are excluded from this repository due to large file sizes).\*



\### How to Run:

1\. Clone the repository and set your MATLAB Current Folder to the project directory.

2\. Download the IMS Bearing dataset and update the `datasetPath` variable inside `Main.m` to point to your local dataset directory.

3\. Run `Main.m` to execute the full pipeline, monitor live training progress, and output the live RUL prediction.



\---



\## 📊 Sample Output

Upon execution, the platform outputs an autonomous column detection log, visualizes the real-time deep learning training progress (RMSE/Loss curves), and prints the predicted remaining useful life in discrete operational steps.

