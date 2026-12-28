function y = goodTotal73(v)
    persistent total
    if isempty(total)
        total = 0;
    end
    total = total + sum(v);
    y = total;
end
