function [s,n,m] = updateMean73(s,n,v)
    s = s + sum(v);
    n = n + numel(v);
    if n == 0
        m = [];
    else
        m = s / n;
    end
end
