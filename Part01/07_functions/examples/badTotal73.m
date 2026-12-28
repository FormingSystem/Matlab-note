function y = badTotal73(v)
    persistent total
    total = 0;
    total = total + sum(v);
    y = total;
end
