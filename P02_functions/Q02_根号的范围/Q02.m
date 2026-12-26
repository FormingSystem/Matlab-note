function Q02
%Q02 先检查根号内的数，再比较加法放在根号外的结果。
% SPDX-License-Identifier: Apache-2.0
    a = -3;
    inside = (a-2)^2 + 11;
    y = sqrt(inside);
    outside = sqrt((a-2)^2) + 11;
    assert(isequal(inside, 36) && isequal(y, 6), '请核对平方的底数和根号的范围。');
    assert(isequal(outside, 16), '把 11 移到根号外应得到 16。');
    fprintf('Q02_OK inside=%g y=%g outside=%g\n', inside, y, outside);
end
