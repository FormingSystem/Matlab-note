function Q11
%Q11 用一次中间观察区分门限比较和时刻改写错误。
% 基础 MATLAB R2026b。t 和 c 均为 6×1 double，只有时刻带单位（秒）。
% SPDX-License-Identifier: Apache-2.0
    t = [0;2;4;5;8;9];
    c = [2;3;3;2;4;5];
    [first, last, expected] = scan_hits(t, c >= 3);
    [strict, ~, missed] = scan_hits(t, c > 3);
    assert(isequal(expected, [0;1;2;0;1;2]) && first == 4, '相等也应达标。');
    assert(isequal(missed, [0;0;0;0;1;2]), '严格大于会漏掉两个 3。');
    assert(strict == 9 && last == 9, '两种错误都应报告 9 秒。');

    % 变式只改第 3 帧，最终时刻失去区分力，第 2 帧仍有差异。
    c(3) = 2;
    [changed, ~, a] = scan_hits(t, c >= 3);
    [other, ~, b] = scan_hits(t, c > 3);
    assert(changed == 9 && other == 9 && a(2) ~= b(2), '应向前追到第 2 帧。');
    fprintf('Q11_OK first=%g strict=%g last=%g frame2=[%d %d]\n', ...
        first, strict, last, missed(2), expected(2));
end

function [first, last, streak] = scan_hits(t, hit)
    % hit(k) 表示第 k 帧是否达标，先把比较和登记两步分开。
    first = NaN;
    last = NaN;
    count = 0;
    streak = zeros(size(hit));
    for k = 1:numel(hit)
        if hit(k)
            count = count + 1;
        else
            count = 0;
        end
        streak(k) = count;
        if count == 2
            last = t(k);
            if isnan(first)
                first = t(k);
            end
        end
    end
end
