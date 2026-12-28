% 独立复算 4.7 的十三段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_rounding

function check_book_rounding
    source = fullfile(fileparts(mfilename('fullpath')),'rounding.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==13 && isempty(strtrim(parts{1})))
    combined = '';
    finalValues = struct();
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [s,transcript] = run_section(parts{k+1});
        check_values(k,s,parts{k+1})
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
        % 重名变量以最后一次赋值为准，其余变量应保留原值。
        names = fieldnames(s);
        for j = 1:numel(names)
            finalValues.(names{j}) = s.(names{j});
        end
    end
    [actual,output] = run_section('',source);
    assert(isequaln(orderfields(actual),orderfields(finalValues)))
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    check_exercises
    disp('ROUNDING_OK sections=13')
end

function [data,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 一次性读出变量，避免采集过程向清单工作区写入新变量。
    names = setdiff(who,{'block','source','transcript'});
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    assert(all(structfun(@(v) isa(v,'double') || islogical(v),data)))
end


function check_values(k,s,block)
    switch k
        case 1
            assert(isequal(s.u,[2.5 2.25]))
            assert(isequal(s.k,[2 2;3 2;3 3]) && isequal(s.time,[4 4;6 4;6 6]))
        case 2
            assert(isequal(s.towardZero,[-2 -2 -2 2 2 2]))
            assert(isequal(s.down,[-3 -3 -3 2 2 2]))
            assert(isequal(s.up,[-2 -2 -2 3 3 3]))
            assert(isequal(s.nearest,[-3 -3 -2 2 3 3]) && s.stillDouble)
        case 3
            assert(isequal(s.atOrAfter,[2 2 3 4]) && isequal(s.later,[2 3 3 5]))
            assert(isequal(s.index,[3 4 4 6]) && isequal(s.valid,logical([1 1 1 0])))
            assert(ceil(0.07/0.01)==8 && ceil(70/10)==7)
        case 4
            assert(~s.same && s.saved && isequal(s.y,[1.2346 1.2346]))
            assert(abs(s.gap-7.8e-5)<1e-15 && s.x(1)~=s.y(1))
        case 5
            assert(isequal(s.places,[0.01 12.64 126.4]))
            assert(isequal(s.digits2,[0.013 13 130]) && isequal(s.units,[0 13 126]))
            assert(isequal(s.tens,[0 10 130]) && isequal(s.units,round(s.x)))
            assert(isequal(s.places,round(s.x,2,"decimals")))
        case 6
            assert(isequal(s.away,[-3 -2 2 3 3]) && isequal(s.away,round(s.x)))
            assert(isequal(s.toward,[-2 -1 1 2 3]))
            assert(isequal(s.evens,[-2 -2 2 2 3]))
            assert(isequal(s.odds,[-3 -1 1 3 3]))
            assert(isequal(s.higher,[-2 -1 2 3 3]))
            assert(isequal(s.lower,[-3 -2 1 2 3]))
        case 7
            assert(isequal(s.q,[-3 -2]) && isequal(s.r,[2 -1]) && isequal(s.back,[-7 -7]))
        case 8
            assert(isequal(s.byFloor,[1 2 -2 -1 0]) && isequal(s.byFix,[1 -1 1 -1 0]))
            assert(isequal(s.a,s.checkM,s.checkR))
            assert(all(abs(s.byFloor)<abs(s.m)) && all(abs(s.byFix)<abs(s.m)))
            assert(isequal(mod([7 -7],[3;-3]),[1 2;-2 -1]))
        case 9
            assert(isequal(s.zeroM,s.a) && all(isnan(s.zeroR)))
            assert(isequal(s.q,[2 2]) && all(abs(s.byHand-0.1)<1e-14))
            assert(isequal(s.builtIn,[0 0]))
        case 10
            assert(isequal(s.phase,[3 0 1 3 0 0]) && isequal(s.idx,[4 1 2 4 1 1]))
            assert(isequal(s.value,[80 20 40 80 20 20]) && isequal(s.signed,[-1 0 -3 -1 0 0]))
        case 11
            assert(isequal(s.turns,[-1 -1 0 0 1]) && isequal(s.left,[-1 0 -3 0 3]))
            assert(isequal(s.pos,[1 2 3 2 1]) && isequal(s.wrong,[2 3 4 3 2]))
            assert(isequal(s.turns.*s.M+s.left,s.steps))
            t = run_section(strrep(block,'M = 4; start = 2','M = 1; start = 1'));
            assert(all(t.pos==1))
        case 12
            assert(isequal(s.rangeEnds,[-3 6]) && isequal(s.low,[-2 -2 0 4 6]))
            assert(isequal(s.shown,[-2 -2 0 4 4]))
            assert(isequal(s.changed,logical([1 0 0 0 1])) && isequal(s.atEdge,logical([1 1 0 1 1])))
        case 13
            assert(isequal(s.upperFirst,s.shown,s.fromShown))
            assert(all(s.swapped==-2) && all(s.locked==1) && isequal(s.fromRaw,[-2 -2 0 4 6]))
            assert(min(max(NaN,-2),4)==-2 && max(min(NaN,4),-2)==4)
    end
end

function check_exercises
    format short
    format compact
    disp('【R1】同一个中点，两种选择')
    x = [-3.5 -2.5 2.5 3.5];
    ordinary = round(x)
    even = round(x,TieBreaker="even")
    cut = fix(x)
    isDouble = isa(cut,'double')
    assert(isequal(ordinary,[-4 -3 3 4]) && isequal(even,[-4 -2 2 4]))
    assert(isequal(cut,[-3 -2 2 3]) && isDouble)

    disp('【R2】余数相同能推出什么')
    a = [-12 -11 11]; m = -4;
    r1 = mod(a,m)
    r2 = rem(a,m)
    multiple = (r1 == 0)
    assert(isequal(r1,[0 -3 -1]) && isequal(r2,[0 -3 3]))
    assert(isequal(multiple,logical([1 0 0])))

    disp('【P1】一段有限的采样记录')
    t = [8 9 10 15]; dt = 3; last = 5;
    u = t ./ dt;
    k = [ceil(u); floor(u) + 1]
    index = k + 1
    times = k .* dt
    valid = (k >= 0) & (k <= last)
    assert(isequal(k,[3 3 4 5;3 4 4 6]) && isequal(index,k+1))
    assert(isequal(times,[9 9 12 15;9 12 12 18]) && isequal(valid,logical([1 1 1 1;1 1 1 0])))

    disp('【P2】循环查表与显示')
    levels = [6 -3 1 4 0]; M = numel(levels); start = 1;
    steps = [-6 -5 -4 0 5];
    idx = mod(start - 1 + steps,M) + 1
    raw = levels(idx)
    shown = min(max(raw,-2),4)
    changed = (shown ~= raw)
    assert(isequal(idx,[5 1 2 1 1]) && isequal(raw,[0 6 -3 6 6]))
    assert(isequal(shown,[0 4 -2 4 4]) && isequal(changed,logical([0 1 1 1 1])))
end
