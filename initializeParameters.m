function params = initializeParameters()
% ========================================================================
%  INITIALIZE SIMULATION PARAMETERS
%  ========================================================================
%  This function defines all system parameters for the IIoT-enabled
%  manufacturing simulation, including:
%    - Manufacturing (throughput, capacity)
%    - Energy consumption
%    - Quality metrics
%    - Maintenance (MTBF, MTTR)
%    - IIoT characteristics (sensors, latency, data quality)
%    - Optimization settings
%    - Simulation time horizon
% ========================================================================

fprintf('   Initializing parameters...\n');

%% ------------------------------------------------------------------------
%  MANUFACTURING PARAMETERS
%  ------------------------------------------------------------------------
params.manufacturing.lines = 5;
params.manufacturing.machinesPerLine = 6;
params.manufacturing.baselineThroughput = 850;   % [units/hour]
params.manufacturing.maxThroughput = 1000;       % [units/hour]
params.manufacturing.minThroughput = 700;        % [units/hour]
params.manufacturing.setupTime = 0.25;           % [hours]

%% ------------------------------------------------------------------------
%  ENERGY PARAMETERS
%  ------------------------------------------------------------------------
params.energy.baselineConsumption = 1.20;        % [kWh/unit]
params.energy.minConsumption = 1.0;              % [kWh/unit]
params.energy.maxConsumption = 1.5;              % [kWh/unit]
params.energy.variation = 0.15;

%% ------------------------------------------------------------------------
%  QUALITY PARAMETERS
%  ------------------------------------------------------------------------
params.quality.baselineRate = 0.945;             % [0-1]
params.quality.minRate = 0.90;                   % [0-1]
params.quality.maxRate = 0.99;                   % [0-1]
params.quality.variation = 0.03;

%% ------------------------------------------------------------------------
%  MAINTENANCE PARAMETERS
%  ------------------------------------------------------------------------
params.maintenance.mtbfMean = 120;               % Mean time between failures [hours]
params.maintenance.mtbfStd = 24;                 % Standard deviation [hours]
params.maintenance.mttrMean = 4;                 % Mean time to repair [hours]
params.maintenance.mttrStd = 1;                  % Standard deviation [hours]
params.maintenance.preventiveInterval = 168;     % Weekly preventive maintenance [hours]

%% ------------------------------------------------------------------------
%  IIoT PARAMETERS
%  ------------------------------------------------------------------------
params.iiot.sensorsPerMachine = 8;               % Number of sensors per machine
params.iiot.samplingFrequency = 10;              % [Hz]
params.iiot.communicationDelayMean = 2.0;        % [seconds]
params.iiot.dataLossRate = 0.02;                 % 2% data loss probability
params.iiot.dataQualityBase = 0.95;              % Baseline data quality

%% ------------------------------------------------------------------------
%  OPTIMIZATION PARAMETERS
%  ------------------------------------------------------------------------
params.optimization.horizon = 24;                % [hours]
params.optimization.interval = 1;                % [hours]

%% ------------------------------------------------------------------------
%  SIMULATION TIME
%  ------------------------------------------------------------------------
params.simulation.days = 30;                     % Simulation duration [days]
params.simulation.totalHours = params.simulation.days * 24;  % [hours]
params.simulation.timeStep = 1;                  % [hours]

%% ------------------------------------------------------------------------
%  RANDOM SEED (for reproducibility)
%  ------------------------------------------------------------------------
params.randomSeed = 42;
rng(params.randomSeed, 'twister');

fprintf('   Parameters initialized successfully.\n');

end