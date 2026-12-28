function [k,drop] = firstDrop(x,t)
    if nargin < 2
        t = 3;
    end
    k = 0; drop = 0;
    for j = 2:numel(x)
        if x(j-1)-x(j) >= t
            k = j;
            drop = x(j-1)-x(j);
            return
        end
    end
end
