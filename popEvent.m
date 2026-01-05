function [E, ev] = popEvent(E) %what happens next in time?
[~, idx] = min(E(:,1));
row = E(idx,:);
E(idx,:) = []; %E= event list [ time, type, station , partID] 

ev.time    = row(1); %when it happens
ev.type    = row(2); %what kind of event 
ev.station = row(3); %which station
ev.partId  = row(4); %which part
end
