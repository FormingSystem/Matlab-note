function fig = time_lab(number,visibility)
% 输入 time_lab(1)，选好清单，预测回显，再单击“运行本例”。
% 左侧保留打开图窗时读入的源码。修改 timing94.m 后请重新打开图窗。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = data_lab(check_timing94(),'9.4　时间与采样计划','timing94.m',number,visibility);
end
