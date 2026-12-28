function y = gain77(x,g)
arguments
    x (1,1) double {mustBeFinite}
    g (1,1) double {mustBeFinite, ...
        mustBePositive} = 2
end
y = g*x;
end
