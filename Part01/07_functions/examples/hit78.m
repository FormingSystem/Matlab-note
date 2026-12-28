function [k,sec] = hit78(t,v,hi)
% t 与 v 是配对的秒列与毫安列。
k = firstOver(v.',hi);
sec = NaN;
if k > 0
    sec = t(k);
end
end
