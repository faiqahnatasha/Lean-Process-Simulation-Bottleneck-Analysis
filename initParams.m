function p = initParams()
p.T_end_hours = 8; %1 shift = 8 hours 
p.T_end = p.T_end_hours * 3600; %sim unit time in sec 

p.nStations = 4; %num of stations 

% Buffers: [Input, B12, B23, B34, FG] ; how many parts are allowed to wait between steps 
p.bufferCap = [Inf, 10, 10, 10, Inf]; % for push (no WIP) = all Inf (unlimited space) ; for pull (Kanban) = [Inf,5,5,5,Inf] 

% Arrivals ; arrival time
p.arrivalIAT_mean = 45; %new part arrives every X secs 
p.arrivalIAT_cv   = 0.5; %cv = coefficient of variant ; how random the arrivals can be 

% Processing time (lognormal from mean & CV) 
p.procMean = [35 40 55 38];  % based on num of station (4) ; S3 likely bottleneck because slowest 
p.procCV   = [0.2 0.25 0.30 0.2]; %reducing variability helps more than speeding up machine 

% Downtime ; machine breaks after X hours ; repair takes Y mins
p.enableDowntime = true;
p.mttf = [2 2 1.2 3]*3600;
p.mttr = [5 6 8 4]*60;

% Warmup for cycle time stats ; ignore first 30 min of data 
p.warmup = 30*60;
end
