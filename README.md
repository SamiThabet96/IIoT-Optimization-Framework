# IIoT Optimization Framework for Smart Manufacturing

MATLAB simulation framework for IIoT-enabled manufacturing optimization with OEE analysis and sensitivity testing.

## Results

| Metric | Baseline | AMI-Enabled | Improvement |
|--------|----------|-------------|-------------|
| Throughput (units/h) | 835.6 | 947.3 | +13.4% |
| Energy (kWh/unit) | 1.182 | 1.128 | +4.6% |
| Quality Rate | 94.46% | 95.47% | +1.02 p.p. |
| OEE | 77.39% | 86.79% | +9.40 p.p. |
| Energy Efficiency | 707.0 | 839.9 | +18.8% |

## Files

- Main.m - Run simulation
- initializeParameters.m - Set parameters
- runBaseline.m - Static simulation
- runOptimized.m - AMI-enabled simulation
- calculateKpis.m - Calculate KPIs
- runSensitivityAnalysis.m - Sensitivity tests
- generateResultsFigures.m - Create figures

## Run

Run the main script in MATLAB:

    Main
