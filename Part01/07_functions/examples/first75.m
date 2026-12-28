function j = first75(test,v)
    j = [];
    for k = 1:numel(v)
        if test(v(k))
            j = k;
            return
        end
    end
end
