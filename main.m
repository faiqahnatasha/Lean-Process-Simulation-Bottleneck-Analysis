clear; clc; close all;
rng(2);

p = initParams();
[raw, trace] = runSim(p);
out = postProcessKPIs(raw, trace, p);

% Utilization bar chart

u_pct = 100 * out.utilization;   % convert fraction -> percent

figure;
b = bar(u_pct);
b.FaceColor = 'flat';

ylabel('Utilization (%)');
xlabel('Station');
title('Utilization per Station');

% colors
b.CData(:,:) = repmat([0.2 0.6 0.8], numel(u_pct), 1);      % blue
b.CData(out.bottleneck.primary,:) = [1 0.3 0.3];           % red bottleneck

% WIP bar chart - how much material waiting (inventory)
figure; bar(out.avgWIP_buffers); title('Avg WIP per Buffer'); xlabel('Buffer [Input B12 B23 B34 FG]'); ylabel('Avg WIP');
out = postProcessKPIs(raw, trace, p);

% Lean KPI table
Station = (1:length(out.utilization))';

LeanKPIs = table( ...
    100*out.utilization', ...
    100*out.blocked', ...
    100*out.starved', ...
    100*out.down', ...
    'VariableNames', {'Utilization_pct','Blocked_pct','Starved_pct','Down_pct'}, ...
    'RowNames', strcat("Station_", string(Station)) ...
);

disp(LeanKPIs)
