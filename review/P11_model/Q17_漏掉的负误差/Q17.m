function Q17
%Q17 追踪最大绝对误差落在哪一行。基础 MATLAB R2026b，double。
% SPDX-License-Identifier: Apache-2.0
    c = [2; 4; 6];                    % 3×1，码值
    ref = [0.625; 1.25; 2.875];      % 3×1，参考电流，单位 A
    limit = 0.25;                     % 本题规定的上限，单位 A
    pred = 0.5*c - 0.5;
    err = pred - ref;
    assert(isequal(pred, [0.5; 1.5; 2.5]));
    assert(isequal(err, [-0.125; 0.25; -0.375]));

    signedMax = max(err);
    avgAbs = sum(abs(err))/3;
    [peak, row] = max(abs(err));
    pass = peak <= limit;
    assert(signedMax == 0.25 && avgAbs == 0.25);
    assert(peak == 0.375 && row == 3 && c(row) == 6 && ~pass);

    % 第三行参考值降低，两个绝对误差并列最大。
    ref(3) = 2.75;
    magnitudes = abs(pred - ref);
    [tiePeak, first] = max(magnitudes);
    assert(tiePeak == limit && first == 2);
    assert(isequal(magnitudes == tiePeak, [false; true; true]));
    fprintf('Q17_OK peak=%.3f A row=%d code=%d pass=%d tieFirst=%d\n', ...
        peak, row, c(row), pass, first);
end
