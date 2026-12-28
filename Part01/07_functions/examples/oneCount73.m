function n = oneCount73(v)
    persistent total
    if isempty(total)
        total = 0;
    end
    total = total + numel(v);
    n = total;
end
