function [blocks,outputs,logText] = check_symbols801()
% 无输出时复算整节。只取第一个输出时供图窗读取各段，不执行练习。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = inputs801_path(); %#ok<NASGU>
    notes = {
        'z 和整个式子都是符号量。尺寸只说明它是标量，末行才显示式子的内容。'
        '改写数值 t 后，式子没有变化。最后一行才用 t 的数值替换式中的符号。'
        '原式仍有 z。分数 q 仍属 sym，转换后的 y 才是 double。'
        '先代入时刻，系数仍未定。转换失败后再给系数，读出分数和数值。'
        '两行分数看起来一样。最后两行分别比较精确的有理数和双精度值。'
        '数值 u 保持 9。先固定输入，随后给定偏移量，末行是转为双精度后的值。'
    };
    expected = {
        'sym sym 1 1 z^2/3'
        '8 t t^2/3 t^2/3 4/3'
        'z^2/3 4/3 sym double 1.3333'
        '4*a CantConvertVariable 4/3 1.3333'
        'double 1/3 1/3 0 1'
        '9 b + 4/5 9/5 1.8000'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'symbols801.m'),notes,expected, ...
        '第二篇 P08.01　符号变量与表达式',nargout~=1,here);
    if nargout ~= 1
        fprintf('SYMBOLS801_OK sections=%d\n',numel(blocks))
    end
end
