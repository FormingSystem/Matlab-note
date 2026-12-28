function fit_current
%FIT_CURRENT 用四对码值和参考电流辨识增益与偏置。基础 MATLAB R2026b，double。
% SPDX-License-Identifier: Apache-2.0
    c = [1; 3; 5; 7];           % 4×1，已移除故障帧，单位为码
    I = [0; 1; 2; 3];           % 4×1，同一行的参考电流，单位 A
    X = [c ones(size(c))];      % 4×2，第一列乘增益，第二列乘偏置
    assert(rank(X) == 2, '请检查是否记录了不同的码值。');

    theta = X \ I;              % 2×1，增益 a（A/码）和偏置 b（A）
    pred = X*theta;             % 4×1，回代得到各行的预测电流
    residual = I - pred;        % 标定残差取参考减预测，单位 A
    peak = max(abs(residual));
    assert(all(abs(theta - [0.5; -0.5]) <= 1e-12), '参数与手算不符。');
    assert(peak <= 1e-12, '本组共线示例的残差过大。');

    % 直线只画在本次标定的码值范围内，坐标轴两端留出空白。
    figure('Name', 'P10 电流标定', 'NumberTitle', 'off');
    plot(c, pred, '-', c, I, 'o', 'LineWidth', 1.8, 'MarkerSize', 9);
    xlim([0 8]);
    ylim([-0.5 3.5]);
    grid on
    xlabel('码值 c');
    ylabel('电流 (A)');
    title('四个标定点与拟合直线');
    legend('拟合直线', '参考电流', 'Location', 'northwest');
    fprintf('P10_OK a=%.6g A/code b=%.6g A peakResidual=%.3g A\n', ...
        theta(1), theta(2), peak);
end
