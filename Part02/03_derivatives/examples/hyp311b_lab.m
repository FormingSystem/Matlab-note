function fig = hyp311b_lab(number,visibility)
% 只执行当前选中的一段。切换编号时清空旧回显。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = derivatives301_path(); %#ok<NASGU>
    fig = data_lab(check_hyp311b(),'3.11　双曲求导练习','hyp311b.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
