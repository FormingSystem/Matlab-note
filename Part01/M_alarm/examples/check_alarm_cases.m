function check_alarm_cases()
% 从已知输入核对文件、非法输入以及全部短序列。
% SPDX-License-Identifier: Apache-2.0
    base = fileparts(mfilename('fullpath'));
    files = {'raw.csv','missing.xlsx','changed.csv'};
    expected = {[0 5;1 -1;2 6],[0 5;2 6],[0 5;1 5;2 6]};
    for k = 1:3
        p = fullfile(base,files{k});
        if k == 2
            T = readtable(p,'Sheet','Raw');
        else
            T = readtable(p);
        end
        assert(isequal(T.Properties.VariableNames,{'time_s','code'}))
        assert(isequal(T{:,:},expected{k}))
    end
    % 不允许把时间冲突、非法码或类型错误悄悄当成未触发。
    bad = {[0 5;0 6],[0 8],[0 0],[1.5 3],[3 6],[-1 4], ...
        [0 NaN],[0 Inf],[1 3.5],[0 5 1],uint8([0 5])};
    for k = 1:numel(bad)
        mustFail(@() placeFrames(bad{k},3))
    end
    mustFail(@() placeFrames([0 5],0))
    mustFail(@() firstLevel([2 3]))
    mustFail(@() firstLevel(Inf))
    mustFail(@() firstRun([1;1],2))
    mustFail(@() firstRun(true,0))
    [c,x] = placeFrames([2 5;0 5;3 6],4);
    assert(isequaln(c,[5;NaN;5;6]) && firstLevel(x)==3)
    assert(isnan(firstRun(false(0,1),1)))
    % 与直接逐秒检查相邻原码的独立写法对照。每位可为缺、故障、低、等、高。
    states = [NaN -1 4 5 6];
    for i = 0:5^4-1
        code = states(1+mod(floor(i./(5.^(0:3))),5)).';
        a = NaN;
        for k = 2:4
            if code(k-1)>=5 && code(k)>=5
                a = k-1;
                break
            end
        end
        t = (0:3).';
        R = [t code];
        R = R(~isnan(code),:);
        [c,x] = placeFrames(flipud(R),4);
        assert(isequaln(code,c) && isequaln(firstLevel(x),a))
    end
    % 用“以当前段为结尾的最长全真后缀”验证连续次数和首报。
    for n = 1:7
        for i = 0:2^n-1
            hit = dec2bin(i,n).'=='1';
            count = zeros(n,1);
            for k = 1:n
                for width = 1:k
                    if all(hit(k-width+1:k))
                        count(k) = width;
                    end
                end
            end
            for need = 1:4
                [j,v] = firstRun(hit,need);
                expectedJ = find(count>=need,1);
                if isempty(expectedJ)
                    expectedJ = NaN;
                end
                assert(isequaln(j,expectedJ) && isequal(v,count))
            end
        end
    end
    disp('ALARM_CASES_OK frames=625 runs=1016')
end

function mustFail(f)
    try
        f();
    catch
        return
    end
    error('输入不合法却未被拒绝。')
end
