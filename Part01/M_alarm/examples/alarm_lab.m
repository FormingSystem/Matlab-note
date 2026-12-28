function fig = alarm_lab(number,visibility)
% 输入 alarm_lab(1)，选好清单，预测回显，再单击“运行本例”。
% 左侧保留打开图窗时读入的源码。修改 alarm_steps.m 后请重新打开图窗。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restorePath = alarm_helpers(); %#ok<NASGU>
    fig = data_lab(check_alarm_steps(),'综合实验　首次报警','alarm_steps.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
