function fig = symbol208_lab(number,visibility)
% 只执行当前选中的一段。切换编号时清空旧回显。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = limits902_path(); %#ok<NASGU>
    fig = data_lab(check_symbol208(),'导函数（符号选读）','symbol208.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
