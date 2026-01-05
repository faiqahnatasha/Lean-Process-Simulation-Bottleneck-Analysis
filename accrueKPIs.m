function K = accrueKPIs(K, q, busy, blocked, down, dt, p)  %receives dt=how much time just passed; current machine state; q=current que lengths 
if dt <= 0, return; end

K.simTime = K.simTime + dt;
lens = cellfun(@numel, q);
K.areaWIP = K.areaWIP + lens * dt;

for i=1:p.nStations
    if down(i)
        K.timeDown(i) = K.timeDown(i) + dt;            %down time ; down = broken 
    elseif busy(i)
        if blocked(i)
            K.timeBlocked(i) = K.timeBlocked(i) + dt;  %blocked time ; blocked = finished a part but can’t move it forward because the next buffer is full
        else
            K.timeBusy(i) = K.timeBusy(i) + dt;        %busy time ; busy = working 
        end
    else
        if isempty(q{i})
            K.timeStarved(i) = K.timeStarved(i) + dt;  %starved time ; starved = wants to work but no part is waiting in its input buffer
        end
    end
end
end
