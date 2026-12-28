function y = carry73(x)
    persistent s
    if isempty(s)
        s = 0;
    end
    s = s + x;
    y = s;
end
