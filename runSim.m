function [raw, trace] = runSim(p)
% Event types: 1=arrival, 2=finish, 3=fail, 4=repair
% Toolbox-free version (no Statistics toolbox needed)

% --- initialize the factory --- creates the behavior (queues, blocking, starvation, downtime)
t = 0;
q = cell(1,p.nStations+1); 
for k=1:numel(q), q{k} = []; 
end  % FIFO buffers (store part IDs)
busy=false(1,p.nStations); blocked=false(1,p.nStations); down=false(1,p.nStations);
partIn=zeros(1,p.nStations); %which part is inside the station

nextPartId = 1;
tIn  = containers.Map('KeyType','double','ValueType','double');
tOut = containers.Map('KeyType','double','ValueType','double');

% KPI accumulators ; K = to store totals ; eg: how long each station was busy / blocked / starved / down 
% how much WIP was in buffers over time
% how many parts arrived / completed
K.simTime=0;
K.timeBusy=zeros(1,p.nStations); K.timeBlocked=zeros(1,p.nStations);
K.timeStarved=zeros(1,p.nStations); K.timeDown=zeros(1,p.nStations);
K.areaWIP=zeros(1,p.nStations+1);
K.partsArrived=0; K.partsCompleted=0; K.arrivalsLost=0;

% trace 
trace.t=[]; trace.qLens=[]; trace.busy=[]; trace.down=[];

% event list [time type station partId] 
E = [0 1 0 0]; % first arrival

if p.enableDowntime
    for i=1:p.nStations
        % exprnd -> expRnd
        E(end+1,:) = [expRnd(p.mttf(i)) 3 i 0];
    end
end

% sampling helpers
sampleIAT = @() gammaFromMeanCV(p.arrivalIAT_mean, p.arrivalIAT_cv);
samplePT  = @(i) lognFromMeanCV(p.procMean(i), p.procCV(i));

while ~isempty(E)
    [E, ev] = popEvent(E);  %“What happens next in time?”

    if ev.time > p.T_end
        dt = p.T_end - t;
        K = accrueKPIs(K, q, busy, blocked, down, dt, p);
        t = p.T_end;
        break;
    end

    %“From the last event until now, nothing changed — so let’s count how long the system stayed in its current state.”
    dt = ev.time - t;
    K = accrueKPIs(K, q, busy, blocked, down, dt, p);
    t = ev.time;

    switch ev.type
        case 1 % ARRIVAL
            if numel(q{1}) < p.bufferCap(1)
                pid = nextPartId; nextPartId = nextPartId + 1;
                q{1}(end+1) = pid;
                tIn(pid) = t;
                K.partsArrived = K.partsArrived + 1;
            else
                K.arrivalsLost = K.arrivalsLost + 1;
            end
            E(end+1,:) = [t + sampleIAT() 1 0 0];
            [q,busy,blocked,down,partIn,E] = tryStartAll(q,busy,blocked,down,partIn,E,t,p,samplePT);

        case 2 % FINISH at station i
            i = ev.station;
            if ~down(i) && busy(i)
                nextBuf = i+1;
                if numel(q{nextBuf}) < p.bufferCap(nextBuf)
                    pid = partIn(i);

                    q{nextBuf}(end+1) = pid; % push downstream
                    busy(i)=false; blocked(i)=false; partIn(i)=0;

                    if i == p.nStations
                        tOut(pid) = t;
                        K.partsCompleted = K.partsCompleted + 1;
                    end

                    [q,busy,blocked,down,partIn,E] = tryStartAll(q,busy,blocked,down,partIn,E,t,p,samplePT);
                else
                    blocked(i) = true;
                end
            end

        case 3 % FAIL
            i = ev.station;
            if p.enableDowntime && ~down(i)
                down(i) = true;
                % exprnd -> expRnd
                E(end+1,:) = [t + expRnd(p.mttr(i)) 4 i 0];
            end

        case 4 % REPAIR
            i = ev.station;
            if p.enableDowntime
                down(i) = false;
                % exprnd -> expRnd
                E(end+1,:) = [t + expRnd(p.mttf(i)) 3 i 0];
                [q,busy,blocked,down,partIn,E] = tryStartAll(q,busy,blocked,down,partIn,E,t,p,samplePT);
            end
    end

    trace.t(end+1,1) = t;
    trace.qLens(end+1,:) = cellfun(@numel,q);
    trace.busy(end+1,:) = busy;
    trace.down(end+1,:) = down;
end

raw.K = K;
raw.finalTime = t;
raw.tIn = tIn;
raw.tOut = tOut;
raw.finalBuffers = q;
raw.finalBusy = busy;
raw.finalDown = down;

% --------- local helpers (kept inside runSim to stay at 5 sub-scripts total) ---------
function [q,busy,blocked,down,partIn,E] = tryStartAll(q,busy,blocked,down,partIn,E,tNow,p,samplePT)
    for s=1:p.nStations
        if ~down(s) && ~busy(s) && ~isempty(q{s})
            pid = q{s}(1); q{s}(1) = [];
            busy(s)=true; blocked(s)=false; partIn(s)=pid;
            E(end+1,:) = [tNow + samplePT(s) 2 s pid];
        end
    end
end

function x = expRnd(mu)
% Exponential with mean mu (toolbox-free)
% x = -mu * ln(U)
    x = -mu * log(rand);
end

function x = gammaFromMeanCV(mu,cv)
% Gamma interarrival with given mean and CV (toolbox-free)
% shape k = 1/cv^2, scale theta = mu/k
    if cv<=1e-9, x=mu; return; end
    k = 1/(cv^2);
    theta = mu/k;
    x = gammaRnd(k) * theta;
end

function g = gammaRnd(k) %Gamma arrivals let you control how irregular the arrivals are, while keeping them realistic and always positive.
% Gamma(k,1) random using Marsaglia-Tsang 
    if k < 1
        % Boosting method
        g = gammaRnd(k+1) * (rand)^(1/k);
        return;
    end
    d = k - 1/3;
    c = 1 / sqrt(9*d);
    while true
        z = randn;
        v = (1 + c*z)^3;
        if v <= 0, continue; end
        u = rand;
        if u < 1 - 0.0331*(z^4)
            g = d*v; return;
        end
        if log(u) < 0.5*z^2 + d*(1 - v + log(v))
            g = d*v; return;
        end
    end
end

function x = lognFromMeanCV(mu,cv)
% Lognormal processing times from mean and CV ; lognormal - always positive
% x = exp(m + s*Z)
    if cv<=1e-9, x=mu; return; end
    s2 = log(1+cv^2);
    s  = sqrt(s2);
    m  = log(mu) - 0.5*s2;
    x  = exp(m + s*randn);
end
end
