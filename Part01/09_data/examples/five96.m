function [T,rule] = five96()
% 五帧模拟数据。保留原文，只在另一列写入甲路估计。
% SPDX-License-Identifier: Apache-2.0
    tag = ["0041";"0042";"0043";"0044";"0045"];
    ms = [0;2;3;6;8];
    A_mA = ["2";"NA";"8";"5";"9"];
    B_mA = ["5";"7";"0";"NA";"4"];
    rule.method = 'linear';
    rule.ends = 'none';
    x = str2double(A_mA);
    assert(isequal(isnan(x),A_mA == "NA"))
    [z,f] = fillmissing(x,rule.method, ...
        'SamplePoints',ms,'EndValues',rule.ends);
    est_mA = NaN(size(x));
    est_mA(f) = z(f);
    used = double(f);
    T = table(tag,ms,A_mA,B_mA,est_mA,used);
end
