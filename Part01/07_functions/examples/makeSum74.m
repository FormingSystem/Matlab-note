function [add,read] = makeSum74(s)
    add = @step;
    read = @value;
    function y = step(x)
        s = s + x;
        y = s;
    end
    function y = value()
        y = s;
    end
end
