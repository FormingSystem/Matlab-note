function y = scaleCode(x,g,b)
    disp(nargin)
    if nargin < 2 || isempty(g)
        g = 2;
    end
    if nargin < 3
        b = 1;
    end
    y = x .* g + b;
end
