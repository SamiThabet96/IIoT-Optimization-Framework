function [results, kpis] = runBaseline(params)
% ========================================================================
%  BASELINE SIMULATION (Static Manufacturing System)
%  ========================================================================
%  This function simulates a traditional manufacturing system WITHOUT
%  any IIoT-based optimization. Key characteristics:
%    - Random throughput variations (±10%)
%    - Stochastic failures based on MTBF/MTTR
%    - No time-of-day scheduling
%    - No IIoT data utilization
% ========================================================================

fprintf('   Simulating baseline system...\n');

%% ------------------------------------------------------------------------
%  INITIALIZE RESULTS STRUCTURE
%  ------------------------------------------------------------------------
totalHours = params.simulation.totalHours;

results = struct();
results.time = (1:totalHours)';
results.throughput = zeros(totalHours, 1);
results.energy = zeros(totalHours, 1);
results.quality = zeros(totalHours, 1);
results.downtime = zeros(totalHours, 1);

%% ------------------------------------------------------------------------
%  GENERATE FAILURE SCHEDULE
%  ------------------------------------------------------------------------
failureSchedule = generateFailureSchedule(params);

%% ------------------------------------------------------------------------
%  MAIN SIMULATION LOOP
%  ------------------------------------------------------------------------
for hour = 1:totalHours
    
    % Check if machine is in failure state
    if isFailureActive(failureSchedule, hour)
        % DOWNTIME STATE
        results.throughput(hour) = 0;
        results.downtime(hour) = 1;
        results.energy(hour) = params.energy.baselineConsumption * 0.3;  % Idle power
        results.quality(hour) = 0;
    else
        % NORMAL OPERATION
        % Throughput with random variation (±10%)
        throughputVariation = 0.9 + 0.2 * rand();
        results.throughput(hour) = params.manufacturing.baselineThroughput * throughputVariation;
        
        % Energy with random variation (±10%)
        energyVariation = 0.9 + 0.2 * rand();
        results.energy(hour) = params.energy.baselineConsumption * energyVariation;
        
        % Quality with random variation (bounded)
        qualityVariation = randn() * params.quality.variation;
        results.quality(hour) = max(params.quality.minRate, ...
                                   min(params.quality.maxRate, ...
                                       params.quality.baselineRate + qualityVariation));
        results.downtime(hour) = 0;
    end
end

%% ------------------------------------------------------------------------
%  CALCULATE KPIs
%  ------------------------------------------------------------------------
kpis = calculateKpis(results, params);

fprintf('   Baseline simulation completed.\n');

end

%% ========================================================================
%  HELPER FUNCTIONS
%  ========================================================================

function schedule = generateFailureSchedule(params)
% Generate stochastic failure times and durations based on MTBF/MTTR
    totalHours = params.simulation.totalHours;
    failureProb = 1 / params.maintenance.mtbfMean;
    
    failureHours = find(rand(totalHours, 1) < failureProb);
    failureDurations = ceil(normrnd(params.maintenance.mttrMean, ...
                                    params.maintenance.mttrStd, ...
                                    length(failureHours), 1));
    
    schedule.times = failureHours;
    schedule.durations = failureDurations;
end

function active = isFailureActive(schedule, currentHour)
% Check if there is an active failure at the current hour
    active = false;
    if isempty(schedule.times)
        return;
    end
    
    for i = 1:length(schedule.times)
        startHour = schedule.times(i);
        endHour = startHour + schedule.durations(i);
        if currentHour >= startHour && currentHour <= endHour
            active = true;
            return;
        end
    end
end