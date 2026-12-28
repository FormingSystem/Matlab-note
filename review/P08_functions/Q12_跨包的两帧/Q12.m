function Q12
%Q12 检查跨包更新和中途丢帧的两种可能结果。
% 基础 MATLAB R2026b。每包各有两列 3×1 double，时刻用秒，码值无量纲。
% SPDX-License-Identifier: Apache-2.0
    tA = [0;1;2];
    cA = [1;2;4];
    tB = [6;7;8];
    cB = [3;-1;5];
    [countA, firstA] = scan_packet(tA, cA, 0, NaN);
    [~, separateB] = scan_packet(tB, cB, 0, NaN);
    assert(countA == 1 && isnan(firstA) && isnan(separateB), '分包重置会漏报。');

    [countB, firstB] = scan_packet(tB, cB, countA, firstA);
    [countAll, firstAll] = scan_packet([tA;tB], [cA;cB], 0, NaN);
    assert(countB == 1 && firstB == 6, '第二包的开头应触发报警。');
    assert(countB == countAll && firstB == firstAll, '两次调用应等价于整段回放。');

    % 假设中间漏了一帧，分别试补 4 秒的故障码和达标码。
    [~, fault] = scan_packet([4;tB], [-1;cB], countA, firstA);
    [~, high] = scan_packet([4;tB], [3;cB], countA, firstA);
    assert(isnan(fault) && high == 4, '两个可能的原始记录应给出不同结论。');
    % 相邻边界。低于门限一码与恰好达标，补帧时刻改为 5 秒。
    [~, below] = scan_packet([5;tB], [2;cB], countA, firstA);
    [~, equal] = scan_packet([5;tB], [3;cB], countA, firstA);
    assert(isnan(below) && equal == 5, '确认漏一帧后，两种分支均排除 6 秒首报。');
    fprintf('Q12_OK separate=[%g %g] carried=%g fault=%g high=%g\n', ...
        firstA, separateB, firstB, fault, high);
end

function [count, first] = scan_packet(t, c, count, first)
    % 由调用者提供进入本包时的状态，包尾把更新值交回去。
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
