# Datasets

This folder holds the IMS Bearing Data Center datasets.
Raw data is excluded from the repo due to file size (see `.gitignore`).

## Setup

1. Download the IMS Bearing dataset (e.g. from the NASA Prognostics Data Repository).
2. Place the test folders under this directory using these exact names:

```
datasets/
    1st_test/
    2nd_test/
    4th_test/
```

3. Folder names must exactly match `TestDropDown.Items` in `BearingApp.m`
   and the `selectedDataset` variable in `Main_Step1.m`.

Once this is done, `app/BearingApp.m`, `training/Main_Step1.m`, and
`legacy/Live_Simulation_v4.m` will find this folder automatically —
no path changes are needed.
