function out = postProcessKPIs(raw, trace, p)
K = raw.K; T = K.simTime;

out.simTime_hours = T/3600;
out.throughput_per_hour = K.partsCompleted / max(out.simTime_hours, eps);

out.utilization = K.timeBusy ./ T;     %how long each station was actually working
out.blocked     = K.timeBlocked ./ T;  %how long it was stuck because it couldn’t push parts forward
out.starved     = K.timeStarved ./ T;  %how long it had no parts to work on
out.down        = K.timeDown ./ T;

out.avgWIP_buffers = K.areaWIP ./ T; % [Input B12 B23 B34 FG]

% Cycle time (ignore warmup)
keysOut = cell2mat(raw.tOut.keys);
cts = [];
for k=1:numel(keysOut)
    pid = keysOut(k);
    if ~isKey(raw.tIn, pid), continue; end
    tin = raw.tIn(pid); tout = raw.tOut(pid);
    if tin < p.warmup, continue; end
    cts(end+1) = tout - tin; %#ok<AGROW>
end
out.cycleTime_mean = ifelse(isempty(cts), NaN, mean(cts));
out.cycleTime_p90  = ifelse(isempty(cts), NaN, prctile(cts,90));

% Bottleneck ranking score ; Bottleneck - the step that limits total output because of utilization, queues, blocking, and starvation together.
u = out.utilization(:); b = out.blocked(:); s = out.starved(:);
score = 0.65*u + 0.20*(1-s) + 0.15*b;
[~, rank] = sort(score, 'descend');

out.bottleneck.primary = rank(1);
out.bottleneck.rankStations = rank';
out.bottleneck.score = score(rank)';  %station with highest score = bottleneck 

% Print
fprintf('\n=== Lean Process Simulation ===\n');
fprintf('Sim time: %.2f h\n', out.simTime_hours);
fprintf('Arrived: %d | Completed: %d | Lost arrivals: %d\n', K.partsArrived, K.partsCompleted, K.arrivalsLost);
fprintf('Throughput: %.2f parts/hour\n', out.throughput_per_hour);
fprintf('Cycle time mean: %.1f min | p90: %.1f min\n', out.cycleTime_mean/60, out.cycleTime_p90/60);

for i=1:p.nStations
    fprintf('S%d: util=%.2f down=%.2f blocked=%.2f starved=%.2f\n', ...
        i, out.utilization(i), out.down(i), out.blocked(i), out.starved(i));
end
fprintf('Avg WIP buffers [Input B12 B23 B34 FG]: '); disp(out.avgWIP_buffers);
fprintf('Primary bottleneck: S%d\n', out.bottleneck.primary);

out.trace = trace;
out.raw = raw;

end

function y = ifelse(cond, a, b)
if cond, y = a; else, y = b; end
end
