function [r,ok] = ratioTrial(x,d)
    r = 0;
    if d == 0
        return
    end
    r = x / d;
    ok = true;
end
