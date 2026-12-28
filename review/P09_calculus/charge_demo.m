function charge_demo
%CHARGE_DEMO 核对区间平均变化率、梯形电荷及不同的缺测处理。
% 基础 MATLAB R2026b。每列 4×1 double，时刻为秒，参考电流为安培。
% SPDX-License-Identifier: Apache-2.0
    tv = [0;1;3;5];
    iRef = [0;1;2;3];
    dt = diff(tv);
    assert(all(dt > 0), '时刻必须严格递增。');
    rate = diff(iRef) ./ dt;
    dQ = (iRef(1:end-1) + iRef(2:end)) ./ 2 .* dt;
    total = trapz(tv, iRef);
    assert(isequal(dt, [1;2;2]) && isequal(rate, [1;0.5;0.5]), '区间或斜率有误。');
    assert(isequal(dQ, [0.5;3;5]), '分段电荷有误。');
    assert(total == 8.5 && sum(dQ) == total, '请按真实时刻积分。');
    assert(trapz(iRef) == 4.5, '省略时刻后，默认每段宽度是 1。');

    % 本例只有第 2 段跨过已知故障，先单独核算其余两段。
    covered = dQ(1) + dQ(3);
    held = covered + iRef(2) * dt(2);
    assert(covered == 5.5 && held == 7.5, '请检查中段采用的假设。');
    fprintf('CHARGE_OK rate=%s dQ=%s total=%g C\n', ...
        mat2str(rate), mat2str(dQ), total);
end
