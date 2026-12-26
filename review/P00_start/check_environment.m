function check_environment
%CHECK_ENVIRONMENT 检查基础 MATLAB 会话、矩阵运算与断言。
% SPDX-License-Identifier: Apache-2.0
% 用固定输入避免依赖基础工作区中的变量、随机数和外部文件。
    fprintf('MATLAB %s (%s)\n', version('-release'), computer('arch'));
    coefficients = [1 2; 3 4];
    weights = [1; 2];
    result = coefficients * weights;
    assert(isequal(result, [5; 11]), 'matlab_note:unexpected_result', ...
        '期望得到两行一列的 [5; 11]，请核对输入和运行的文件。');
    fprintf('MATLAB_NOTE_OK result=[%d; %d]\n', result(1), result(2));
end
