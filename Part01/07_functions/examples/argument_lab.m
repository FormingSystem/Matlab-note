function fig = argument_lab(number,visibility)
% 运行 argument_lab 或 argument_lab(2)。选好清单，先读文件与调用，再单击“运行本例”。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = call_lab(argument_cases(),'7.2　函数参数',number,visibility);
end
