function Q19
%Q19 核对错序回放的电荷、首报时刻和逐帧配对。仅需基础 MATLAB。
% SPDX-License-Identifier: Apache-2.0
    t = [0; 1; 2];                   % 秒
    original = [3; 5; 1];
    replay = original([3 2 1],:);    % 只互换首尾的码，保留时间列
    [qa, ta] = evaluate_log(t, original);
    [qb, tb] = evaluate_log(t, replay);
    assert(qa == 2.5 && qb == qa && ta == 1 && tb == 2);
    assert(~isequal([t original], [t replay]) && sum(original ~= replay) == 2);

    % 相同的首报时刻也不能证明逐帧一致。
    [q1, first] = evaluate_log(t, [3; 5; 7]);
    [q2, swapped] = evaluate_log(t, [7; 5; 3]);
    assert(first == 1 && swapped == first && q1 == 4 && q2 == q1);

    % 时间间隔改变后，末点与起点的权重不再相等。
    assert(evaluate_log([0;1;3], original) == 3.5);
    assert(evaluate_log([0;1;3], replay) == 4);
    fprintf('Q19_OK charge=%.1f C first=[%d %d] s\n', qa, ta, tb);
end

function [q, first] = evaluate_log(t, c)
% 输入为等长的时刻和有效码列。电流用安培，电荷用库仑。
    current = (c - 1)/2;
    q = trapz(t, current);
    first = NaN;
    count = 0;
    for k = 1:numel(c)
        if c(k) >= 3
            count = count + 1;
        else
            count = 0;
        end
        if count == 2 && isnan(first)
            first = t(k);
        end
    end
end
