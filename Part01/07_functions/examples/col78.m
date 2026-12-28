function y = col78(f,x)
arguments
    f {mustBeA(f,'function_handle')}
    x {mustBeA(x,'double'), ...
       mustBeColumn,mustBeReal, ...
       mustBeFinite}
end
y = zeros(size(x));
for j = 1:numel(x)
    z = f(x(j));
    one77(z); y(j) = z;
end
end
