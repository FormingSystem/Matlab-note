function n = tick73()
    persistent count
    if isempty(count)
        count = 0;
    end
    count = count + 1;
    n = count;
end
