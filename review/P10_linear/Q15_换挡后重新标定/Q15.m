function Q15
%Q15 比较两端定线和三点最小二乘。基础 MATLAB R2026b，double。
% SPDX-License-Identifier: Apache-2.0
    c = [2; 6; 10];                 % 3×1，码值
    I = [0; 1.75; 2];              % 3×1，参考电流，单位 A
    X = [c ones(size(c))];         % 3×2，两列分别对应增益和偏置
    tol = 1e-12;                   % 仅用来核对本题手算值

    % 先用首尾两行确定直线，再让全部三行给这条线打分。
    a = (I(3)-I(1)) / (c(3)-c(1));
    ends = [a; I(1)-a*c(1)];
    rEnds = I - X*ends;
    costEnds = sum(rEnds.^2);
    assert(isequal(ends, [0.25; -0.5]) && costEnds == 0.5625);

    % 每行权重相同，左除用全部三行求解。
    theta = X \ I;
    pred = X*theta;
    residual = I - pred;
    cost = sum(residual.^2);
    assert(isequal(size(X), [3 2]) && isequal(size(theta), [2 1]));
    assert(all(abs(theta - [0.25; -0.25]) <= tol));
    assert(all(abs(pred - [0.25; 1.25; 2.25]) <= tol));
    assert(all(abs(residual - [-0.25; 0.5; -0.25]) <= tol));
    assert(abs(cost - 0.375) <= tol && cost < costEnds);

    % 中间读数回到 1 A，三点共线。
    I(2) = 1;
    lined = X \ I;
    assert(all(abs(lined - ends) <= tol) && all(abs(X*lined - I) <= tol));
    fprintf('Q15_OK a=%.2f b=%.2f SSE_ends=%.4f SSE_fit=%.4f\n', ...
        theta(1), theta(2), costEnds, cost);
end
