function Q13
%Q13 检查毫秒换算、触发方向和重复时戳。
% 基础 MATLAB R2026b。两列 4×1 double，时间用毫秒，电流用安培。
% SPDX-License-Identifier: Apache-2.0
    t_ms = [0;250;750;1000];
    I = [1;2;0;0];
    assert(all(diff(t_ms) > 0), '时间必须严格递增。');
    rate_ms = diff(I) ./ diff(t_ms);
    rate = diff(I) ./ diff(t_ms ./ 1000);
    assert(isequal(rate, [4;-4;0]), '请用秒作为时间单位。');
    assert(all(abs(1000 .* rate_ms - rate) < 1e-12), '单位换算不一致。');

    % 第 k 个区间的右端在第 k+1 行。
    right_ms = t_ms(2:end);
    event_ms = right_ms(rate > 3);
    assert(isequal(event_ms, 250), '只在上升过快时登记。');
    assert(isequal(right_ms(abs(rate) > 3), [250;750]), '绝对值也会选中下降段。');
    assert(~any(rate_ms > 3), '未经换算时会漏报。');

    % 比较严格大于与大于等于，恰好 3 A/s 时不能登记。
    edge = I;
    edge(2) = 1.75;
    atLimit = diff(edge) ./ diff(t_ms ./ 1000);
    assert(atLimit(1) == 3 && ~any(atLimit > 3) && any(atLimit >= 3));

    t_ms(3) = 250;
    valid_bad = all(diff(t_ms) > 0);
    assert(~valid_bad, '重复时戳应在除法之前被发现。');
    fprintf('Q13_OK rate_A_s=%s event_ms=%g valid_bad=%d\n', ...
        mat2str(rate), event_ms, valid_bad);
end
