function [push,read] = makePeak74()
    best = [];
    push = @update;
    read = @value;
    function y = update(v)
        best = max([best v]);
        y = best;
    end
    function y = value()
        y = best;
    end
end
