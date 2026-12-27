% 独立复算 4.2 的十四段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_roots

function check_book_roots
    source = fullfile(fileparts(mfilename('fullpath')),'roots_logs.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==14 && isempty(strtrim(parts{1})))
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
    assert(isequaln(orderfields(actual),orderfields(finalValues)))
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    check_exercises
    disp('ROOTS_OK sections=14')
end

function [data,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 一次性读出变量，避免使用循环下标覆盖【09】的 k。
    names = setdiff(who,{'block','source','transcript'});
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    assert(all(structfun(@(v) isa(v,'double') || islogical(v),data)))
end

function check_values(k,s)
    switch k
        case 1
            assert(s.p==3 && s.q==-3 && s.p^2==s.x && s.distance==s.p)
        case 2
            assert(s.x==-9 && s.root==3i && s.inside==9)
            assert(s.firstAbs==3 && s.lastAbs==3 && s.firstAbs^2~=s.x)
        case 3
            assert(isreal(s.r) && s.r==-2 && ~isreal(s.z))
            near(s.z,1+sqrt(3)*1i)
            near(s.cubeR,-8)
            near(s.cubeZ,-8)
        case 4
            assert(s.decimal==100 && s.binary==4)
            near(s.natural,7.38905609893065)
            near(s.natural*s.inverse,1)
        case 5
            assert(s.exponent==-2)
            near(s.ratio,0.135335283236613)
            near(s.u,1.0826822658929)
            near(s.other,2*exp(-8))
        case 6
            assert(s.large==Inf && s.tiny==0)
            assert(log(s.large)==Inf && log(s.tiny)==-Inf)
        case 7
            near(s.a,2.07944154167984)
            near(s.b,0.903089986991944)
            assert(s.c==3 && isequal(size(s.back),[1 3]))
            near(s.back,[8 8 8])
        case 8
            near(s.k,4)
            near(s.back,81)
            near(s.swapped,0.25)
            near(s.halfBase,-3)
        case 9
            assert(s.k==3 && s.f==0.5 && s.e==4 && s.back==8)
            assert(s.atZero==-Inf && s.f0==0 && s.e0==0)
        case 10
            assert(s.atZero==-Inf && s.masked==0 && ~isreal(s.outside))
            near(s.outside,pi*1i)
            assert(islogical(s.valid) && ~s.valid && isnan(s.result))
        case 11
            assert(s.ratio==0.25)
            near(s.exponent,-1.38629436111989)
            near(s.t,5.54517744447956)
            near(s.back,s.target)
        case 12
            assert(s.start==0 && s.back>s.target)
            near(s.wrong,2.40823996531185)
            near(s.back,8*exp(-s.wrong/4))
        case 13
            assert(s.rv==2 && s.rp==4)
            near(s.dbV,6.02059991327962)
            near(s.dbP,s.dbV)
        case 14
            near(s.dbV,6.02059991327962)
            assert(s.dbP==0)
            near(s.vBack,0.5)
            near(s.pBack,0.000625)
    end
end

function near(actual,expected)
    assert(isequal(size(actual),size(expected)))
    assert(all(abs(actual-expected)<1e-12,'all'))
end

function check_exercises
    disp('【R1】先取绝对值还是后取')
    x = 0.01;
    a = abs(log10(x))
    b = log10(abs(x))
    near(a,2)
    near(b,-2)

    disp('【R2】一个相同的读数')
    x = 1;
    same = [log(x), log10(x)]
    x = 100;
    pair = [log(x), log10(x)]
    near(same,[0 0])
    near(pair,[4.60517018598809 2])

    disp('【P1】由立方刻度还原偏差')
    change = -27;
    step = nthroot(change,3)
    back = step^3
    assert(step==-3 && back==change)

    disp('【P2】每段保留四分之三')
    startV = 12; targetV = 3;
    n = log(targetV/startV)/log(0.75)
    check = startV*0.75^n
    around = [startV*0.75^4, startV*0.75^5]
    assert(n>4 && n<5 && around(1)>targetV && around(2)<targetV)
    near(check,targetV)
end
