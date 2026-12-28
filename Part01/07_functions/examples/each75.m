function y = each75(f,x)
    y = zeros(size(x));
    for k = 1:numel(x)
        y(k) = f(x(k));
    end
end
