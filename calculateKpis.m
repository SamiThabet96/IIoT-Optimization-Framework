function kpis = calculateKpis(results, params)
% ========================================================================
%  CALCULATE KEY PERFORMANCE INDICATORS
%  ========================================================================
%  This function computes all KPIs from simulation results:
%    - Throughput (average, total, CV)
%    - Energy consumption (average, total, efficiency)
%    - Quality rate
%    - OEE (Availability × Performance × Quality)
%    - Uptime percentage
% ========================================================================

%% ------------------------------------------------------------------------
%  EXTRACT DATA
%  ------------------------------------------------------------------------
totalHours = length(results.downtime);
isProductionHour = results.downtime == 0;

%% ------------------------------------------------------------------------
%  THROUGHPUT METRICS
%  ------------------------------------------------------------------------
kpis.avgThroughput = mean(results.throughput);
kpis.stdThroughput = std(results.throughput);
kpis.totalProduction = sum(results.throughput);

%% ------------------------------------------------------------------------
%  ENERGY METRICS
%  ------------------------------------------------------------------------
kpis.avgEnergy = mean(results.energy);
kpis.totalEnergy = sum(results.energy);

% Energy efficiency = total production / total energy (CORRECT FORMULA)
if kpis.totalEnergy > 0
    kpis.energyEfficiency = kpis.totalProduction / kpis.totalEnergy;
else
    kpis.energyEfficiency = 0;
end

%% ------------------------------------------------------------------------
%  QUALITY METRICS (excluding downtime hours)
%  ------------------------------------------------------------------------
qualityData = results.quality(isProductionHour);
qualityData = qualityData(qualityData > 0);

if ~isempty(qualityData)
    kpis.avgQuality = mean(qualityData);
    kpis.stdQuality = std(qualityData);
else
    kpis.avgQuality = 0;
    kpis.stdQuality = 0;
end

%% ------------------------------------------------------------------------
%  OEE CALCULATION
%  ------------------------------------------------------------------------
downtimeHours = sum(results.downtime);
availability = 1 - (downtimeHours / totalHours);

maxPossibleProduction = params.manufacturing.maxThroughput * totalHours;
performance = kpis.totalProduction / maxPossibleProduction;

kpis.oee = availability * performance * kpis.avgQuality;
kpis.availability = availability;
kpis.performance = performance;
kpis.qualityRate = kpis.avgQuality;

%% ------------------------------------------------------------------------
%  COEFFICIENT OF VARIATION (on production hours only)
%  ------------------------------------------------------------------------
throughputProd = results.throughput(isProductionHour);
if mean(throughputProd) > 0
    kpis.cvThroughput = std(throughputProd) / mean(throughputProd);
else
    kpis.cvThroughput = 0;
end

%% ------------------------------------------------------------------------
%  ADDITIONAL METRICS
%  ------------------------------------------------------------------------
kpis.uptimePercentage = availability * 100;
kpis.energyPerUnit = kpis.avgEnergy;

end