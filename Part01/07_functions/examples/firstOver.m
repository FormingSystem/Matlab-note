function [k,d] = firstOver(v,hi)
    if nargin < 2 || isempty(hi)
        hi = 5;
    end
    k = 0; d = 0;
    for j = 1:numel(v)
        if v(j) > hi
            k = j;
            d = v(j) - hi;
            return
        end
    end
end
