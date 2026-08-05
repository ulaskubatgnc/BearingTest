### Project Performance Report (v2.0 - Baseline Version)

**1. Executive Summary**
This version (v2.0) represents the Proof of Concept (PoC) phase of a Univariate LSTM neural network developed for Remaining Useful Life (RUL) prediction using bearing vibration data. The model has successfully passed the fundamental smoothing and target normalization stages, yielding consistent and stable results on progressively degrading datasets.

**2. Data Preparation and Testing Methodology**
*   **Normalization:** Input sliding windows and target RUL values were scaled to the 0-1 range using the Min-Max normalization method to prevent gradient explosion and optimize learning.
*   **Data Splitting:** To prevent chronological data leakage, the training (85%) and validation (15%) windows were shuffled and separated randomly using `randperm`, ensuring the model is evaluated across all degradation phases.
*   **Noise Filtering:** To overcome algorithmic bottlenecks in highly noisy datasets (e.g., `4th_test`), a conditional monotonic smoothing filter (`cummin`) was applied to extract the underlying degradation trend.

**3. v2.0 Performance Metrics (Baseline)**
The current univariate architecture yielded the following results across three datasets with varying degradation profiles and data sparsity:

| Dataset | Degradation Characteristic | Architecture | Validation RMSE | Estimated RUL (Steps) |
| :--- | :--- | :--- | :--- | :--- |
| **1st_test** | Stable / Low Noise (2106 windows) | Univariate LSTM | **0.091** (~9.1% Error) | 164.9 |
| **2nd_test** | Moderate / Sparse Data (934 windows) | Univariate LSTM | **0.157** (~15.7% Error) | 19.2 |
| **4th_test** | Aggressive / High Noise (6274 windows) | Univariate LSTM | **0.270** (~27.0% Error)| 1755.0 |

**4. Current Limitations & Bottlenecks**
*   **Capacity Stagnation (Flatlining):** The learning curve flattens completely around the 5th-10th epochs, indicating no further feature extraction. The current hidden layer capacity (64 neurons) has reached its absolute limit for 1D input data.
*   **Data Sparsity Issues:** As seen in the `2nd_test`, extremely limited window sizes (under 1000) cause initial training instability.
*   **Dimensional Data Loss:** Reducing the rich characteristics of the vibration signal (RMS, Kurtosis, Peak, Skewness) into a single scalar "Health Indicator (HI)" severely limits the model's ability to capture complex machine dynamics and distinguish specific physical fault types.

**5. v3.0 Roadmap and Planned Architectures**
To increase the system's industrial robustness and permanently reduce prediction error margins below the 10% threshold across all conditions, the following upgrades will be implemented in v3.0:
1.  **Transition to Multivariate LSTM:** The multi-dimensional time-series matrices containing raw statistical features will be directly fed into the network, bypassing the single-variable limitation.
2.  **Increasing Network Depth:** The hidden state dimensionality will be increased, and `Dropout` layers will be introduced to prevent overfitting on complex features.
3.  **Cross-Validation & Transferability:** The model's generalization and "Transfer Learning" capabilities will be rigorously tested by training on one dataset and validating on a completely unseen test rig.
