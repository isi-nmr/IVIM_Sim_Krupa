# IVIM MRI Simulator

MATLAB simulator that generates synthetic IVIM MRI data from a rat head phantom with glioblastoma and estimates the parameters f, D* and D.

**Requirements:** MATLAB, Optimization Toolbox

**Usage:** run `main.m` to load the phantom and tissue parameters, then `example.m` to generate data and estimate the maps. Tissue parameters are in `data/data_in/ROI_paramGBM.csv`.

**Algorithms:** `OneStep`, `TwoStep`, `TwoStepIntercept`

Author: Krištof Krupa, Brno University of Technology, in cooperation with ISI CAS
