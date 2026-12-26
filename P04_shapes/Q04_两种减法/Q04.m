function Q04
%Q04 先算行列之间的全部差值，再检查转置后的尺寸错误。
% SPDX-License-Identifier: Apache-2.0
    a = [2; 5; 9];
    b = [1 4];
    delta = a-b;
    assert(isequal(delta, [1 -2; 4 1; 8 5]), '应得到三行两列的差值。');

    % 只接受本例在 MATLAB R2026b 上出现的尺寸错误。
    try
        unexpected = a.'-b;
    catch err
        if ~strcmp(err.identifier, 'MATLAB:sizeDimensionsMustMatch')
            rethrow(err);
        end
        fprintf('Q04_OK delta=%s error=%s\n', mat2str(delta), err.identifier);
        return
    end
    error('Q04:unexpectedResult', '三列减两列应报错，实际得到 %s。', mat2str(unexpected));
end
