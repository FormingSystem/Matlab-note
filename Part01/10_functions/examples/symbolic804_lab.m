function fig = symbolic804_lab(number,visibility)
% 只执行当前选中的一段。切换编号时清空旧回显。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = inputs801_path(); %#ok<NASGU>
    fig = data_lab(check_symbolic804(),'符号方程与变精度解','symbolic804.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
