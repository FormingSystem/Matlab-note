function [j,count] = firstRun(hit,need)
% j 是首次完成的段号。count 保留每段结束时的连续次数。
% SPDX-License-Identifier: Apache-2.0
    validateattributes(hit,{'logical'},{'column'})
    validateattributes(need,{'double'}, ...
        {'scalar','real','finite','integer','positive'})
    j = NaN;
    count = zeros(size(hit));
    streak = 0;
    for k = 1:numel(hit)
        if hit(k)
            streak = streak+1;
        else
            streak = 0;
        end
        count(k) = streak;
        if streak == need && isnan(j)
            j = k;
        end
    end
end
