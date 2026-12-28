function [a,b] = apply78(f,x)
a = f(x);
b = zeros(size(x));
for j = 1:numel(x)
    b(j) = f(x(j));
end
end
