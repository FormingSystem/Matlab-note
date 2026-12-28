function fig = review_function_lab(number,visibility)
% 运行 review_function_lab 或 review_function_lab(2)。选好清单，先读文件与调用，再单击“运行本例”。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    fig = call_lab(review_function_cases(),'第 7 章　复习',number,visibility);
end
