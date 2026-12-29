function check_algebra802_lab(folder)
% 在独立练习会话中复验符号清单、教学图窗和原式限制。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    restore = inputs801_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    assert(isempty(assumptions),'请在没有预设符号条件的独立会话里复验。')
    [~,~,actual] = check_algebra802();
    logPath = fullfile(fileparts(here),'assets','algebra802.txt');
    published = fileread(logPath,'Encoding','UTF-8');
    assert(strcmp(strrep(published,sprintf('\r\n'),newline),actual), ...
        '实测日志与随书版本不同，请核对版本、显示顺序与代数结果。')
    check_data_lab(@check_algebra802,@algebra802_lab,'algebra802',folder)
    assert(isempty(assumptions),'图窗运行后仍有符号假设。')
    checkAlgebra()
end

function checkAlgebra()
    syms x
    for k = [-2 1 3]
        for r = [-1 0 2]
            P = k*(x-r)^2*(x+3);
            F = factor(expand(P));
            assert(isrow(F) && isAlways(expand(prod(F)-P)==0))
        end
    end
    N = x^2 - 1;
    D = x - 1;
    S = simplify(N/D);
    assert(isAlways(subs(D,x,1)==0) && isAlways(subs(S,x,1)==2))
    for t = [-2 0 2 4]
        assert(isAlways(subs(N,x,t)==subs(S,x,t)*subs(D,x,t)))
    end
    assume(x > 0)
    old = simplify(sqrt(x^2));
    assume(x,'real')
    fresh = simplify(sqrt(x^2));
    assume(x,'clear')
    assert(isempty(assumptions(x)))
    assert(isAlways(subs(old,x,-2)==-2) && isAlways(subs(fresh,x,-2)==2))
    disp('ALGEBRA802_CASES_OK')
end
