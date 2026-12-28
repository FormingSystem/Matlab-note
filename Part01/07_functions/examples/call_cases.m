function cases = call_cases(filename,notes)
% 从随书脚本读取编号与调用。每段的“文件”行指向左栏显示的脚本或函数。
% SPDX-License-Identifier: Apache-2.0
    assert(any(strcmp(filename,{'function_calls.m','argument_calls.m','scope_calls.m','handle_calls.m','pass_calls.m','guard_calls.m','function_review.m'})),'请选择本章提供的清单脚本。')
    base = fileparts(mfilename('fullpath'));
    script = fileread(fullfile(base,filename),'Encoding','UTF-8');
    script = strrep(script,sprintf('\r\n'),newline);
    [head,body] = regexp(script,'(?m)^%% ([^\n]+)\n% 文件 (\w+\.m)\n','tokens','split');
    assert(~isempty(head) && isempty(body{1}) && numel(notes)==numel(head), ...
        '请检查清单号、文件名和读图提示。')
    cases = repmat(struct('label','','file','','source','','call','','note',''),numel(head),1);
    for n = 1:numel(head)
        c = head{n};
        assert(startsWith(c{1},sprintf('【%02d】',n)))
        text = fileread(fullfile(base,c{2}),'Encoding','UTF-8');
        cases(n).label = c{1};
        cases(n).file = c{2};
        cases(n).source = strtrim(strrep(text,sprintf('\r\n'),newline));
        % 试错行在整份脚本中保留为注释，图窗逐段运行时单独启用。
        cases(n).call = regexprep(strtrim(body{n+1}),'(?m)^%! ','');
        cases(n).note = notes{n};
        assert(~isempty(cases(n).source) && ~isempty(cases(n).call) && ~isempty(cases(n).note), ...
            '第 %d 段缺少源码、调用或读图提示。',n)
    end
end
