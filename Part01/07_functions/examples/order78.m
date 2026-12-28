function order78(t)
for k = 2:numel(t)
    if t(k) <= t(k-1)
        error('Log:Order', ...
            '第 %d 和 %d 行',k-1,k)
    end
end
end
