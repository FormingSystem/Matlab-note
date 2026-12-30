function fig = implicit305b_lab(number,visibility)
% 只执行所选单段，切换后清空旧结果。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    restore = derivatives301_path(); %#ok<NASGU>
    fig = data_lab(check_implicit305b(),'3.5 练习 I37～I67','implicit305b.m', ...
        number,visibility,fileparts(mfilename('fullpath')));
end
