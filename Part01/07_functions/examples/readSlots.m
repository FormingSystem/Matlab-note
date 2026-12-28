function [a,b,c] = readSlots(x)
    disp(nargout)
    a = x;
    if nargout >= 2
        disp("算第二项")
        b = 2*x;
    end
    if nargout >= 3
        c = 3*x;
    end
end
