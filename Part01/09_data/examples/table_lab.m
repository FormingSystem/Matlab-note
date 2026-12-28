function fig = table_lab(number,visibility)
% 输入 table_lab(1)，选好清单，预测回显，再单击“运行本例”。
% 左侧保留打开图窗时读入的源码。修改 tables92.m 后请重新打开图窗。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = data_lab(check_tables92(),'9.2　表的创建与索引','tables92.m',number,visibility);
end
