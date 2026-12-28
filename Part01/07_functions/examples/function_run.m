function [out,id,state] = function_run(code)
% 仅在独立工作区中运行已核对的随书调用清单，保留出错前的显示。
% SPDX-License-Identifier: Apache-2.0
    old = format;
    reset = onCleanup(@() format(old));
    format short
    format compact
    [out,id,state] = capture(code);
    % 中文 R2026b 的 help 回显可能附带加粗标签，纯文本控件只显示帮助内容。
    out = regexprep(out,'<strong>([^<]*)</strong>','$1');
    out = regexprep(out,'[\r\n]+$','');
end

function [trialText,trialId,trialState] = capture(trialCode)
    trialId = '';
    trialText = evalc('try, eval(trialCode); catch trialError, trialId = trialError.identifier; disp(trialId); end');
    names = setdiff(who,{'trialCode','trialId','trialError','trialText'});
    trialState = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
end
