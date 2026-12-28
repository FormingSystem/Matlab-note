% 逐段复算 choose_path.m，对照整份回显，另查未赋值路径、数组条件和短路求值。
% SPDX-License-Identifier: Apache-2.0
check_book_choice

function check_book_choice
    source = fullfile(fileparts(mfilename('fullpath')),'choose_path.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==15 && isempty(strtrim(parts{1})))
    parts = parts(2:end);
    trace = '';
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [out,vars] = run_section(parts{k});
        check_section(k,vars)
        fprintf('%s\n%s\n\n',title,strtrim(out))
        trace = [trace out]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(trace,'\s+',''),regexprep(run_whole(source),'\s+','')))
    disp('【反例】')
    test_failures
    disp('【变式】')
    test_paths(parts)
    test_conditions(parts)
    disp('【练习】')
    test_practice
    disp('CHOICE_OK sections=15')
end

function out = run_whole(source)
    format short
    format compact
    out = evalc('run(source)');
end

function [out,vars] = run_section(block)
    % 每次使用独立工作区。保留清单中的变量 code，避免与形参同名。
    format short
    format compact
    out = evalc(block);
    names = setdiff(who,{'out','block'});
    vars = struct();
    for index = 1:numel(names)
        vars.(names{index}) = eval(names{index});
    end
end

function check_value(actual,expected)
    assert(strcmp(class(actual),class(expected)) && isequaln(actual,expected))
end

function check_section(k,s)
    switch k
        case {1,2,3}
            expected = [2 4 5;0 9 10;0 9 5];
            check_value(s.n,double(k==1))
            check_value([s.y s.z s.q],expected(k,:))
            check_value(s.result,expected(k,:))
            if k == 2
                check_value(s.positive,false)
            end
        case 4
            check_value(s.n,0)
            check_value(s.saveFlag,0)
        case 5
            check_value(s.n,0)
            check_value(s.saveFlag,1)
            check_value([s.first s.second],[1 1])
        case 6
            check_value(s.ok,[true false true])
            check_value(s.every,false)
            check_value(s.action,"报告失败")
        case 7
            check_value(s.n,NaN)
            check_value(s.kind,"零")
        case 8
            check_value(s.n,NaN)
            check_value(s.kind,"缺测")
        case 9
            check_value(s.n,0)
            check_value(s.k,9)
        case 10
            check_value(s.v,[])
            check_value(s.code,0)
        case 11
            check_value(s.v,[1 0])
            check_value(s.route,0)
        case 12
            check_value(s.v,[])
            check_value(s.paths,[0 1 0])
        case 13
            check_value(s.M,[1 0;0 0])
            check_value(s.cols,[true false])
            check_value(s.whole,true)
            check_value(s.paths,[0 1])
        case 14
            check_value(s.v,[])
            check_value(s.paths,[0 1])
        case 15
            check_value(s.v,[])
            check_value(s.ready,false)
            check_value(s.skip,true)
            check_value(s.code,0)
    end
end

function test_failures
    missing = {'MATLAB:UndefinedFunction','MATLAB:refClearedVar'};
    badIndex = {'MATLAB:badsubscript'};
    expect_error('E1',sprintf(['n = 0;\ny = 0; z = 9;\nclear q\nif n > 0\n' ...
        '    y = n + 1;\n    z = 2*y;\n    q = z + 1;\nend\nresult = [y z q]']), ...
        'q',missing)
    expect_error('E2',sprintf(['clear saveFlag\nn = 0;\nif n > 0\n' ...
        '    saveFlag = 1;\nend\nsecond = saveFlag']),'saveFlag',missing)
    expect_error('E3',sprintf('v = [];\nready = ~isempty(v) & v(1) > 0'),'ready',badIndex)
    expect_error('E4',sprintf('v = [];\nskip = isempty(v) | v(1) <= 0'),'skip',badIndex)
end

function expect_error(label,block,name,expected)
    % 每条错误清单单独执行。只在本次调用中检查变量是否存在。
    try
        evalc(block);
    catch issue
        assert(ismember(issue.identifier,expected),'%s 实际错误标识为 %s',label,issue.identifier)
        assert(exist(name,'var')==0)
        message = regexprep(issue.message,'<a\s[^>]*>|</a>','');
        fprintf('%s\n%s\n%s\n%s\n\n',label,block,issue.identifier,strtrim(message))
        return
    end
    error('check:NoError','%s 没有触发预期错误',label)
end

function s = change_input(block,original,replacement)
    % 只替换开头的输入，继续执行随书清单中的判断、赋值和块外语句。
    assert(startsWith(block,original))
    [~,s] = run_section([replacement block(numel(original)+1:end)]);
end

function test_paths(parts)
    % 与 E1、E2 对照，检查假路径上可读的旧值。
    [~,a] = run_section([parts{3} newline 'present = exist(''q'',''var'');']);
    [~,b] = run_section([parts{5} newline 'present = exist(''saveFlag'',''var'');']);
    assert(a.present==1 && a.q==5 && b.present==1 && b.saveFlag==1)
    fprintf('有旧值时，n=0 → q=%d，saveFlag=%d\n',a.q,b.saveFlag)
    for n = [1 0]
        inputLine = sprintf('n = %d;',n);
        direct = change_input(parts{1},'n = 1;',inputLine);
        stored = change_input(parts{2},'n = 0;',inputLine);
        twoWay = change_input(parts{4},'n = 0;',inputLine);
        check_value(stored.positive,n>0)
        check_value(direct.result,stored.result)
        check_value(twoWay.saveFlag,n)
        fprintf('n=%d → [y z q]=%s，两路都赋值时 saveFlag=%d\n',n,mat2str(direct.result),twoWay.saveFlag)
    end
    for data = {[1 1 1],[]}
        x = data{1};
        s = change_input(parts{6},'ok = [1 0 1]', ['ok = ' mat2str(x)]);
        check_value(s.every,~isempty(x))
        if isempty(x)
            check_value(s.action,"报告失败")
        else
            check_value(s.action,"保存")
        end
        fprintf('%s → every=%d，action="%s"\n',mat2str(x),s.every,s.action)
    end
    inputs = [-1 0 1 NaN];
    before = ["负数" "零" "正数" "零"];
    after = ["负数" "零" "正数" "缺测"];
    disp('n → 把剩余情况当作零，单独检查零')
    for k = 1:numel(inputs)
        inputLine = sprintf('n = %g;',inputs(k));
        a = change_input(parts{7},'n = NaN;',inputLine);
        b = change_input(parts{8},'n = NaN;',inputLine);
        check_value(a.kind,before(k))
        check_value(b.kind,after(k))
        fprintf('%g → "%s"，"%s"\n',inputs(k),a.kind,b.kind)
    end
end

function test_conditions(parts)
    disp('v → if v 的 route，先检查 isempty(v) 再判断首项的 code')
    inputs = {[],[1 0],[1 2],-2,0};
    routes = [0 0 1 1 0];
    codes = [0 1 1 2 2];
    expected = [0 1;1 0;1 0;0 1;0 1];
    for k = 1:numel(inputs)
        v = inputs{k};
        inputLine = ['v = ' mat2str(v) ';'];
        multi = change_input(parts{10},'v = [];',inputLine);
        direct = change_input(parts{11},'v = [1 0];',inputLine);
        check_value(direct.route,routes(k))
        check_value(multi.code,codes(k))
        fprintf('%s → %d，%d\n',mat2str(v),direct.route,multi.code)
        guarded = change_input(parts{14},'v = [];',inputLine);
        stored = change_input(parts{15},'v = [];',inputLine);
        check_value(guarded.paths,expected(k,:))
        check_value([stored.ready stored.skip],logical(expected(k,:)))
        check_value(stored.code,guarded.paths(1))
        fprintf('    条件中的 [a b]=%s，先用 && 和 || 得到 [ready skip]=[%d %d]\n', ...
            mat2str(guarded.paths),stored.ready,stored.skip)
    end
end

function test_practice
    disp('R1')
    y = 3;
    for n = [1 0]
        if n > 0
            y = 2*n;
        end
        q = y+1;
        check_value([y q],[2 3])
        fprintf('连续运行 n=%d → [y q]=[%d %d]\n',n,y,q)
    end
    y = 3; n = 0;
    if n > 0
        y = 2*n;
    end
    q = y+1;
    check_value([y q],[3 4])
    fprintf('从 y=3 开始 n=%d → [y q]=[%d %d]\n',n,y,q)

    disp('R2')
    M = [1 0;0 1];
    a = 0; b = 0; c = 0; d = 0;
    if M
        a = 1;
    end
    if any(M)
        b = 1;
    end
    if all(M,2)
        c = 1;
    end
    if any(M,'all')
        d = 1;
    end
    check_value(any(M),[true true])
    check_value(all(M,2),[false;false])
    check_value([a b c d],[0 1 0 1])
    fprintf('M、any(M)、all(M,2)、any(M,''all'') 的进入标记为 [%d %d %d %d]\n',a,b,c,d)

    disp('P1')
    for x = [-3 0 3]
        if x ~= -3
            fprintf('x=%d\n',x)
        end
        if x < 0
            mag = -x;
        else
            mag = x;
        end
        mag
        check_value(mag,abs(x))
    end

    disp('P2')
    temperatures = [30 9 10 29 NaN];
    levels = [2 0 1 1 -1];
    for k = 1:numel(temperatures)
        t = temperatures(k);
        if k > 1
            fprintf('t=%g\n',t)
        end
        if isnan(t)
            level = -1;
        elseif t < 10
            level = 0;
        elseif t < 30
            level = 1;
        else
            level = 2;
        end
        level
        check_value(level,levels(k))
    end

    disp('P3')
    vectors = {[4 0],[],[0 4],[4 3]};
    states = [1 -1 0 2];
    for k = 1:numel(vectors)
        v = vectors{k};
        if k > 1
            fprintf('v=%s\n',mat2str(v))
        end
        if isempty(v)
            state = -1;
        elseif v(1) <= 0
            state = 0;
        elseif all(v>0)
            state = 2;
        else
            state = 1;
        end
        state
        check_value(state,states(k))
    end
end
