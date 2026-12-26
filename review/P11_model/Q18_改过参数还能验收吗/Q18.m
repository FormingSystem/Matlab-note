function Q18
%Q18 复算两版模型的三份报告。基础 MATLAB R2026b，double。
% SPDX-License-Identifier: Apache-2.0
    v1 = [0.5; -0.5];           % 2×1，依次为增益（A/码）、偏置（A）
    v2 = [0.5; -0.125];
    limit = 0.25;               % 本题规定的最大绝对误差，单位 A

    % 甲批用于评价 V1，又参与了 V2 的选择。
    XA = [2 1; 6 1];            % 每行放一个码值和常数 1
    refA = [0.875; 2.875];      % 2×1，参考电流，单位 A
    predA1 = XA*v1;
    predA2 = XA*v2;
    assert(isequal(predA1, [0.5; 2.5]) && isequal(predA2, refA));

    % 乙批在 V2 冻结之后才首次使用。
    XB = [4 1; 5 1];
    refB = [1.625; 2.625];
    predB2 = XB*v2;
    assert(isequal(predB2, [1.875; 2.375]));

    % 数值判断可由程序复算。数据使用顺序需对照题目中的操作记录。
    peaks = [max(abs(predA1-refA)) max(abs(predA2-refA)) max(abs(predB2-refB))];
    pass = peaks <= limit;
    assert(isequal(peaks, [0.375 0 0.25]) && isequal(pass, [false true true]));
    % 变式。若用乙批挑选最大绝对误差更小的版本，乙批就成了选版数据。
    peakB1 = max(abs(XB*v1 - refB));
    assert(peakB1 == 0.625 && peaks(3) < peakB1);
    fprintf('Q18_OK peaks=%s A pass=[%d %d %d]\n', mat2str(peaks), pass);
end
