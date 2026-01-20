# Hierarchical Parameter Identification in Models of Respiratory Mechanics

**Course:** Simulationtechnik (Group 2)

**University:** Hochschule Furtwangen University (HFU)

**Semester:** Winter Semester 2024-25

**Authors:** Leandro Llontop, Reza Tehranian, Behrouz Agahi, Sobhan Rajabi

## 📌 Project Overview

This project focuses on the parameter identification of the **Viscoelastic Model (VEM)** of the human respiratory system. The goal is to compare the robustness and accuracy of two different identification methods:

1. **Direct Approach (DA):** Identifying all VEM parameters simultaneously using non-linear optimization with random initial guesses.
2. **Hierarchical Approach (HA):** A multi-step process that first estimates parameters using a simpler First Order Model (FOM) via linear regression to provide accurate initial guesses for the final VEM optimization.

The project demonstrates that the Hierarchical Approach significantly improves the "Hit Rate" (successful parameter identification) compared to the Direct Approach, especially when initial guesses are not close to the true values.

---

## 📂 Repository Structure

### 📄 Core Reports

* `Simulationtechnik, Group 2 Report.pdf`: The detailed project report covering the theoretical background, mathematical derivations (FOM and VEM), methodology, and final results.

### ⚙️ Main MATLAB Scripts

* **`modelVEM.m`**: Defines the Ordinary Differential Equations (ODEs) for the Viscoelastic Model. It models the pressure response () based on input flow and system parameters.
* **`DA_forN.m`**: Implements the **Direct Approach**. It runs a loop of  trials, generating random initial parameters within a defined range () and attempting to minimize the objective function using `fminsearch`.
* **`HA_forN.m`**: Implements the **Hierarchical Approach**. It performs linear regression to find Resistance () and Compliance () from the FOM, estimates the time constant (), and uses these to seed the VEM optimization.
* **`generate_fig3.m`**: A utility script used to load optimization results from `.mat` files and generate comparison plots (e.g., Hit Rate vs. parameter deviation range).

### 🛠 Helper Functions & Utilities

* **`simulate_pressure.m`**: Calculates the airway pressure () by solving the VEM ODEs using `ode45`. Used inside the objective function for optimization.
* **`rand_rangeDA.m` / `rand_rangeHA.m**`: Functions to generate randomized initial parameter guesses within a specific percentage range of the true values.
* **`timeout_stop.m`**: An output function for the optimization solver to handle timeouts and stop infinite loops during `fminsearch`.

### 💾 Data

* **`datasets/`**: Directory containing `.mat` files with simulated data (noisy pressure, flow, time) and optimization results (`optimization_results_nDA_X.mat`).

---

## 🧠 Theoretical Background

The project utilizes two primary models of respiratory mechanics:

### 1. First Order Model (FOM)

A simple series arrangement of a Resistor ($$R$$) and Capacitor ($$C$$).

* **Equation:** $$p_{aw} = p_C + R\dot{V}$$
* Used in the **Hierarchical Approach** to get a rough estimate of the system's elasticity and resistance using Linear Regression.

### 2. Viscoelastic Model (VEM)

An extension of the FOM that accounts for tissue viscoelasticity.

**Parameters:**
* $$R_1$$: Airway resistance.
* $$C_1$$: Static compliance (elasticity).
* $$R_2, C_2$$: Viscoelastic tissue properties.


**Dynamics:** Modeled using a system of differential equations solved via `ode45`.

---

## 🚀 Usage Instructions

### Prerequisites

* MATLAB (with Optimization Toolbox for `fminsearch` and `parpool` for parallel computing).

### 1. Simulation Setup

The simulation assumes a constant flow of **600 mL/s** for 1.0 second, followed by an occlusion (zero-flow) phase. White noise (-26 dB) is added to the pressure signal to simulate real-world sensor data.

### 2. Running the Direct Approach

Open `DA_forN.m` to test the brute-force optimization method.

1. Set `N` (number of trials) and `nDA` (range for random initial values).
2. Run the script.
3. The script will output the **Hit Rate** (percentage of successful identifications) and save the results to `datasets/`.

### 3. Running the Hierarchical Approach

Open `HA_forN.m` to test the multi-step identification.

1. TThe script first performs Linear Regression on the flow phase ($$t \leq 1s$$) to find $$R$$ and $$C$$.
2. It then performs Log-Linear Regression on the zero-flow phase ($$t > 1s$$) to find $$\tau$$ (time constant).
3. Finally, it runs fminsearch using these derived values as the start point.
4. Run the script to observe the improved Hit Rate compared to the Direct Approach.

### 4. Visualizing Results

Run generate_fig3.m to visualize the comparative analysis. This will plot the Hit Rate against the variation in initial guess ranges ($$n_{DA}$$), demonstrating the stability of the Hierarchical Approach.

---

## 📊 Key Results

* **Direct Approach:** Performance degrades significantly as the initial guesses move further from the true values. For wide ranges of random initial guesses ($$n_{DA} > 4$$), the hit rate drops near 0%.
* **Hierarchical Approach:** Maintains a very high hit rate (near 100%) even when initial knowledge of the parameters is poor, because the linear regression steps provide a "good enough" starting point for the non-linear solver.
* **Clinical Relevance:** When applied to clinical patient data, the Hierarchical Approach yielded lower Sum of Squared Errors (SSE) and more consistent parameter estimation compared to the Direct Approach.
