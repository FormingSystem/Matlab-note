function [inc,count] = makeTick75()
    n = 0;
    inc = @step;
    count = @read;
    function y = step(x)
        n = n+1;
        y = x+1;
    end
    function y = read()
        y = n;
    end
end
