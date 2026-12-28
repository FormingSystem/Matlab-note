function [state,output,issues] = index_run(sectionText,source)
% 每次在独立工作区复算本章的一节，或连跑整份受信任的教材脚本。
% SPDX-License-Identifier: Apache-2.0
    format short
    format compact
    if nargin==2
        output = evalc('run(source);');
    else
        output = evalc(sectionText);
    end
    names = setdiff(who,{'sectionText','source','output'});
    state = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    issues = struct('line',{},'identifier',{},'message',{});
    if nargin==2
        return
    end
    % 试错语句在清单末尾，沿用该节的变量，失败后留下证据。
    tests = regexp(sectionText,'(?m)^% 试错：([^\r\n]+)','tokens');
    for idx = 1:numel(tests)
        line = tests{idx}{1};
        try
            evalc(line);
        catch problem
            issues(idx) = struct('line',line,'identifier',problem.identifier, ...
                'message',problem.message);
            assert(isequaln(state.A,A),'失败后 A 的内容发生了变化。')
            continue
        end
        error('清单中的试错语句意外成功。')
    end
end
