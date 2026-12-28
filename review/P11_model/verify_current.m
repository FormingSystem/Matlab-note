function verify_current
%VERIFY_CURRENT 在两条独立记录上验收冻结模型。基础 MATLAB R2026b，double。
% SPDX-License-Identifier: Apache-2.0
    % 先固定 V1 的精确参数和本题的判据，不用新记录调整它们。
    theta = [0.5; -0.5];        % 2×1，增益（A/码）和偏置（A）
    limit = 0.25;               % 最大绝对误差的上限，单位 A，含等号
    c = [2; 4];                 % 2×1，预定按这个顺序检查两个码值
    ref = [0.5; 1.25];          % 2×1，独立参考读数，单位 A
    assert(isequal(c, [2; 4]) && isequal(size(ref), size(c)), ...
        '请核对规定的码值、顺序和参考列尺寸。');
    assert(isreal(ref) && all(isfinite(ref)), '请先补齐有效的参考读数。');

    pred = [c ones(size(c))]*theta;
    err = pred - ref;           % 验收误差取预测减参考，单位 A
    [peak, row] = max(abs(err));
    pass = peak <= limit;       % 直接比较计算值，打印精度不参与判定
    for j = 1:2
        fprintf('V1 row=%d c=%d pred=%.17g A ref=%.17g A err=%.17g A\n', ...
            j, c(j), pred(j), ref(j), err(j));
    end

    % 两条虚线标出允许区间的上下边界，圆点表示每行的有符号误差。
    figure('Name', 'P11 独立验收', 'NumberTitle', 'off');
    span = [1 5];
    plot(span, [limit limit], '--', span, [-limit -limit], '--', ...
        c, err, 'o', 'LineWidth', 1.8, 'MarkerSize', 9);
    xlim([1 5]);
    ylim([-0.5 0.5]);
    xticks([2 4]);
    yticks(-0.5:0.25:0.5);
    grid on
    xlabel('码值 c');
    ylabel('预测减参考 (A)');
    title('V1 的两条独立记录');
    legend('上限', '下限', '验收误差', 'Location', 'southoutside', ...
        'Orientation', 'horizontal');
    fprintf('P11_OK maxAbs=%.17g A row=%d limit=%.17g A pass=%d\n', ...
        peak, row, limit, pass);

    % 单独复验边界。第二个参考值下移一个双精度间距，原报告与图保持不变。
    edgeRef = [0.5; 1.25 - eps(1.25)];
    edgePeak = max(abs(pred - edgeRef));
    fprintf('EDGE maxAbs=%.17g A pass=%d\n', edgePeak, edgePeak <= limit);
end
