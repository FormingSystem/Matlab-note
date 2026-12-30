function fig = growth308_lab(number,visibility)
% 只执行当前选中的一段。切换编号时清空旧回显。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = derivatives301_path(); %#ok<NASGU>
    fig = data_lab(check_growth308(),'3.8 增长与衰减','growth308.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
