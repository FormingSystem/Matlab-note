function check_precision803_lab(folder)
% 在独立练习会话中复验符号清单、教学图窗、配对结果和精度恢复。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    restore = inputs801_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    assert(isempty(assumptions),'请在没有预设符号条件的独立会话里复验。')
    initial = digits;
    guard = onCleanup(@() digits(initial)); %#ok<NASGU>
    [blocks,~,actual] = check_precision803();
    logPath = fullfile(fileparts(here),'assets','precision803.txt');
    published = fileread(logPath,'Encoding','UTF-8');
    assert(strcmp(strrep(published,sprintf('\r\n'),newline),actual), ...
        '实测日志与随书版本不同，请核对版本、显示顺序与代数结果。')
    check_data_lab(@check_precision803,@precision803_lab,'precision803',folder)
    assert(isempty(assumptions),'图窗运行后仍有符号假设。')
    assert(digits == initial)
    checkColumn(blocks(17).code)
    checkRecovery(blocks(9).code)
    checkRecovery(blocks(18).code)
    checkPrecision()
end

function checkColumn(source)
    % 验证清单真正写入的列向量，不能只核对 disp 的文字方向。
    evalc(source);
    assert(isa(D,'sym') && isequal(size(D),[3 1]))
    assert(isequal(double(D),[1;2;2]))
end

function checkRecovery(source)
    % 仅在内存中的副本插入故障，核对退出路径不会吞掉错误或改变默认精度。
    initial = digits;
    guard = onCleanup(@() digits(initial)); %#ok<NASGU>
    digits(27)
    injected = strrep(source,['try' newline], ...
        ['try' newline 'error(''precision803:probe'',''probe'')' newline]);
    try
        evalc(injected);
    catch problem
        assert(strcmp(problem.identifier,'precision803:probe') && digits == 27)
        return
    end
    error('未观察到清单重新抛出的测试错误。')
end

function checkPrecision()
    syms x y
    F = x^2-y;
    A = subs(F,[x y],[y 2]);
    B = subs(subs(F,x,y),y,2);
    C = subs(subs(F,y,2),x,y);
    assert(isequal(A,C) && isAlways(A == y^2-2) && isAlways(B == 2))
    assert(isequal(symvar(A),y) && isempty(symvar(B)))
    for order = perms(1:3).'
        frame = [8 3 5];
        u = [4 7 2];
        v = [6 4 1];
        [ok,k] = ismember(frame,frame(order));
        assert(all(ok))
        values = v(order);
        result = subs(F,{x,y},{u,values(k)});
        assert(isequal(double(result.'),[10;45;3]))
    end
    original = digits;
    guard = onCleanup(@() digits(original)); %#ok<NASGU>
    digits(40)
    base = sym(10)^16;
    top = base + 1;
    ref = (top-base)/7;
    assert(double(top) == double(base))
    err = abs(sym(double(ref),'f')-ref);
    assert(isAlways(err>0) && isAlways(err<sym(10)^(-16)))
    assert(isequal(vpa(ref),vpa(ref,40)))
    digits(original)
    assert(digits == original)
    disp('PRECISION803_CASES_OK')
end
