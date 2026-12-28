function fig = import_lab(number,visibility)
% 输入 import_lab(1)，选好清单，预测回显，再单击“运行本例”。
% 左栏在开窗时读取 imports93.m。每次运行从同一目录重新读取数据文件。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = data_lab(check_imports93(),'9.3　CSV 与 Excel 导入','imports93.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
