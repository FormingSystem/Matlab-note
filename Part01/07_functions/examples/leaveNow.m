function k = leaveNow(x)
    k = 0;
    for j = 1:numel(x)
        if x(j) < 0
            k = j;
            return
        end
    end
    disp("走到循环后")
end
