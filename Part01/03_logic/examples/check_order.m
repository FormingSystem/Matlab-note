% 逐段复算 branch_order.m，另查条件的求值顺序和分支内的写入记录。
% SPDX-License-Identifier: Apache-2.0
check_book_order

function check_book_order
    source = fullfile(fileparts(mfilename('fullpath')),'branch_order.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==12 && isempty(strtrim(parts{1})))
    parts = parts(2:end);
    combined = '';
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [out,s] = run_section(parts{k});
        switch k
            case {1,2,3,5,6,7,8,9}
                check_score(k,s,85-5*(k==7))
            case 4
                assert(isequal([s.before s.x s.flag],[58 60 1]))
                assert(isequal(s.result,[58 60 1]))
            case {10,11,12}
                inputs = {[0 4],[0 4],[]};
                codes = [2 9 0];
                assert(isequal(s.v,inputs{k-9}) && s.code==codes(k-9))
        end
        fprintf('%s\n%s\n\n',title,strtrim(out))
        combined = [combined out]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(combined,'\s+',''),regexprep(run_whole(source),'\s+','')))
    disp('【变式】')
    test_scores(parts)
    test_update_and_nesting(parts)
    disp('【练习】')
    test_practice
    disp('ORDER_OK sections=12')
end

function out = run_whole(source)
    format short
    format compact
    out = evalc('run(source)');
end

function [out,s] = run_section(block,probe) %#ok<INUSD>
    % 每次单独调用，避免某段漏写的变量从上段继承。probe 仅供变式调用。
    format short
    format compact
    out = evalc(block);
    names = setdiff(who,{'out','block','probe'});
    s = struct();
    for index = 1:numel(names)
        s.(names{index}) = eval(names{index});
    end
end

function check_score(k,s,score)
    assert(s.score==score)
    pass = double(score>=60);
    top = double(score>=80);
    grade = pass + top;
    switch k
        case 1
            assert(isequal([s.passed s.top],[pass top]))
            assert(isequal(s.flags,[pass top]))
        case {2,3}
            if k==2
                expected = [pass grade pass+top];
            else
                expected = [2*top pass pass+top];
            end
            assert(isequal([s.mid s.level s.hits],expected))
            assert(isequal(s.trace,expected))
        case 5
            assert(s.level==pass)
        case 7
            assert(s.level==pass+(score>80))
        case {6,8,9}
            assert(s.level==grade)
    end
end

function [s,tests,writes] = observe(block)
    % 在副本中包装比较式和缩进的 level 赋值。未进入的表达式不会调用记录函数。
    tests = [];
    writes = [];
    block = regexprep(block,'score (>=?) (60|80)','probe($2,score $1 $2)');
    block = regexprep(block,'(?m)^([ \t]+)level = ([012]);','$1level = probe(0,$2);');
    [~,s] = run_section(block,@record);

    function value = record(threshold,value)
        if threshold==0
            writes(end+1) = value;
        else
            tests(end+1) = threshold;
        end
    end
end

function test_scores(parts)
    disp('求值一栏按执行次序列出门槛。写入只计分支内对 level 的赋值。')
    for score = [0 59 59.9 60 60.1 79.9 80 80.1 85 100]
        pass = score>=60;
        top = score>=80;
        lowFirst = [60 80];
        highFirst = [80 60];
        earned = [1 2];
        earned = earned([pass top]);
        for k = [1 2 3 5 6 7 8 9]
            block = regexprep(parts{k},'^score = \d+;',sprintf('score = %g;',score));
            [~,plain] = run_section(block);
            check_score(k,plain,score)
            [s,tests,writes] = observe(block);
            assert(isequal(s,plain))
            switch k
                case 1
                    assert(isequal(tests,lowFirst) && isempty(writes))
                    fprintf('score=%g → 【01】flags=%s\n',score,mat2str(s.flags))
                case {2,3}
                    if k==2
                        assert(isequal(tests,lowFirst) && isequal(writes(:),earned(:)))
                    else
                        assert(isequal(tests,highFirst) && isequal(writes(:),flipud(earned(:))))
                    end
                    assert(numel(writes)==s.hits)
                    fprintf('    【%02d】[mid level hits]=%s\n',k,mat2str(s.trace))
                otherwise
                    expected = s.level;
                    switch k
                        case 5
                            path = lowFirst(1:1+(~pass));
                        case 6
                            path = highFirst(1:1+(~top));
                        case 7
                            path = highFirst(1:1+(score<=80));
                        case {8,9}
                            path = lowFirst(1:1+pass);
                            if k==9 && top
                                expected = [1 2];
                            end
                    end
                    assert(isequal(tests,path) && isequal(writes,expected))
                    fprintf('    【%02d】求值=%s，写入=%s，level=%d\n', ...
                        k,mat2str(tests),mat2str(writes),s.level)
            end
        end
    end
end

function test_update_and_nesting(parts)
    [~,a] = run_section(parts{4});
    [~,b] = run_section(strrep(parts{4},'if x >= 60','if before >= 60'));
    assert(isequal(a.result,[58 60 1]) && isequal(b.result,[58 60 0]))
    fprintf('【04】[before x flag] 读 x 得 %s，读 before 得 %s\n', ...
        mat2str(a.result),mat2str(b.result))
    vectors = {[],[0 4],[3 4],[-1 4]};
    expected = [9 2 0;2 9 2;1 1 1;2 9 2];
    for j = 1:numel(vectors)
        v = vectors{j};
        codes = zeros(1,3);
        for k = 10:12
            block = regexprep(parts{k},'^v = [^;]+;',['v = ' mat2str(v) ';']);
            [~,s] = run_section(block);
            assert(isequal(s.v,v))
            codes(k-9) = s.code;
        end
        assert(isequal(codes,expected(j,:)))
        fprintf('v=%s → 【10】【11】【12】的 code 依次为 %s\n',mat2str(v),mat2str(codes))
    end
end

function test_practice
    disp('R1')
    expected = [3 3;4 8;4 8];
    for initial = 2:4
        x = initial;
        if x < 4
            x = x + 1;
        end
        mid = x;
        if x >= 4
            x = 2*x;
        end
        assert(isequal([mid x],expected(initial-1,:)))
        fprintf('x=%g → [mid x]=[%d %d]\n',initial,mid,x)
    end
    temperatures = [39.9 40 59.9 60 60.1];
    disp('R2')
    for t = temperatures
        if t >= 40
            k = 1;
        elseif t >= 60
            k = 2;
        else
            k = 0;
        end
        first = k;
        if t >= 60
            k = 2;
        elseif t >= 40
            k = 1;
        else
            k = 0;
        end
        assert(first==(t>=40) && k==(t>=40)+(t>=60))
        fprintf('t=%g → [原序 换序]=[%d %d]\n',t,first,k)
    end
    disp('P1')
    for t = temperatures
        warm = 0; hot = 0;
        if t >= 40
            warm = 1;
        end
        if t >= 60
            hot = 1;
        end
        assert(isequal([warm hot],double([t>=40 t>=60])))
        fprintf('t=%g → [warm hot]=[%d %d]\n',t,warm,hot)
    end
    disp('P2')
    for t = temperatures
        if t >= 60
            level = 2;
        elseif t >= 40
            level = 1;
        else
            level = 0;
        end
        assert(level==(t>=40)+(t>=60))
        fprintf('t=%g → level=%d\n',t,level)
    end
    disp('P3')
    inputs = {[],[0 4],[2 0],[3 4]};
    states = [-1 0 0 1];
    for j = 1:numel(inputs)
        v = inputs{j};
        if ~isempty(v)
            if all(v>0)
                state = 1;
            else
                state = 0;
            end
        else
            state = -1;
        end
        assert(state==states(j))
        fprintf('v=%s → state=%d\n',mat2str(v),state)
    end
end
