function sensitivity = runSensitivityAnalysis(params)
% ========================================================================
%  SENSITIVITY ANALYSIS
%  ========================================================================
%  This function evaluates the robustness of the proposed framework
%  under three IIoT degradation scenarios:
%    1. 10% Data Quality Degradation
%    2. Double Communication Latency
%    3. 20% Sensor Failure
% ========================================================================

fprintf('   Running sensitivity analysis...\n');

originalSeed = params.randomSeed;

%% ------------------------------------------------------------------------
%  BASELINE SCENARIO (No degradation)
%  ------------------------------------------------------------------------
fprintf('     Baseline scenario...\n');
rng(originalSeed, 'twister');
[baseResults, baseKpis] = runBaseline(params);
[optResults, optKpis] = runOptimized(params);

baselineImprovement = (optKpis.avgThroughput - baseKpis.avgThroughput) / baseKpis.avgThroughput * 100;

%% ------------------------------------------------------------------------
%  SCENARIO 1: DATA QUALITY DEGRADATION (10% data loss)
%  ------------------------------------------------------------------------
fprintf('     Scenario 1: 10%% data quality degradation...\n');
rng(originalSeed, 'twister');
p1 = params;
p1.iiot.dataLossRate = 0.10;

[base1, kpis1] = runBaseline(p1);
[opt1, kpisOpt1] = runOptimized(p1);
improvement1 = (kpisOpt1.avgThroughput - kpis1.avgThroughput) / kpis1.avgThroughput * 100;

%% ------------------------------------------------------------------------
%  SCENARIO 2: DOUBLE COMMUNICATION LATENCY (2s ? 4s)
%  ------------------------------------------------------------------------
fprintf('     Scenario 2: Double communication latency...\n');
rng(originalSeed, 'twister');
p2 = params;
p2.iiot.communicationDelayMean = 4.0;

[base2, kpis2] = runBaseline(p2);
[opt2, kpisOpt2] = runOptimized(p2);
improvement2 = (kpisOpt2.avgThroughput - kpis2.avgThroughput) / kpis2.avgThroughput * 100;

%% ------------------------------------------------------------------------
%  SCENARIO 3: SENSOR FAILURE (20% reduction: 8 ? 6 sensors)
%  ------------------------------------------------------------------------
fprintf('     Scenario 3: 20%% sensor failure...\n');
rng(originalSeed, 'twister');
p3 = params;
p3.iiot.sensorsPerMachine = floor(0.8 * p3.iiot.sensorsPerMachine);

[base3, kpis3] = runBaseline(p3);
[opt3, kpisOpt3] = runOptimized(p3);
improvement3 = (kpisOpt3.avgThroughput - kpis3.avgThroughput) / kpis3.avgThroughput * 100;

%% ------------------------------------------------------------------------
%  STORE RESULTS
%  ------------------------------------------------------------------------
sensitivity.baselineImprovement = baselineImprovement;
sensitivity.baselineThroughput = baseKpis.avgThroughput;

sensitivity.scenario1 = struct(...
    'name', '10% Data Quality Degradation', ...
    'improvement', improvement1, ...
    'reduction', baselineImprovement - improvement1);

sensitivity.scenario2 = struct(...
    'name', 'Double Communication Latency', ...
    'improvement', improvement2, ...
    'reduction', baselineImprovement - improvement2);

sensitivity.scenario3 = struct(...
    'name', '20% Sensor Failure', ...
    'improvement', improvement3, ...
    'reduction', baselineImprovement - improvement3);

%% ------------------------------------------------------------------------
%  DISPLAY RESULTS
%  ------------------------------------------------------------------------
fprintf('\n     === Sensitivity Analysis Results ===\n');
fprintf('     Baseline: +%.1f%%\n', baselineImprovement);
fprintf('     Scenario 1: +%.1f%% (? = %.1f p.p.)\n', improvement1, sensitivity.scenario1.reduction);
fprintf('     Scenario 2: +%.1f%% (? = %.1f p.p.)\n', improvement2, sensitivity.scenario2.reduction);
fprintf('     Scenario 3: +%.1f%% (? = %.1f p.p.)\n', improvement3, sensitivity.scenario3.reduction);
fprintf('   Sensitivity analysis completed.\n');

end