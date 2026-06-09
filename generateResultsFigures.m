function generateResultsFigures(baseline, optimized, baseKpis, optKpis, sensitivity)
% ========================================================================
%  GENERATE RESULTS FIGURES
%  ========================================================================

%% ------------------------------------------------------------------------
%  COLOR DEFINITIONS
%  ------------------------------------------------------------------------
BLUE = [0.1216, 0.4667, 0.7059];   
ORANGE = [1.0000, 0.4980, 0.0549];

%% ------------------------------------------------------------------------
%  FIGURE STYLING
%  ------------------------------------------------------------------------
set(groot, 'defaultFigureColor', 'white');
set(groot, 'defaultAxesFontName', 'Arial');
set(groot, 'defaultAxesFontSize', 11);
set(groot, 'defaultAxesLineWidth', 0.8);
set(groot, 'defaultLineLineWidth', 1.6);
set(groot, 'defaultAxesTickDir', 'out');

%% ------------------------------------------------------------------------
%  FIGURE 1: HOURLY THROUGHPUT COMPARISON
%  ------------------------------------------------------------------------
figure('Position', [100, 100, 900, 500], 'Color', 'white');

smoothWindow = 5;
baselineSmoothed = movmean(baseline.throughput, smoothWindow);
optimizedSmoothed = movmean(optimized.throughput, smoothWindow);
timeAxis = baseline.time(1:700);

plot(timeAxis, baselineSmoothed(1:700), '-', 'Color', BLUE, 'LineWidth', 1.6); hold on;
plot(timeAxis, optimizedSmoothed(1:700), '-', 'Color', ORANGE, 'LineWidth', 1.6); hold off;

title('Hourly Throughput Comparison');
xlabel('Time (hours)');
ylabel('Throughput (units/hour)');
xlim([0 700]);
ylim([600 1050]);
xticks(0:100:700);
yticks(600:100:1000);
grid on; set(gca, 'GridLineStyle', ':', 'GridAlpha', 0.3);
box off; legend('Static baseline', 'AMI-enabled', 'Location', 'best');

%% ------------------------------------------------------------------------
%  FIGURE 2: KPI IMPROVEMENTS
%  ------------------------------------------------------------------------
figure('Position', [100, 100, 900, 600], 'Color', 'white');

improvements = [
    (optKpis.avgThroughput - baseKpis.avgThroughput) / baseKpis.avgThroughput * 100;
    (baseKpis.avgEnergy - optKpis.avgEnergy) / baseKpis.avgEnergy * 100;
    (optKpis.avgQuality - baseKpis.avgQuality) * 100;
    (optKpis.oee - baseKpis.oee) * 100;
    (baseKpis.cvThroughput - optKpis.cvThroughput) / baseKpis.cvThroughput * 100
];

bar(improvements, 'FaceColor', BLUE);
set(gca, 'XTickLabel', {'Throughput', 'Energy/unit', 'Quality', 'OEE', 'Variability'});
title('Relative Changes in Simulated KPIs');
ylabel('Improvement (%)');
grid on; set(gca, 'GridLineStyle', ':', 'GridAlpha', 0.3);
hold on; plot(xlim, [0 0], 'k--', 'LineWidth', 1); hold off;
box off;

for i = 1:5
    if improvements(i) >= 0
        text(i, improvements(i) + 0.5, sprintf('+%.1f', improvements(i)), ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    else
        text(i, improvements(i) - 1.5, sprintf('%.1f', improvements(i)), ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'Color', 'red');
    end
end

%% ------------------------------------------------------------------------
%  FIGURE 3: OEE COMPONENTS
%  ------------------------------------------------------------------------
figure('Position', [100, 100, 800, 600], 'Color', 'white');

components = {'Availability', 'Performance', 'Quality', 'OEE'};
baseComp = [baseKpis.availability, baseKpis.performance, baseKpis.qualityRate, baseKpis.oee] * 100;
optComp = [optKpis.availability, optKpis.performance, optKpis.qualityRate, optKpis.oee] * 100;
x = 1:4; bw = 0.35;

bar(x - bw/2, baseComp, bw, 'FaceColor', BLUE, 'EdgeColor', 'k'); hold on;
bar(x + bw/2, optComp, bw, 'FaceColor', ORANGE, 'EdgeColor', 'k'); hold off;

set(gca, 'XTick', x, 'XTickLabel', components);
title('OEE Component Comparison');
ylabel('Rate (%)'); ylim([60 100]);
grid on; set(gca, 'GridLineStyle', ':', 'GridAlpha', 0.3);
box off; legend('Static baseline', 'AMI-enabled', 'Location', 'best');

%% ------------------------------------------------------------------------
%  FIGURE 4: CUMULATIVE PRODUCTION
%  ------------------------------------------------------------------------
figure('Position', [100, 100, 900, 500], 'Color', 'white');

cumBase = cumsum(baseline.throughput);
cumOpt = cumsum(optimized.throughput);
plot(baseline.time, cumBase, '-', 'Color', BLUE, 'LineWidth', 2); hold on;
plot(optimized.time, cumOpt, '-', 'Color', ORANGE, 'LineWidth', 2); hold off;

title('Cumulative Production Over 30 Days');
xlabel('Time (hours)'); ylabel('Cumulative production (units)');
xlim([0 720]);
grid on; set(gca, 'GridLineStyle', ':', 'GridAlpha', 0.3);
box off; legend('Static baseline', 'AMI-enabled', 'Location', 'northwest');

%% ------------------------------------------------------------------------
%  FIGURE 5: DAILY PRODUCTION PATTERN (FIXED Y-AXIS)
%  ------------------------------------------------------------------------
figure('Position', [100, 100, 900, 500], 'Color', 'white');

hoursDay = 24;
avgBase = zeros(hoursDay, 1);
avgOpt = zeros(hoursDay, 1);

for h = 1:hoursDay
    idx = h:hoursDay:length(baseline.throughput);
    avgBase(h) = mean(baseline.throughput(idx));
    avgOpt(h) = mean(optimized.throughput(idx));
end

baseSmooth = movmean(avgBase, 3);
optSmooth = movmean(avgOpt, 3);

% Find min and max for dynamic y-axis
yMin = min([baseSmooth; optSmooth]) - 20;
yMax = max([baseSmooth; optSmooth]) + 20;

plot(0:23, baseSmooth, '-o', 'Color', BLUE, 'LineWidth', 1.5, ...
     'MarkerSize', 4, 'MarkerFaceColor', BLUE); hold on;
plot(0:23, optSmooth, '-o', 'Color', ORANGE, 'LineWidth', 1.5, ...
     'MarkerSize', 4, 'MarkerFaceColor', ORANGE); hold off;

title('Average Daily Production Pattern');
xlabel('Hour of day');
ylabel('Average throughput (units/hour)');
xlim([0 23]);
ylim([yMin, yMax]);  % Dynamic y-axis based on actual data
xticks(0:5:23);

grid on; set(gca, 'GridLineStyle', ':', 'GridAlpha', 0.3);
box off; legend('Static baseline', 'AMI-enabled', 'Location', 'best');

drawnow;

end