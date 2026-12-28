function fig = algebra802_lab(number,visibility)
% 使用没有旧符号假设的独立练习会话。只执行当前选中的一段。切换编号时清空旧回显。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = inputs801_path(); %#ok<NASGU>
    fig = data_lab(check_algebra802(),'精确量与化简','algebra802.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
