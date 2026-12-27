% 独立复算 4.6 的十三段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_result

function check_book_result
    source = fullfile(fileparts(mfilename('fullpath')),'result_checks.m');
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
    disp('RESULT_OK sections=13')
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
            assert(isequal(s.shape,[3 2]) && s.middle==Inf)
            assert(isequal(s.W,[0.04 0.16; Inf Inf; 0.01 0.04]))
        case 2
            assert(~s.wrote && s.present==0 && ~isfield(s,'reading'))
            assert_throws(@() s.v(3),'MATLAB:badsubscript')
        case 3
            assert(s.present==1 && isequal(s.afterFail,[0 12]))
            assert(isequal(s.afterRetry,[1 8]) && s.wrote && s.reading==8)
            % 写入与旧值相同的数，仍要认作成功。
            t = run_section(strrep(block,'reading = 12;','reading = 8;'));
            assert(isequal(t.afterFail,[0 8]) && isequal(t.afterRetry,[1 8]))
        case 4
            mask(s.finite,[1 0 0 0])
            mask(s.infinite,[0 1 1 0])
            mask(s.notNumber,[0 0 0 1])
            mask(s.equalNaN,[0 0 0 0])
            mask(s.outside,[0 1 1 0])
        case 5
            assert(s.z==2i && isequal(s.parts,[3 0]))
            mask(s.finite,[1 1])
            mask(s.storage,[0 0 1])
            mask(s.zeroImag,[1 0])
        case 6
            mask(s.finite,[1 0 0 0])
            mask(s.infinite,[0 1 0 1])
            mask(s.notNumber,[0 0 1 1])
            mask(s.both,[0 0 0 1])
        case 7
            assert(s.sameCount && ~s.sameSize && isequal(s.x,[1; 2]))
            assert(isequal(s.tableDiff,[0 -1; 1 0]) && isequal(s.delta,[0 0]))
        case 8
            assert(s.sameSize && s.allFinite && s.empty && ~s.ready && ~s.accept)
        case 9
            assert(~s.exact && s.d>0 && s.d==eps(s.ref) && s.closeEnough)
        case 10
            assert(isequal(s.d,[2 2 2]) && isequal(s.ratio,[0.25 0.05 0.01]))
            mask(s.byAbs,[1 1 1])
            mask(s.byRel,[0 1 1])
        case 11
            assert(isequal(s.d,[2 3 4 9]) && isequal(s.limit,[2 2 4 8]))
            assert(all(abs(s.scaled-[0 0.8 4 8])<1e-12))
            mask(s.pass,[1 0 1 0])
        case 12
            assert(s.ready && ~s.accept)
            mask(s.finite,[1 0; 1 0])
            mask(s.bad,[0 1; 1 1])
            % 当参考值为无穷时，单凭差值比较会放过 Inf <= Inf。
            assert(abs(s.x(2,2)-s.ref(2,2))<=s.limit(2,2))
            t = run_section(strrep(block,'[0 8; -40 Inf]; x = [2 NaN; -35 89]', ...
                                         '[0 8; -40 80]; x = [2 10; -36 88]'));
            mask(t.bad,zeros(2))
            assert(t.ready && t.accept)
        case 13
            assert(~s.ready && ~s.accept && isempty(s.bad))
            for input = {'x = []; ref = [];','x = [2 3i]; ref = [0 8];'}
                t = run_section(strrep(block,'x = [2; 11]; ref = [0 8];',input{1}));
                assert(~t.ready && ~t.accept && isempty(t.bad))
            end
            t = run_section(strrep(block,'[2; 11]','[2 11]'));
            mask(t.bad,[0 1])
            assert(t.ready && ~t.accept)
    end
end

function mask(actual,expected)
    assert(islogical(actual) && isequal(actual,logical(expected)))
end

function assert_throws(f,id)
    try
        f();
    catch err
        assert(strcmp(err.identifier,id))
        return
    end
    error('预期下标越界，实际没有出错。')
end

function check_exercises
    disp('【R1】同一个读数出现了两次')
    v = [6 8]; y = 8;
    wrote = false;
    try
        y = v(3);
        wrote = true;
    catch err
        disp(err.identifier)
        clear err
    end
    before = [wrote y]
    wrote = false;
    y = v(2); wrote = true;
    after = [wrote y]
    assert(isequal(before,[0 8]) && isequal(after,[1 8]))

    disp('【R2】实部和虚部分开看')
    z = [0 3i complex(NaN,Inf) -4];
    storedReal = isreal(z)
    finite = isfinite(z)
    zeroImag = (imag(z) == 0)
    usable = finite & zeroImag
    assert(~storedReal && isequal(finite,logical([1 1 0 1])))
    assert(isequal(zeroImag,logical([1 0 0 1])) && isequal(usable,zeroImag))

    disp('【P1】两个公式都能过零点吗')
    n = [0 1 10]; ref = [0 10 100];
    y = n.^2;
    d = abs(y - ref)
    limit = max(1,0.05 .* abs(ref))
    bad = ~(d <= limit)
    fixed = 10 .* n
    pass = abs(fixed - ref) <= limit
    assert(isequal(d,[0 9 0]) && isequal(limit,[1 1 5]))
    assert(isequal(bad,logical([0 1 0])) && all(pass))

    disp('【P2】两行示值能否接收')
    refV = [0 1; -2 4]; x = [1 1010; NaN 4041];
    ref = 1000 .* refV;
    ready = ~isempty(x) && isequal(size(x),size(ref));
    ready = ready && isreal(x) && isreal(ref);
    bad = []; accept = false;
    if ready
        limit = max(1,0.01 .* abs(ref));
        finite = isfinite(x) & isfinite(ref);
        bad = ~(finite & (abs(x - ref) <= limit));
        accept = ~any(bad,'all');
    end
    bad
    accept
    assert(isequal(bad,logical([0 0; 1 1])) && ~accept)
end
