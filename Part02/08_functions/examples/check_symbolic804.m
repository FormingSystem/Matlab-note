function [blocks,outputs,logText] = check_symbolic804()
% 无输出时复算整节。只取第一个输出时供图窗读取各段，不执行练习。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = inputs801_path(); %#ok<NASGU>
    notes = {
        '依次读解、类型、尺寸与两项精确残差。分号隔开列向量中的两行。'
        '前两行分别求 x 和 a。末行传入左端减右端的表达式，仍求 x。'
        '先允许复数，再要求实数，紧接着检查是否为空。末行把右端改为正数。'
        '从上往下是原假设、精确解、两次近似求解和清理检查。负区间也能给出负根。'
        '按区间顺序列出角度（rad）。第一行只有一个值，末行的空数组表示本次未找到。'
        '先看两种数的类型和交付列的尺寸。末两行各对应一个角，1 表示正弦值与目标之差的绝对值不超过 1e-12。'
        '首行每对数是候选值和原分母。下面是保留的解、交付值与原式验收。'
        '两角的单位为 rad。末行检查尺寸、原式残差和与已知角的偏差。'
    };
    expected = {
        '[2 - 2^(1/2); 2^(1/2) + 2] sym 2 1 [0; 0]'
        '[-a^(1/2); a^(1/2)] x^2 [-a^(1/2); a^(1/2)]'
        '[-2i; 2i] [] 1 [-2; 2]'
        '0 < x 2^(1/2) [-1.4142136; 1.4142136] -1.4142136 1'
        '2.617993878 0.5235987756 2.617993878 []'
        'sym double 2 1 1 1'
        '[-2, -4; 2, 0] -2 -2 1'
        '1.0472 5.2360 1'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'symbolic804.m'),notes,expected, ...
        '第二篇 P08.04　符号方程与变精度解',nargout~=1,here);
    if nargout ~= 1
        fprintf('SYMBOLIC804_OK sections=%d\n',numel(blocks))
    end
end
