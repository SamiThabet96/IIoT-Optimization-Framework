%% ========================================================================
%  IIoT OPTIMIZATION FRAMEWORK
%  ========================================================================
%  This script orchestrates the entire simulation workflow:
%    1. Initialize parameters
%    2. Run baseline simulation (static system)
%    3. Run optimized simulation (AMI-enabled system)
%    4. Run sensitivity analysis (optional)
%    5. Generate visualizations
%    6. Display results summary
%  ========================================================================

clear; close all; clc;

fprintf('\n');
fprintf('========================================\n');
fprintf('  IIoT OPTIMIZATION FRAMEWORK\n');
fprintf('========================================\n');

%% ------------------------------------------------------------------------
%  STEP 1: INITIALIZE SIMULATION PARAMETERS
%  ------------------------------------------------------------------------
fprintf('\n[1/6] Initializing parameters...\n');
params = initializeParameters();

%% ------------------------------------------------------------------------
%  STEP 2: RUN BASELINE SIMULATION (Static System)
%  ------------------------------------------------------------------------
fprintf('\n[2/6] Running baseline simulation...\n');
[baseResults, baseKpis] = runBaseline(params);

%% ------------------------------------------------------------------------
%  STEP 3: RUN OPTIMIZED SIMULATION (AMI-Enabled System)
%  ------------------------------------------------------------------------
fprintf('\n[3/6] Running optimized simulation...\n');
[optResults, optKpis] = runOptimized(params);

%% ------------------------------------------------------------------------
%  STEP 4: RUN SENSITIVITY ANALYSIS (IIoT Degradation Scenarios)
%  ------------------------------------------------------------------------
fprintf('\n[4/6] Running sensitivity analysis...\n');
try
    sensitivity = runSensitivityAnalysis(params);
catch ME
    warning('Sensitivity analysis skipped: %s', ME.message);
    sensitivity = [];
end

%% ------------------------------------------------------------------------
%  STEP 5: GENERATE FIGURES
%  ------------------------------------------------------------------------
fprintf('\n[5/6] Generating figures...\n');
generateResultsFigures(baseResults, optResults, baseKpis, optKpis, sensitivity);

%% ------------------------------------------------------------------------
%  STEP 6: DISPLAY RESULTS SUMMARY
%  ------------------------------------------------------------------------
fprintf('\n[6/6] Simulation Summary:\n');
fprintf('%s\n', repmat('-', 1, 70));

% Display table header
fprintf('%-22s %14s %14s %14s\n', 'Metric', 'Baseline', 'AMI-enabled', 'Change');
fprintf('%s\n', repmat('-', 1, 70));

% Throughput
thChange = (optKpis.avgThroughput - baseKpis.avgThroughput) / baseKpis.avgThroughput * 100;
fprintf('%-22s %14.1f %14.1f %+13.1f%%\n', 'Throughput (units/h)', ...
    baseKpis.avgThroughput, optKpis.avgThroughput, thChange);

% Energy
enChange = (baseKpis.avgEnergy - optKpis.avgEnergy) / baseKpis.avgEnergy * 100;
fprintf('%-22s %14.3f %14.3f %+13.1f%%\n', 'Energy (kWh/unit)', ...
    baseKpis.avgEnergy, optKpis.avgEnergy, enChange);

% Quality
qualChange = (optKpis.avgQuality - baseKpis.avgQuality) * 100;
fprintf('%-22s %13.2f%% %13.2f%% %+13.2f p.p.\n', 'Quality rate', ...
    baseKpis.avgQuality * 100, optKpis.avgQuality * 100, qualChange);

% OEE
oeeChange = (optKpis.oee - baseKpis.oee) * 100;
fprintf('%-22s %13.2f%% %13.2f%% %+13.2f p.p.\n', 'OEE', ...
    baseKpis.oee * 100, optKpis.oee * 100, oeeChange);

% Total Production
prodChange = (optKpis.totalProduction - baseKpis.totalProduction) / baseKpis.totalProduction * 100;
fprintf('%-22s %14.0f %14.0f %+13.1f%%\n', 'Total production', ...
    baseKpis.totalProduction, optKpis.totalProduction, prodChange);

% Energy Efficiency
effChange = (optKpis.energyEfficiency - baseKpis.energyEfficiency) / baseKpis.energyEfficiency * 100;
fprintf('%-22s %14.1f %14.1f %+13.1f%%\n', 'Energy efficiency', ...
    baseKpis.energyEfficiency, optKpis.energyEfficiency, effChange);

% Throughput CV
cvBase = baseKpis.cvThroughput * 100;
cvOpt = optKpis.cvThroughput * 100;
cvChange = (cvBase - cvOpt) / cvBase * 100;
fprintf('%-22s %13.1f%% %13.1f%% %+13.1f%%\n', 'Throughput CV', cvBase, cvOpt, cvChange);

fprintf('%s\n', repmat('-', 1, 70));

%% ------------------------------------------------------------------------
%  DISPLAY SENSITIVITY RESULTS (IF AVAILABLE)
%  ------------------------------------------------------------------------
if ~isempty(sensitivity) && isstruct(sensitivity)
    fprintf('\nSENSITIVITY ANALYSIS RESULTS:\n');
    fprintf('%s\n', repmat('-', 1, 70));
    
    if isfield(sensitivity, 'baselineImprovement')
        fprintf('Baseline throughput improvement: +%.1f%%\n', sensitivity.baselineImprovement);
    end
    
    if isfield(sensitivity, 'scenario1')
        s1 = sensitivity.scenario1;
        fprintf('  Scenario 1 (%s): +%.1f%% (reduction: %.1f p.p.)\n', s1.name, s1.improvement, s1.reduction);
    end
    
    if isfield(sensitivity, 'scenario2')
        s2 = sensitivity.scenario2;
        fprintf('  Scenario 2 (%s): +%.1f%% (reduction: %.1f p.p.)\n', s2.name, s2.improvement, s2.reduction);
    end
    
    if isfield(sensitivity, 'scenario3')
        s3 = sensitivity.scenario3;
        fprintf('  Scenario 3 (%s): +%.1f%% (reduction: %.1f p.p.)\n', s3.name, s3.improvement, s3.reduction);
    end
    
    fprintf('%s\n', repmat('-', 1, 70));
end

%% ------------------------------------------------------------------------
%  SIMULATION COMPLETE
%  ------------------------------------------------------------------------
fprintf('\n========================================\n');
fprintf('  Simulation Completed Successfully\n');
fprintf('========================================\n\n');