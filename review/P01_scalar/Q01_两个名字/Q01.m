function Q01
%Q01 核对不同大小写的变量和同名赋值。
% SPDX-License-Identifier: Apache-2.0
    x = 2;
    X = 6;
    x = X-x;
    assert(x == 4 && X == 6, '第三行只应更新小写 x。');
    q = (X+x)/(X-x);
    assert(isequal(q, 5), '分子和分母应分别为 10 和 2。');
    fprintf('Q01_OK x=%g X=%g q=%g\n', x, X, q);
end
