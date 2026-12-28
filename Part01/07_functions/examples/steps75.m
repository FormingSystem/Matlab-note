function y = steps75(f,x,n)
    y = x;
    for k = 1:n
        y = f(y);
    end
end
