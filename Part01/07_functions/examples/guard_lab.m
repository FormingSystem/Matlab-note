function fig = guard_lab(number,visibility)
% 运行 guard_lab 或 guard_lab(2)。选好清单，先读文件与调用，再单击“运行本例”。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = call_lab(guard_cases(),'7.7　输入检查',number,visibility);
end
