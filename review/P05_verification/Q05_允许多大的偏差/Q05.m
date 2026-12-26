function Q05
%Q05 误差等于限值时也应通过，超出限值则整体不通过。
% SPDX-License-Identifier: Apache-2.0
    ref = [2 4 6];
    y = [2.25 3.5 6.25];
    tol = 0.25;
    ok = isequal(size(y), size(ref)) && all(abs(y-ref) <= tol, 'all');
    assert(isequal(size(y), size(ref)), '逐项比较前先核对尺寸。');
    eachOK = abs(y-ref) <= tol;
    assert(isequal(eachOK, [true false true]) && ~ok, '只应有中间一项超出限值。');
    fprintf('Q05_OK eachOK=%s ok=%d\n', mat2str(double(eachOK)), ok);
end
