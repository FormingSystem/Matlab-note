function fig = transform103_lab(number,visibility)
% 只执行当前选中的一段。切换编号时清空旧回显。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = domain901_path(); %#ok<NASGU>
    fig = data_lab(check_transform103(),'函数的变换与复合','transform103.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
