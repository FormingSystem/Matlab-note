function [state,output] = loop_run(sectionText,source)
% 在独立工作区执行已核对的教材清单或脚本，保留回显的原始空格。
% SPDX-License-Identifier: Apache-2.0
    original = format;
    restore = onCleanup(@() format(original));
    format short
    format compact
    if nargin==1
        source = '';
    end
    [state,output] = execute(sectionText,source);
end

function [loopState,loopOutput] = execute(loopCode,loopFile)
    if ~isempty(loopFile)
        loopCode = 'run(loopFile);';
    end
    loopOutput = evalc(loopCode);
    % 纯文本控件保留帮助链接的类型名，去掉命令行窗口附加的链接标记。
    loopOutput = regexprep(loopOutput,'<a href="matlab:helpPopup[^>]*>([^<]*)</a>','$1');
    % 先取全部变量，避免用检查程序的循环下标覆盖教材里的同名变量。
    loopNames = setdiff(who,{'loopCode','loopFile','loopOutput'});
    loopState = cell2struct(eval(['{' strjoin(loopNames,',') '}']),loopNames,2);
end
