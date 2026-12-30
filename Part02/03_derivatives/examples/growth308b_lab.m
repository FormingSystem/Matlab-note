function fig = growth308b_lab(number,visibility)
% 只执行所选单段，切换后清空旧结果。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = derivatives301_path(); %#ok<NASGU>
    fig = data_lab(check_growth308b(),'3.8 练习 Z14～Z22','growth308b.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
