% 独立复算 4.1 的十段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_formula

function check_book_formula
    source = fullfile(fileparts(mfilename('fullpath')),'write_formula.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==10 && isempty(strtrim(parts{1})))
    combined = '';
    finalValues = struct();
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [s,transcript] = run_section(parts{k+1});
        check_values(k,s)
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
        % 重名变量以最后一次赋值为准，其余变量应保留原值。
        names = fieldnames(s);
        for j = 1:numel(names)
            finalValues.(names{j}) = s.(names{j});
        end
    end
    [actual,output] = run_section('',source);
    assert(isequal(orderfields(actual),orderfields(finalValues)))
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    check_underflow
    check_exercises
    disp('FORMULA_OK sections=10')
end

function [data,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 一次性读出变量，避免使用循环下标覆盖【08】的 k。
    names = setdiff(who,{'block','source','transcript'});
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    assert(all(structfun(@(v) isa(v,'double') && isreal(v),data)))
end

function check_values(k,s)
    switch k
        case 1
            assert(s.d==0 && s.q==2 && s.other==s.q)
        case 2
            assert(s.d==2 && s.q==1 && s.other==4)
            assert(isequal(s.back,[4 16]) && s.back(1)==s.a+s.b)
        case 3
            assert(s.chain==2 && s.product==s.chain && s.nested==8)
        case 4
            assert(s.negative==-4 && s.square==4 && s.chain==64 && s.tower==512)
        case 5
            assert(s.whole==64 && s.denOnly==1 && s.addLast==6)
        case 6
            assert(s.both==5 && s.first==19)
        case 7
            assert(s.product==12 && s.joined==9 && isequal(s.v,[3 11]))
            assert(s.second==11 && s.twice==6)
        case 8
            assert(s.k==1 && s.sample==-9 && s.magnitude==9)
            assert(s.root==3 && s.direct==s.root)
        case 9
            assert(isequal(s.squares,[1 49]) && s.meanSquare==25)
            assert(s.level==5 && s.direct==s.level)
        case 10
            assert(s.stale==5 && s.before==5 && s.meanSquare==49 && s.level==7)
            assert(s.check==98 && s.check==s.x^2+s.y^2)
    end
end

function check_underflow
    disp('【边界】先平方再开方会丢掉什么')
    x = 1e-200;
    squared = x^2
    viaRoot = sqrt(x^2)
    magnitude = abs(x)
    assert(x>0 && squared==0 && viaRoot==0 && magnitude==x)
    fprintf('\n')
end

function check_exercises
    disp('【R1】平方的底数')
    p = 18/(2+4)^2
    other = 18/(2+4^2)
    assert(p==0.5 && other==1)

    disp('【R2】取值和开方的次序')
    v = [4 9];
    k = 2;
    a = sqrt(v(k))
    b = v(sqrt(v(1)))
    assert(a==3 && b==9)

    disp('【P1】两点间的斜率')
    x1 = 1; x2 = 4;
    y1 = 2; y2 = 8;
    slope = (y2-y1)/(x2-x1)
    check = y1+slope*(x2-x1)
    assert(slope==2 && check==y2)

    disp('【P2】共用同一个分母')
    b = 3; w = 2;
    x = 5;
    z = (x-b)/w;
    den = 1+z^2;
    first = [1/den, z/den]
    assert(z==1 && den==2 && isequal(first,[0.5 0.5]))
    x = 7;
    z = (x-b)/w;
    den = 1+z^2;
    second = [1/den, z/den]
    assert(z==2 && den==5 && isequal(second,[0.2 0.4]))
end
