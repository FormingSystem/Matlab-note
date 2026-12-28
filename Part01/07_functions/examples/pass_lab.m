function fig = pass_lab(number,visibility)
% 运行 pass_lab 或 pass_lab(2)。选好清单，先读文件与调用，再单击“运行本例”。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = call_lab(pass_cases(),'7.5　传入函数',number,visibility);
end
