% 独立复算 4.8 的十三段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_rc_response

function check_book_rc_response
    source = fullfile(fileparts(mfilename('fullpath')),'rc_response.m');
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
    disp('RC_RESPONSE_OK sections=13')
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
            near(s.tau,0.01)
            near(s.x,[0 1 2 5])
            near(s.v,[0 2.08599784413424 2.85339356531918 3.27776477490302])
            assert(all(diff(s.v)>0) && all(s.v<3.3))
        case 2
            near(s.w,exp([0;-1;-2]))
            near(s.up+s.down,4.3*ones(3,1))
            % 复算时保留工作区的值，与手抄短格式显示值对照。
            assert(isequal(round([s.up(2) s.down(2)],4),[2.4539 1.8461]))
            wShown = round(s.w(2),4);
            assert(isequal(round([3.3 - 2.3*wShown,1 + 2.3*wShown],4),[2.4538 1.8462]))
            assert(abs(s.up(1)-1)<1e-14 && all(diff(s.up)>0) && all(diff(s.down)<0))
        case 3
            near(s.good,[0 -1])
            near(s.wrong,[0 -1e-10])
            near(s.mixed,[0 -1000])
            near(s.v,[0 3.3])
        case 4
            near(s.hit,9.31558204004943)
            near(s.back,2)
            t = run_section(strrep(block,'v0 = 0; vf = 3.3','v0 = 3; vf = 1'));
            near(t.hit,10*log(2))
            near(t.back,2)
        case 5
            assert(isequal(s.now,logical([1 1 0 0 0])) && isequal(s.cross,logical([0 0 1 0 0])))
            assert(isequal(s.never,logical([0 0 0 1 1])))
            near(s.hit,10*log(2))
        case 6
            assert(isequal(s.k,[9 10]) && isequal(s.index,[10 11]) && isequal(s.pass,logical([0 1])))
            near(s.v,3.3*(-expm1(-[0.9 1])))
        case 7
            near(s.tau,[10 20])
            near(s.hit,9.31558204004943*[1 2])
            assert(isequal(s.k,[10 19]) && all(s.before<2) && all(s.at>=2))
            assert(isequal(s.inWindow,logical([1 0])))
            t = run_section(strrep(block,'<= 18','<= 19'));
            assert(all(t.inWindow))
        case 8
            assert(isequal(s.met,logical([0 1 1])) && isequal(s.over,logical([0 0 1])))
            assert(isequal(s.guess,[8 7]))
        case 9
            assert(isequal(s.same,logical([0 1 1])) && isequal(s.gone,logical([0 0 1])))
            assert(s.tail(2)>4.24e-18 && s.tail(2)<4.26e-18)
            assert(eps(0.5)==2^-53 && eps(1)==2*eps(0.5))
            assert(eps(0)==2^-1074 && eps(0)/2==0)
            assert(exp(-740)>0 && exp(-740)<realmin && exp(-750)==0)
        case 10
            near(s.v+s.gap,3.3*ones(1,3))
            assert(s.need>5 && s.need<6 && isequal(s.ok,logical([0 1 1])))
            assert(3.3*exp(-5.7)>0.01 && 3.3*exp(-5.8)<0.01)
        case 11
            assert(isequal(s.lost,logical([1 0 0])))
            assert(s.ratio(1)==0 && abs(s.ratio(2)-1)>1e-6 && abs(s.ratio(2)-1)<1e-3)
        case 12
            near(s.ratio,[1 1-5e-13 1-exp(-1)])
            near(s.first/1e-18,1)
            near(s.tinyV/1e-18,3.3)
        case 13
            assert(s.direct==0 && s.lost==0)
            near(s.stable/1e-17,1)
            near(s.back/1e-18,1)
    end
end

function near(actual,reference)
    assert(isequal(size(actual),size(reference)) && all(abs(actual-reference)<1e-12,'all'))
end

function check_exercises
    format short
    format compact
    disp('【R1】零点能查出错误吗')
    R = 2e3; C = 5e-6; t = [0 0.01];
    a = -t ./ R .* C
    b = -t ./ (R*C)
    vBad = 5*(1 - exp(a))
    vGood = 5*(1 - exp(b))
    near(a,[0 -2.5e-11])
    near(b,[0 -1])
    assert(vBad(1)==0 && vGood(1)==0 && vBad(2)<1e-8 && vGood(2)>3)

    disp('【R2】同一个零在哪里产生')
    x = [1e-17 50 900];
    tail = exp(-x);
    progress = 1 - tail;
    noChange = progress == 0
    noGap = (1 - progress) == 0
    zeroTail = tail == 0
    first = -expm1(-x(1))
    assert(isequal(noChange,logical([1 0 0])) && isequal(noGap,logical([0 1 1])))
    assert(isequal(zeroTail,logical([0 0 1])))
    near(first/1e-17,1)

    disp('【P1】降温到四十摄氏度')
    T0 = 80; room = 20; L = 40;
    tau = 5; dt = 2; endTime = 10;
    r = (L - room)/(T0 - room);
    hit = -tau*log(r)
    k = ceil(hit/dt);
    t = [k-1 k] .* dt
    temp = room + (T0 - room)*exp(-t ./ tau)
    met = temp <= L
    valid = t <= endTime
    index = k + 1
    near(hit,5*log(3))
    assert(index==4 && isequal(t,[4 6]) && isequal(met,logical([0 1])) && all(valid))

    disp('【P2】同一条曲线能认出哪只元件吗')
    R = [1e3; 2e3]; C = [20; 10]*1e-6;
    tau = R .* C
    t = [0 10 20 30]*1e-3;
    v = 3.3*(1 - exp(-t ./ tau))
    same = isequal(v(1,:),v(2,:))
    knownR = 2e3;
    microF = tau(1)/knownR * 1e6
    near(tau,[0.02;0.02])
    assert(same && isequal(size(v),[2 4]))
    near(microF,10)
end
