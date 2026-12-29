function check_equations804(route,folder)
% check_equations804('numeric') 无需符号工具箱。可另指定尚不存在的图窗导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        route (1,:) char {mustBeMember(route,{'numeric','symbolic'})}
        folder (1,:) char = ''
    end
    restore = inputs801_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    if strcmp(route,'numeric')
        readCases = @check_numeric804;
        openLab = @numeric804_lab;
        name = 'numeric804';
    else
        readCases = @check_symbolic804;
        openLab = @symbolic804_lab;
        name = 'symbolic804';
    end
    if strcmp(route,'symbolic')
        assert(isempty(assumptions),'请在没有已有假设的独立会话中复算。')
        initial = digits;
    end
    [~,~,actual] = readCases();
    logPath = fullfile(fileparts(here),'assets',[name '.txt']);
    published = fileread(logPath,'Encoding','UTF-8');
    assert(strcmp(strrep(published,sprintf('\r\n'),newline),actual), ...
        '%s 的实测日志与随书文本不符。',name)
    check_data_lab(readCases,openLab,name,folder)
    if strcmp(route,'numeric')
        numericChecks()
    else
        assert(isempty(assumptions) && digits==initial)
        symbolicChecks()
        assert(isempty(assumptions) && digits==initial)
    end
    fprintf('EQUATIONS804_OK %s\n',route)
end

function numericChecks()
    blocks = check_numeric804();
    evalc(blocks(4).code);
    assert(isequal(x,[1;3]) && all(ok) && isequal(y(x),[1;1]))
    evalc(blocks(5).code);
    assert(all(abs(z.^2-4)<=1e-12) && abs(z(2)-2)<1e-12 && 2^2-4==0)
    evalc(blocks(6).code);
    assert(numel(u)==2 && all(abs(u-2)<1e-7) && all(abs(v.^2+4)<1e-12))
    testCapture(blocks(7).code)
    evalc(blocks(7).code);
    assert(isnan(R) && ~ok)
    for goalTest = [0 3 10/3 4 -1]
        src = strrep(blocks(7).code,'[3 0 4]',mat2str(goalTest,17));
        evalc(src);
        if goalTest>=0 && goalTest<=10/3
            assert(ok && abs(R-1000*goalTest/(5-goalTest))<1e-9)
        else
            assert(~ok && isnan(R))
        end
    end
    evalc(blocks(10).code);
    assert(basic(bad) && ~both(bad) && ~both([]))
    assert(all(err(other)<=1e-10) && ~basic(other) && ~both(other))
    assert(both(x) && isequal(size(x),[2 1]) && all(abs(x-[1;3])<1e-12))
    evalc(blocks(11).code);
    assert(ok && abs(R-1100)<1e-9)
end

function testCapture(src)
    % 只移动创建句柄的语句。单独调用，避免其他清单定义过 goal。
    definition = 'r = @(R) V(R)-goal;';
    src = strrep(src,definition,'');
    src = strrep(src,'for goal = [3 0 4]',[definition newline 'for goal = [3 0]']);
    failed = false;
    try
        evalc(src);
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:fzero:InvalidFunctionSupplied'))
        failed = true;
    end
    assert(failed && goal==3)
    goal = 3;
    evalc(src);
    assert(goal==0 && r(0)==-3 && ~ok && abs(R-1500)<1e-9)
end

function symbolicChecks()
    blocks = check_symbolic804();
    evalc(blocks(1).code);
    assert(isequal(size(s),[2 1]) && all(isAlways(d==0)))
    evalc(blocks(4).code);
    assert(isAlways(s>0) && isAlways(v<0) && numel(u)==2)
    assert(isempty(assumptions))
    evalc(blocks(5).code);
    assert(isempty(s))
    evalc(blocks(6).code);
    assert(isa(X,'double') && isequal(size(X),[2 1]))
    assert(all(abs(X-[pi/6;5*pi/6])<1e-12))
    evalc(blocks(7).code);
    assert(isequal(X,-2) && any(isAlways(d==0)))
    evalc(blocks(8).code);
    assert(ok && isa(X,'double'))
end
